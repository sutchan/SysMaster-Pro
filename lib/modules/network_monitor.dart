// 网络监控模块
// 文件版本: 1.0.13
// 更新日期: 2025-12-18
// 作者: Sut
// 功能: 监控网络活动
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/network_monitor.dart';
import '../modules/log_manager.dart';

// 网络监控服务类
class NetworkMonitorService {
  static final NetworkMonitorService _instance =
      NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  // 私有变量
  final List<StreamController<NetworkSpeed>> _speedControllers = [];
  Timer? _speedTimer;
  // 获取网络速度
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      // 使用 PowerShell 获取网络适配器信息和流量
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapterStatistics | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw Exception('Failed to get network speed: ${result.stderr}');
      }
      final json = jsonDecode(result.stdout);
      if (json is List && json.isNotEmpty) {
        final adapter = json[0];
        return NetworkSpeed(
          uploadSpeed: (adapter['SentBytes'] as num).toDouble(),
          downloadSpeed: (adapter['ReceivedBytes'] as num).toDouble(),
          timestamp: DateTime.now(),
          interfaceName: adapter['Name'] as String,
        );
      }
      // 返回默认值
      return NetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        timestamp: DateTime.now(),
        interfaceName: 'Unknown',
      );
    } catch (e) {
      await _logManager.logError(
          'Error getting network speed: $e', 'NetworkMonitorService');
      return NetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        timestamp: DateTime.now(),
        interfaceName: 'Unknown',
      );
    }
  }

  // 获取网络流量
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      // 目前返回模拟数据，后续需要实现真实流量统计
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
      return NetworkTraffic(
        totalTraffic: 1073741824, // 1GB
        uploadTraffic: 268435456, // 256MB
        downloadTraffic: 805306368, // 768MB
        startTime: startTime,
        endTime: now,
        interfaceName: 'Ethernet',
      );
    } catch (e) {
      await _logManager.logError(
          'Error getting network traffic: $e', 'NetworkMonitorService');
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
      // 使用 netstat 命令获取网络连接
      final result = await Process.run(
        'netstat',
        ['-ano'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw Exception('Failed to get network connections: ${result.stderr}');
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
          final processResult = await Process.run(
            'tasklist',
            ['/FI', 'PID eq $processId', '/FO', 'CSV', '/NH'],
            stdoutEncoding: utf8,
          );
          if (processResult.exitCode == 0 && processResult.stdout.isNotEmpty) {
            final processLine = processResult.stdout.trim().split(',');
            if (processLine.isNotEmpty) {
              processName = processLine[0].replaceAll('"', '');
            }
          }
        } catch (e) {
          // 忽略获取进程名称的错误
        }
        connections.add(NetworkConnection(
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
        ));
      }
      return connections;
    } catch (e) {
      await _logManager.logError(
          'Error getting network connections: $e', 'NetworkMonitorService');
      return [];
    }
  }

  // 关闭网络连接
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 使用 PowerShell 关闭连接
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          r'$socket = New-Object System.Net.Sockets.TcpClient; $socket.Connect("${connection.remoteAddress}", ${connection.remotePort}); $socket.Close()'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      return result.exitCode == 0;
    } catch (e) {
      await _logManager.logError(
          'Error closing connection: $e', 'NetworkMonitorService');
      return false;
    }
  }

  // 获取网络适配器列表
  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      // 使用 PowerShell 获取网络适配器信息
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapter | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object Name, InterfaceDescription, MacAddress, Status, LinkSpeed, InterfaceType | ConvertTo-Json'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw Exception('Failed to get network adapters: ${result.stderr}');
      }
      final json = jsonDecode(result.stdout);
      final adapters = <NetworkAdapter>[];
      if (json is List) {
        for (final adapter in json) {
          // 获取IP地址和DNS服务器
          final ipResult = await Process.run(
            'powershell',
            [
              '-Command',
              r'Get-NetIPAddress -InterfaceIndex ${adapter["ifIndex"]} | Where-Object { $_.AddressFamily -eq "IPv4" } | Select-Object IPAddress, PrefixLength | ConvertTo-Json'
            ],
            stdoutEncoding: utf8,
          );
          final dnsResult = await Process.run(
            'powershell',
            [
              '-Command',
              r'Get-DnsClientServerAddress -InterfaceIndex ${adapter["ifIndex"]} | Where-Object { $_.AddressFamily -eq "IPv4" } | Select-Object ServerAddresses | ConvertTo-Json'
            ],
            stdoutEncoding: utf8,
          );
          List<String> ipAddresses = [];
          List<String> subnetMasks = [];
          List<String> dnsServers = [];
          if (ipResult.exitCode == 0 && ipResult.stdout.isNotEmpty) {
            final ipJson = jsonDecode(ipResult.stdout);
            if (ipJson is List && ipJson.isNotEmpty) {
              ipAddresses =
                  ipJson.map((ip) => ip['IPAddress'] as String).toList();
              subnetMasks = ipJson
                  .map((ip) => _getSubnetMask(ip['PrefixLength'] as int))
                  .toList();
            }
          }
          if (dnsResult.exitCode == 0 && dnsResult.stdout.isNotEmpty) {
            final dnsJson = jsonDecode(dnsResult.stdout);
            if (dnsJson is List && dnsJson.isNotEmpty) {
              dnsServers =
                  (dnsJson[0]['ServerAddresses'] as List).cast<String>();
            }
          }
          adapters.add(NetworkAdapter(
            id: adapter['Name'] as String,
            name: adapter['Name'] as String,
            description: adapter['InterfaceDescription'] as String,
            macAddress: adapter['MacAddress'] as String,
            ipAddresses: ipAddresses,
            subnetMasks: subnetMasks,
            gateways: [], // 暂时不实现获取网关
            dnsServers: dnsServers,
            isEnabled: adapter['Status'] == 'Up',
            connectionState: adapter['Status'] as String,
            speed: int.parse(
                (adapter['LinkSpeed'] as String).replaceAll(' Mbps', '')),
            type: _getInterfaceType(adapter['InterfaceType'] as int),
          ));
        }
      }
      return adapters;
    } catch (e) {
      await _logManager.logError(
          'Error getting network adapters: $e', 'NetworkMonitorService');
      return [];
    }
  }

  // 启用/禁用网络适配器
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 使用 PowerShell 启用/禁用网络适配器
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          enabled
              ? r'Enable-NetAdapter -Name "$adapterId" -Confirm:$false'
              : r'Disable-NetAdapter -Name "$adapterId" -Confirm:$false'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      return result.exitCode == 0;
    } catch (e) {
      await _logManager.logError(
          'Error setting adapter enabled: $e', 'NetworkMonitorService');
      return false;
    }
  }

  // 扫描端口
  Future<List<PortInfo>> scanPorts(
      String ipAddress, int startPort, int endPort, ScanType type) async {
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
        final socket = await Socket.connect(ipAddress, port,
            timeout: const Duration(milliseconds: 500));
        socket.close();
        ports.add(PortInfo(
          ipAddress: ipAddress,
          port: port,
          isOpen: true,
          serviceName: _getServiceName(port),
          protocol: 'TCP',
          responseTime: 0,
        ));
      } catch (e) {
        // 端口关闭，忽略错误
      }
      // 每扫描100个端口暂停一下，避免占用过多资源
      if (port % 100 == 0) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
    return ports;
  }

  // 获取端口占用情况
  Future<List<PortOccupancy>> getPortOccupancies() async {
    try {
      // 使用 netstat 命令获取端口占用情况
      final result = await Process.run(
        'netstat',
        ['-ano'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw Exception('Failed to get port occupancies: ${result.stderr}');
      }
      final lines = result.stdout.split('\n');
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
          final processResult = await Process.run(
            'tasklist',
            ['/FI', 'PID eq $processId', '/FO', 'CSV', '/NH'],
            stdoutEncoding: utf8,
          );
          if (processResult.exitCode == 0 && processResult.stdout.isNotEmpty) {
            final processLine = processResult.stdout.trim().split(',');
            if (processLine.isNotEmpty) {
              processName = processLine[0].replaceAll('"', '');
            }
          }
        } catch (e) {
          // 忽略获取进程名称的错误
        }
        occupancies.add(PortOccupancy(
          port: port,
          protocol: protocol,
          localAddress: localAddress,
          processId: processId,
          processName: processName,
          occupyTime: DateTime.now(),
        ));
      }
      return occupancies;
    } catch (e) {
      await _logManager.logError(
          'Error getting port occupancies: $e', 'NetworkMonitorService');
      return [];
    }
  }

  // 测试网络连通性
  Future<PingResult> ping(String host, {int count = 4}) async {
    try {
      // 使用系统 ping 命令
      final result = await Process.run(
        'ping',
        ['-n', '$count', host],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        // 解析 ping 结果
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
    } catch (e) {
      await _logManager.logError(
          'Error pinging host: $e', 'NetworkMonitorService');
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
  Stream<NetworkSpeed> startSpeedMonitoring() {
    final controller = StreamController<NetworkSpeed>();
    _speedControllers.add(controller);
    // 如果定时器未启动，则启动
    _speedTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      final speed = await getNetworkSpeed();
      for (final controller in _speedControllers) {
        controller.add(speed);
      }
    });
    return controller.stream;
  }

  // 停止实时网络速度监控
  void stopSpeedMonitoring(Stream<NetworkSpeed> stream) {
    _speedControllers.removeWhere((controller) => controller.stream == stream);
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
      mask & 0xFF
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
