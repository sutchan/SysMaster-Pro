import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:sysmaster_pro/models/network_monitor.dart';
import 'package:sysmaster_pro/utils/custom_error.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

// 网络监控服务类
class NetworkMonitorService {
  static final NetworkMonitorService _instance =
      NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  // 私有变量
  final List<StreamController<MonitorNetworkSpeed>> _speedControllers = [];
  Timer? _speedTimer;
  // 获取网络速度
  Future<MonitorNetworkSpeed> getNetworkSpeed() async {
    try {
      // 使用PowerShell获取网络适配器信息和流量
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapterStatistics | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json',
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取网络速度失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkSpeed',
          solution: '请检查网络连接或系统API权限',
        );
      }
      final json = jsonDecode(result.stdout);
      if (json is List && json.isNotEmpty) {
        final adapter = json[0];
        return MonitorNetworkSpeed(
          uploadSpeed: (adapter['SentBytes'] as num? ?? 0).toDouble(),
          downloadSpeed: (adapter['ReceivedBytes'] as num? ?? 0).toDouble(),
          timestamp: DateTime.now(),
          interfaceName: (adapter['Name'] as String?) ?? 'Unknown',
        );
      }
      // 返回默认值
      return MonitorNetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        timestamp: DateTime.now(),
        interfaceName: 'Unknown',
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting network speed: $e',
        'NetworkMonitorService',
      );
      return MonitorNetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        timestamp: DateTime.now(),
        interfaceName: 'Unknown',
      );
    }
  }

  // 获取网络流量统计
  // 说明：Windows 仅提供自计数器启动以来的累计字节数（Get-NetAdapterStatistics），
  // 无法按 today/week/month 精确拆分历史。故返回真实累计总流量（全部适配器求和），
  // 不再伪造固定值（原硬编码 1GB/256MB/768MB 已移除，SEC-013）。
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      final now = DateTime.now();
      DateTime startTime;
      switch (range) {
        case TimeRange.today:
          startTime = DateTime(now.year, now.month, now.day);
          break;
        case TimeRange.thisWeek:
          startTime = now.subtract(Duration(days: now.weekday - 1));
          break;
        case TimeRange.thisMonth:
          startTime = DateTime(now.year, now.month, 1);
          break;
      }

      // 读取所有适配器的累计字节数（排除回环接口）
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapterStatistics | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json',
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取网络流量失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkTraffic',
          solution: '请检查网络连接或系统API权限',
        );
      }

      int totalReceived = 0;
      int totalSent = 0;
      String interfaceName = 'All';
      final decoded = jsonDecode(result.stdout);
      final adapters = decoded is List
          ? decoded
          : [decoded]; // 单适配器时返回 Map 而非 List
      for (final adapter in adapters) {
        if (adapter is! Map) continue;
        totalReceived += (adapter['ReceivedBytes'] as num? ?? 0).toInt();
        totalSent += (adapter['SentBytes'] as num? ?? 0).toInt();
      }

      return NetworkTraffic(
        totalTraffic: totalReceived + totalSent,
        uploadTraffic: totalSent,
        downloadTraffic: totalReceived,
        startTime: startTime,
        endTime: now,
        interfaceName: interfaceName,
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting network traffic: $e',
        'NetworkMonitorService',
      );
      return NetworkTraffic(
        totalTraffic: 0,
        uploadTraffic: 0,
        downloadTraffic: 0,
        startTime: DateTime.now(),
        endTime: DateTime.now(),
        interfaceName: 'Unknown',
      );
    }
  }

  // 获取网络连接列表
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      // 使用netstat命令获取网络连接
      final result = await CommandExecutor.run(
        'netstat',
        ['-ano'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取网络连接失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkConnections',
          solution: '请检查网络连接或系统API权限',
        );
      }
      final lines = result.stdout.split('\n');
      final connections = <NetworkConnection>[];
      // 跳过标题行
      for (int i = 4; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 5) continue;
        // 解析协议、本地地址、本地端口、远程地址、远程端口、状态、PID
        String protocol = parts[0];
        String localAddress = parts[1].split(':').first;
        int localPort = int.parse(parts[1].split(':').last);
        String remoteAddress = parts[2].split(':').first;
        int remotePort = int.parse(parts[2].split(':').last);
        String state = parts[3];
        int processId = int.parse(parts[4]);
        // 获取进程名称
        String processName = 'Unknown';
        try {
          final processResult = await CommandExecutor.run('tasklist', [
            '/FI',
            'PID eq $processId',
            '/FO',
            'CSV',
            '/NH',
          ]);
          if (processResult.exitCode == 0 &&
              processResult.stdout.toString().isNotEmpty) {
            final processLine = processResult.stdout.toString().trim().split(
              ',',
            );
            if (processLine.isNotEmpty) {
              processName = processLine[0].replaceAll('"', '');
            }
          }
        } on Object catch (_) {
          // 忽略获取进程名称的错误
        }
        connections.add(
          NetworkConnection(
            id: '$protocol-$localAddress:$localPort-$remoteAddress:$remotePort',
            protocol: protocol,
            localAddress: localAddress,
            localPort: localPort,
            remoteAddress: remoteAddress,
            remotePort: remotePort,
            state: state,
            processId: processId,
            processName: processName,
            connectTime: DateTime.now(),
            bytesReceived: 0,
            bytesSent: 0,
          ),
        );
      }
      return connections;
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting network connections: $e',
        'NetworkMonitorService',
      );
      return [];
    }
  }

  // 关闭网络连接
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 安全校验：remotePort 必须为合法端口，remoteAddress 必须为 IP 格式，
      // 否则拒绝执行，避免外部数据注入 PowerShell（SEC-012）。
      final port = connection.remotePort;
      if (port < 1 || port > 65535) return false;
      final addr = connection.remoteAddress.trim();
      final ipReg = RegExp(r'^[0-9A-Fa-f:.]+$');
      if (!ipReg.hasMatch(addr) || addr.contains('"') || addr.contains('\$')) {
        return false;
      }
      // 使用 PowerShell 脚本块 + -ArgumentList 参数化绑定，避免字符串插值注入
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          r'param($addr,$port) $socket = New-Object System.Net.Sockets.TcpClient; $socket.Connect($addr, [int]$port); $socket.Close()',
          '-ArgumentList',
          addr,
          port.toString(),
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      return result.exitCode == 0;
    } on Object catch (e) {
      await _logManager.logError(
        'Error closing connection: $e',
        'NetworkMonitorService',
      );
      return false;
    }
  }

  // 获取网络适配器列表
  Future<List<MonitorNetworkAdapter>> getNetworkAdapters() async {
    try {
      // 使用PowerShell获取网络适配器信息
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapter | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object ifIndex, Name, InterfaceDescription, MacAddress, Status, LinkSpeed, InterfaceType | ConvertTo-Json',
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取网络适配器失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkAdapters',
          solution: '请检查网络连接或系统API权限',
        );
      }
      final json = jsonDecode(result.stdout);
      final adapters = <MonitorNetworkAdapter>[];
      if (json is List) {
        for (final adapter in json) {
          // 获取IP地址和DNS服务器
          final ipResult = await CommandExecutor.run('powershell', [
            '-Command',
            'Get-NetIPAddress -InterfaceIndex ${adapter["ifIndex"]} | Where-Object { \$_.AddressFamily -eq "IPv4" } | Select-Object IPAddress, PrefixLength | ConvertTo-Json',
          ], stdoutEncoding: utf8);
          final dnsResult = await CommandExecutor.run('powershell', [
            '-Command',
            'Get-DnsClientServerAddress -InterfaceIndex ${adapter["ifIndex"]} | Where-Object { \$_.AddressFamily -eq "IPv4" } | Select-Object ServerAddresses | ConvertTo-Json',
          ], stdoutEncoding: utf8);
          List<String> ipAddresses = [];
          List<String> subnetMasks = [];
          List<String> dnsServers = [];
          if (ipResult.exitCode == 0 && ipResult.stdout.isNotEmpty) {
            final ipJson = jsonDecode(ipResult.stdout);
            if (ipJson is List && ipJson.isNotEmpty) {
              ipAddresses = ipJson
                  .map((ip) => _extractFirstString(ip['IPAddress']))
                  .toList();
              subnetMasks = ipJson
                  .map((ip) => _getSubnetMask(ip['PrefixLength'] as int? ?? 24))
                  .toList();
            }
          }
          if (dnsResult.exitCode == 0 && dnsResult.stdout.isNotEmpty) {
            final dnsJson = jsonDecode(dnsResult.stdout);
            if (dnsJson is List && dnsJson.isNotEmpty) {
              final servers = dnsJson[0]['ServerAddresses'];
              dnsServers = servers is List
                  ? servers.whereType<String>().toList()
                  : (servers != null ? [servers.toString()] : <String>[]);
            }
          }
          adapters.add(
            MonitorNetworkAdapter(
              id: (adapter['Name'] as String?) ?? '',
              name: (adapter['Name'] as String?) ?? '',
              description: (adapter['InterfaceDescription'] as String?) ?? '',
              macAddress: (adapter['MacAddress'] as String?) ?? '',
              ipAddresses: ipAddresses,
              subnetMasks: subnetMasks,
              gateways: [], // 暂时不实现获取网关
              dnsServers: dnsServers,
              isEnabled: (adapter['Status'] as String? ?? '') == 'Up',
              connectionState: (adapter['Status'] as String?) ?? 'Unknown',
              speed: _parseLinkSpeed(adapter['LinkSpeed']),
              type: _getInterfaceType(adapter['InterfaceType'] as int? ?? 0),
            ),
          );
        }
      }
      return adapters;
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting network adapters: $e',
        'NetworkMonitorService',
      );
      return [];
    }
  }

  // 将 PowerShell 返回的 IP 地址字段安全转为字符串：多 IP 时为 List，取首个
  String _extractFirstString(Object? value) {
    if (value is String) return value;
    if (value is List && value.isNotEmpty) {
      return value.first?.toString() ?? '';
    }
    return value?.toString() ?? '';
  }

  // 将 LinkSpeed 安全转为 Mbps 整数：PowerShell 返回 long 或 "xxxx Mbps" 字符串
  int _parseLinkSpeed(Object? value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    final digits = value.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    return int.tryParse(digits) ?? 0;
  }

  // 启用/禁用网络适配器
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 使用PowerShell启用/禁用网络适配器
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          enabled
              ? 'Enable-NetAdapter -Name "$adapterId" -Confirm:\$false'
              : 'Disable-NetAdapter -Name "$adapterId" -Confirm:\$false',
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      return result.exitCode == 0;
    } on Object catch (e) {
      await _logManager.logError(
        'Error setting adapter enabled: $e',
        'NetworkMonitorService',
      );
      return false;
    }
  }

  // 扫描端口
  Future<List<PortInfo>> scanPorts(
    String ipAddress,
    int startPort,
    int endPort,
    ScanType type,
  ) async {
    final ports = <PortInfo>[];
    // 根据扫描类型调整端口范围
    int scanStartPort = startPort;
    int scanEndPort = endPort;
    if (type == ScanType.fast) {
      // 快速扫描常用端口
      scanStartPort = 1;
      scanEndPort = 1024;
    } else if (type == ScanType.full) {
      // 全面扫描所有端口
      scanStartPort = 1;
      scanEndPort = 65535;
    }
    // 简单的端口扫描实现
    for (int port = scanStartPort; port <= scanEndPort; port++) {
      try {
        final socket = await Socket.connect(
          ipAddress,
          port,
          timeout: const Duration(milliseconds: 500),
        );
        socket.close();
        ports.add(
          PortInfo(
            ipAddress: ipAddress,
            port: port,
            isOpen: true,
            serviceName: _getServiceName(port),
            protocol: 'TCP',
            responseTime: 0,
          ),
        );
      } on Object catch (_) {
        // 端口关闭，捕获错误
      }
      // 每扫描100个端口暂停一下，避免占用过多资源
      if (port % 100 == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
    return ports;
  }

  // 获取端口占用情况
  Future<List<PortOccupancy>> getPortOccupancies() async {
    try {
      final result = await CommandExecutor.run('netstat', ['-ano']);
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取端口占用情况失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getPortOccupancies',
          solution: '请检查系统API权限或防火墙设置',
        );
      }
      final output = result.stdout.toString();
      final lines = output.split('\n');
      final occupancies = <PortOccupancy>[];
      // 跳过标题行
      for (int i = 4; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 5) continue;
        // 解析协议、本地地址、本地端口、PID
        String protocol = parts[0];
        String localAddress = parts[1].split(':').first;
        int port = int.parse(parts[1].split(':').last);
        int processId = int.parse(parts[4]);
        // 获取进程名称
        String processName = 'Unknown';
        try {
          final processResult = await CommandExecutor.run('tasklist', [
            '/FI',
            'PID eq $processId',
            '/FO',
            'CSV',
            '/NH',
          ], stdoutEncoding: utf8);
          if (processResult.exitCode == 0 && processResult.stdout.isNotEmpty) {
            final processLine = processResult.stdout.trim().split(',');
            if (processLine.isNotEmpty) {
              processName = processLine[0].replaceAll('"', '');
            }
          }
        } on Object catch (_) {
          // 忽略获取进程名称的错误
        }
        occupancies.add(
          PortOccupancy(
            port: port,
            protocol: protocol,
            localAddress: localAddress,
            processId: processId,
            processName: processName,
            occupyTime: DateTime.now(),
          ),
        );
      }
      return occupancies;
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting port occupancies: $e',
        'NetworkMonitorService',
      );
      return [];
    }
  }

  // 测试网络连通性
  Future<PingResult> ping(String host, {int count = 4}) async {
    try {
      final result = await CommandExecutor.run('ping', ['-n', '$count', host]);
      if (result.exitCode != 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        int received = 0;
        int total = count;
        List<double> latencies = [];
        for (final line in lines) {
          if (line.contains('time=')) {
            received++;
            final timeMatch = RegExp(r'time=(\d+)ms').firstMatch(line);
            if (timeMatch != null) {
              latencies.add(double.parse(timeMatch.group(1)!));
            }
          }
        }
        return PingResult(
          host: host,
          successRate: (received / total) * 100,
          avgLatency: latencies.isNotEmpty
              ? latencies.reduce((a, b) => a + b) / latencies.length
              : 0.0,
          maxLatency: latencies.isNotEmpty
              ? latencies.reduce((a, b) => a > b ? a : b)
              : 0.0,
          minLatency: latencies.isNotEmpty
              ? latencies.reduce((a, b) => a < b ? a : b)
              : 0.0,
          packetLoss: total - received,
          totalPackets: total,
          testTime: DateTime.now(),
        );
      }
      // 解析成功结果
      final output = result.stdout;
      final lines = output.split('\n');
      int received = 0;
      int total = count;
      List<double> latencies = [];
      for (final line in lines) {
        if (line.contains('time=')) {
          received++;
          final timeMatch = RegExp(r'time=(\d+)ms').firstMatch(line);
          if (timeMatch != null) {
            latencies.add(double.parse(timeMatch.group(1)!));
          }
        }
      }
      return PingResult(
        host: host,
        successRate: (received / total) * 100,
        avgLatency: latencies.isNotEmpty
            ? latencies.reduce((a, b) => a + b) / latencies.length
            : 0.0,
        maxLatency: latencies.isNotEmpty
            ? latencies.reduce((a, b) => a > b ? a : b)
            : 0.0,
        minLatency: latencies.isNotEmpty
            ? latencies.reduce((a, b) => a < b ? a : b)
            : 0.0,
        packetLoss: total - received,
        totalPackets: total,
        testTime: DateTime.now(),
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Error pinging host: $e',
        'NetworkMonitorService',
      );
      return PingResult(
        host: host,
        successRate: 0,
        avgLatency: 0,
        maxLatency: 0,
        minLatency: 0,
        packetLoss: count,
        totalPackets: count,
        testTime: DateTime.now(),
      );
    }
  }

  // 开始实时网络速度监控
  Stream<MonitorNetworkSpeed> startSpeedMonitoring() {
    final controller = StreamController<MonitorNetworkSpeed>();
    _speedControllers.add(controller);
    // 如果定时器未启动，则启动（用 ??= 避免重复调用时旧 timer 泄漏 + 子进程翻倍）
    _speedTimer ??= Timer.periodic(const Duration(seconds: 1), (timer) async {
      final speed = await getNetworkSpeed();
      for (final controller in _speedControllers) {
        controller.add(speed);
      }
    });
    return controller.stream;
  }

  // 停止实时网络速度监控
  void stopSpeedMonitoring(Stream<MonitorNetworkSpeed> stream) {
    // 移除并关闭对应控制器，避免 StreamController 资源泄漏
    _speedControllers.removeWhere((controller) {
      final isMatch = controller.stream == stream;
      if (isMatch) controller.close();
      return isMatch;
    });
    // 如果没有控制器了，则停止定时器
    if (_speedControllers.isEmpty) {
      _speedTimer?.cancel();
      _speedTimer = null;
    }
  }

  // 辅助方法：根据前缀长度获取子网掩码
  String _getSubnetMask(int prefixLength) {
    final mask = (0xFFFFFFFF << (32 - prefixLength)) & 0xFFFFFFFF;
    return [
      (mask >> 24) & 0xFF,
      (mask >> 16) & 0xFF,
      (mask >> 8) & 0xFF,
      mask & 0xFF,
    ].join('.');
  }

  // 辅助方法：根据接口类型获取描述
  String _getInterfaceType(int type) {
    switch (type) {
      case 6: // Ethernet
        return 'Ethernet';
      case 71: // Wireless
        return 'Wireless';
      default:
        return 'Other';
    }
  }

  // 辅助方法：根据端口号获取服务名称
  String _getServiceName(int port) {
    final serviceMap = {
      21: 'FTP',
      22: 'SSH',
      23: 'Telnet',
      25: 'SMTP',
      53: 'DNS',
      80: 'HTTP',
      443: 'HTTPS',
      3306: 'MySQL',
      5432: 'PostgreSQL',
      8080: 'HTTP Alternate',
    };
    return serviceMap[port] ?? 'Unknown';
  }

  // 释放资源
  void dispose() {
    _speedTimer?.cancel();
    for (final controller in _speedControllers) {
      controller.close();
    }
    _speedControllers.clear();
  }
}
