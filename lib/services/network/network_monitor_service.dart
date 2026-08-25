// lib/services/network/network_monitor_service.dart v1.8.13
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../../models/network_info.dart';
import '../../modules/log_manager.dart';
import '../../utils/command_executor.dart';

/// 将 ConvertTo-Json 输出规范为 Map 列表。
/// 注意：PowerShell ConvertTo-Json 对单元素集合默认返回单个对象（Map）而非数组，
/// 直接 `as List` 会抛 TypeError，故统一在此处理（BUG-FIX: 单网卡场景）。
List<Map<String, dynamic>> _decodeJsonList(String output) {
  final decoded = jsonDecode(output);
  if (decoded is List) {
    return decoded
        .whereType<Map<Object?, Object?>>()
        .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }
  if (decoded is Map) {
    return [
      decoded.map((k, v) => MapEntry(k.toString(), v))
    ];
  }
  return [];
}

// 网络监控服务，用于监控和管理网络连接
// 实现了单例模式，提供网络速度、流量、连接和适配器的监控功能
class NetworkMonitorService {
  // 单例实例
  static final NetworkMonitorService _instance =
      NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();
  // 速度更新间隔（毫秒）
  static const int _speedUpdateInterval = 1000;
  // 网络流量统计数据
  int _lastUploadBytes = 0;
  int _lastDownloadBytes = 0;
  DateTime _lastUpdateTime = DateTime.now();
  // 网络速度流控制器
  final StreamController<NetworkSpeed> _networkSpeedController =
      StreamController<NetworkSpeed>.broadcast();
  // 速度更新定时器
  Timer? _speedUpdateTimer;
  // 网络速度流，外部可以获取实时网络速度
  Stream<NetworkSpeed> get networkSpeedStream => _networkSpeedController.stream;
  // 获取当前网络速度
  // 返回上传和下载速度，单位为KB/s
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      final now = DateTime.now();
      final elapsed = now.difference(_lastUpdateTime).inMilliseconds / 1000.0;

      // 平台特定实现
      if (Platform.isWindows) {
        // 使用PowerShell获取网络适配器统计数据
        final result = await CommandExecutor.run('powershell', [
          '-Command',
          'Get-NetAdapterStatistics | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json'
        ], timeout: Duration(seconds: 10), runInShell: false);
        final output = result.stdout.toString().trim();
        if (output.isNotEmpty) {
          // 解析JSON数据；单网卡时为 Map 而非 List，需规范化
          final adapters = _decodeJsonList(output);
          int totalUploadBytes = 0;
          int totalDownloadBytes = 0;
          for (final adapterMap in adapters) {
            totalUploadBytes += (adapterMap['SentBytes'] as int?) ?? 0;
            totalDownloadBytes += (adapterMap['ReceivedBytes'] as int?) ?? 0;
          }
          // 计算速度
          final uploadSpeed = (_lastUploadBytes == 0)
              ? 0.0
              : (totalUploadBytes - _lastUploadBytes) / elapsed / 1024.0;
          final downloadSpeed = (_lastDownloadBytes == 0)
              ? 0.0
              : (totalDownloadBytes - _lastDownloadBytes) / elapsed / 1024.0;
          _lastUploadBytes = totalUploadBytes;
          _lastDownloadBytes = totalDownloadBytes;
          _lastUpdateTime = now;
          return NetworkSpeed(
            downloadSpeed: downloadSpeed.toInt(),
            uploadSpeed: uploadSpeed.toInt(),
            timestamp: now,
          );
        }
      } else {
        // 非Windows平台默认实现
        // 这里可以根据不同平台添加对应的实现
        // 当前返回默认值，模拟速度增长
        final uploadSpeed = (_lastUploadBytes == 0)
            ? 0.0
            : (1024 * 10) / elapsed / 1024.0; // 模拟10KB/s上传速度
        final downloadSpeed = (_lastDownloadBytes == 0)
            ? 0.0
            : (1024 * 50) / elapsed / 1024.0; // 模拟50KB/s下载速度
        _lastUploadBytes += 1024 * 10; // 增加10KB
        _lastDownloadBytes += 1024 * 50; // 增加50KB
        _lastUpdateTime = now;
        return NetworkSpeed(
          downloadSpeed: downloadSpeed.toInt(),
          uploadSpeed: uploadSpeed.toInt(),
          timestamp: now,
        );
      }

      // 如果获取失败，返回默认值
      return NetworkSpeed(
        downloadSpeed: 0,
        uploadSpeed: 0,
        timestamp: now,
      );
    } on Object catch (e, StackTrace stackTrace) {
      final logManager = LogManager();
      await logManager.logError('获取网络速度错误: $e', 'NetworkMonitorService', stackTrace);
      // 发生错误时返回默认值
      return NetworkSpeed(
        downloadSpeed: 0,
        uploadSpeed: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  // 获取网络流量统计
  // 根据指定时间范围返回网络总流量
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取网络适配器统计数据
        final result = await CommandExecutor.run('powershell', [
          '-Command',
          'Get-NetAdapterStatistics | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json'
        ], timeout: Duration(seconds: 10), runInShell: false);
        final output = result.stdout.toString().trim();
        if (output.isNotEmpty) {
          // 解析JSON数据；单网卡时为 Map 而非 List，需规范化
          final adapters = _decodeJsonList(output);
          int totalUpload = 0;
          int totalDownload = 0;
          for (final adapterMap in adapters) {
            totalUpload += (adapterMap['SentBytes'] as int?) ?? 0;
            totalDownload += (adapterMap['ReceivedBytes'] as int?) ?? 0;
          }
          return NetworkTraffic(
            totalDownload: totalDownload,
            totalUpload: totalUpload,
            timestamp: DateTime.now(),
          );
        }
      } else {
        // 非Windows平台默认实现
        // 模拟返回一些流量数据
        return NetworkTraffic(
          totalDownload: 1024 * 1024 * 100, // 100MB
          totalUpload: 1024 * 1024 * 20, // 20MB
          timestamp: DateTime.now(),
        );
      }

      // 如果获取失败，返回默认值
      return NetworkTraffic(
        totalDownload: 0,
        totalUpload: 0,
        timestamp: DateTime.now(),
      );
    } on Object catch (e, StackTrace stackTrace) {
      final logManager = LogManager();
      await logManager.logError('获取网络流量错误: $e', 'NetworkMonitorService', stackTrace);
      // 发生错误时返回默认值
      return NetworkTraffic(
        totalDownload: 0,
        totalUpload: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  // 获取网络连接列表
  // 返回当前系统所有网络连接信息
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取网络连接信息
        final result = await CommandExecutor.run('powershell', [
          '-Command',
          'Get-NetTCPConnection | Where-Object { \$_.State -eq "Established" } | Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, OwningProcess | ConvertTo-Json'
        ], timeout: Duration(seconds: 10), runInShell: false);
        final output = result.stdout.toString().trim();
        List<NetworkConnection> connections = [];
        if (output.isNotEmpty) {
          final connectionList = _decodeJsonList(output);
          for (int i = 0; i < connectionList.length; i++) {
            final connection = connectionList[i];
            // 获取进程名
            String processName = '';
            try {
              // 仅接受纯数字 PID，防止命令注入（SEC-001）
              final owningPid = int.tryParse(connection['OwningProcess'].toString());
              if (owningPid == null) continue;
              final processResult = await CommandExecutor.run('powershell', [
                '-Command',
                "Get-Process -Id ${owningPid.toString()} | Select-Object Name | ConvertTo-Json"
              ], timeout: Duration(seconds: 10), runInShell: false);
              final processOutput = processResult.stdout.toString().trim();
              if (processOutput.isNotEmpty) {
                final processInfo =
                    jsonDecode(processOutput) as Map<String, dynamic>;
                processName = processInfo['Name'] as String;
              }
            } on Object catch (e, StackTrace st) {
              processName = 'Unknown';
            }
            connections.add(NetworkConnection(
              id: (i + 1).toString(),
              localIp: connection['LocalAddress'] as String? ?? '',
              remoteIp: connection['RemoteAddress'] as String? ?? '',
              localPort: connection['LocalPort'] as int? ?? 0,
              remotePort: connection['RemotePort'] as int? ?? 0,
              protocol: NetworkProtocol.tcp,
              processName: processName,
              processId: connection['OwningProcess'] as int? ?? 0,
              status: ConnectionStatus.established,
              startTime: DateTime.now().subtract(
                  const Duration(minutes: 5)), // 临时使用当前时间减去5分钟，后续将获取真实的连接建立时间
            ));
          }
        }
        return connections;
      } else {
        // 非Windows平台默认实现
        // 返回模拟的连接列表
        return [
          NetworkConnection(
            id: '1',
            localIp: '127.0.0.1',
            remoteIp: '127.0.0.1',
            localPort: 12345,
            remotePort: 8080,
            protocol: NetworkProtocol.tcp,
            processName: 'SimulatedProcess',
            processId: 1234,
            status: ConnectionStatus.established,
            startTime: DateTime.now().subtract(const Duration(minutes: 1)),
          ),
          NetworkConnection(
            id: '2',
            localIp: '192.168.1.100',
            remoteIp: '8.8.8.8',
            localPort: 54321,
            remotePort: 53,
            protocol: NetworkProtocol.udp,
            processName: 'SimulatedDNS',
            processId: 5678,
            status: ConnectionStatus.established,
            startTime: DateTime.now().subtract(const Duration(minutes: 3)),
          ),
        ];
      }
    } on Object catch (e, StackTrace stackTrace) {
      final logManager = LogManager();
      await logManager.logError('获取网络连接错误: $e', 'NetworkMonitorService', stackTrace);
      // 发生错误时返回空列表
      return [];
    }
  }

  // 获取网络适配器列表
  // 返回当前系统所有网络适配器信息
  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取网络适配器信息
        final result = await CommandExecutor.run('powershell', [
          '-Command',
          'Get-NetAdapter | Select-Object Name, InterfaceDescription, MacAddress, Status, LinkSpeed, MediaType | ConvertTo-Json'
        ], timeout: Duration(seconds: 10), runInShell: false);
        final output = result.stdout.toString().trim();
        List<NetworkAdapter> adapters = [];
        if (output.isNotEmpty) {
          final adapterList = _decodeJsonList(output);
          for (int i = 0; i < adapterList.length; i++) {
            final adapter = adapterList[i];
            // 适配器名来自系统命令输出（外部数据），拼入 PowerShell 前需转义单引号，
            // 防止含 ' 的名称逃逸注入（SEC-010）。
            final alias = (adapter['Name'] as String? ?? '').replaceAll("'", "''");
            // 获取IP地址信息
            final ipResult = await CommandExecutor.run('powershell', [
              '-Command',
              "Get-NetIPAddress -InterfaceAlias '$alias' -AddressFamily IPv4 | Select-Object IPAddress, PrefixLength | ConvertTo-Json"
            ], timeout: Duration(seconds: 10), runInShell: false);
            final ipOutput = ipResult.stdout.toString().trim();
            List<String> ipAddresses = [];
            String subnetMask = '';
            if (ipOutput.isNotEmpty) {
              final ipInfo = jsonDecode(ipOutput) as Map<String, dynamic>;
              final ipAddr = ipInfo['IPAddress'];
              if (ipAddr != null) ipAddresses.add(ipAddr.toString());
              // 计算子网掩码（修正位运算对齐，支持非 8 倍数前缀，如 /20 /22 /28）
              final prefixLength = ipInfo['PrefixLength'] as int? ?? 0;
              final maskInt = prefixLength <= 0
                  ? 0
                  : (0xFFFFFFFF << (32 - prefixLength)) & 0xFFFFFFFF;
              subnetMask =
                  '${(maskInt >> 24) & 0xFF}.${(maskInt >> 16) & 0xFF}.${(maskInt >> 8) & 0xFF}.${maskInt & 0xFF}';
            }
            // 获取默认网关
            final gatewayResult = await CommandExecutor.run('powershell', [
              '-Command',
              "Get-NetRoute -InterfaceAlias '$alias' -DestinationPrefix '0.0.0.0/0' | Select-Object NextHop | ConvertTo-Json"
            ], timeout: Duration(seconds: 10), runInShell: false);
            final gatewayOutput = gatewayResult.stdout.toString().trim();
            String defaultGateway = '';
            if (gatewayOutput.isNotEmpty) {
              final gatewayInfo =
                  jsonDecode(gatewayOutput) as Map<String, dynamic>;
              defaultGateway = gatewayInfo['NextHop']?.toString() ?? '';
            }
            // 获取DNS服务器
            final dnsResult = await CommandExecutor.run('powershell', [
              '-Command',
              "Get-DnsClientServerAddress -InterfaceAlias '$alias' -AddressFamily IPv4 | Select-Object ServerAddresses | ConvertTo-Json"
            ], timeout: Duration(seconds: 10), runInShell: false);
            final dnsOutput = dnsResult.stdout.toString().trim();
            List<String> dnsServers = [];
            if (dnsOutput.isNotEmpty) {
              final dnsInfo = jsonDecode(dnsOutput) as Map<String, dynamic>;
              final servers = dnsInfo['ServerAddresses'];
              if (servers is List) {
                dnsServers = servers.map((e) => e.toString()).toList();
              }
            }
            adapters.add(NetworkAdapter(
              id: (i + 1).toString(),
              name: adapter['Name'] as String? ?? '',
              description: adapter['InterfaceDescription'] as String? ?? '',
              macAddress: adapter['MacAddress'] as String? ?? '',
              ipAddresses: ipAddresses,
              subnetMask: subnetMask,
              defaultGateway: defaultGateway,
              dnsServers: dnsServers,
              status: adapter['Status'] == 'Up'
                  ? AdapterStatus.enabled
                  : AdapterStatus.disabled,
              speed: int.tryParse(
                      (adapter['LinkSpeed'] as String? ?? '')
                          .replaceAll(RegExp(r'[^0-9]'), '')) ??
                  0,
              isWireless: (adapter['MediaType'] as String? ?? '')
                  .contains('Wireless'),
            ));
          }
        }
        return adapters;
      } else {
        // 非Windows平台默认实现
        // 返回模拟的适配器列表
        return [
          NetworkAdapter(
            id: '1',
            name: 'Ethernet',
            description: 'Simulated Ethernet Adapter',
            macAddress: '00:11:22:33:44:55',
            ipAddresses: ['192.168.1.100'],
            subnetMask: '255.255.255.0',
            defaultGateway: '192.168.1.1',
            dnsServers: ['8.8.8.8', '8.8.4.4'],
            status: AdapterStatus.enabled,
            speed: 1000000000, // 1Gbps
            isWireless: false,
          ),
          NetworkAdapter(
            id: '2',
            name: 'Wi-Fi',
            description: 'Simulated Wireless Adapter',
            macAddress: 'AA:BB:CC:DD:EE:FF',
            ipAddresses: ['192.168.1.101'],
            subnetMask: '255.255.255.0',
            defaultGateway: '192.168.1.1',
            dnsServers: ['8.8.8.8', '8.8.4.4'],
            status: AdapterStatus.disabled,
            speed: 54000000, // 54Mbps
            isWireless: true,
          ),
        ];
      }
    } on Object catch (e, StackTrace stackTrace) {
      final logManager = LogManager();
      await logManager.logError('获取网络适配器错误: $e', 'NetworkMonitorService', stackTrace);
      // 发生错误时返回空列表
      return [];
    }
  }

  // 关闭网络连接
  // 根据连接信息关闭指定的网络连接
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 后续将通过Windows API关闭真实网络连接
      // 当前使用模拟实现，后续将通过ffi调用Windows API
      final logManager = LogManager();
      await logManager.logInfo(
          '关闭网络连接: ${connection.localIp}:${connection.localPort} -> ${connection.remoteIp}:${connection.remotePort}',
          'NetworkMonitorService');
      return true;
    } on Object catch (e, StackTrace stackTrace) {
      final logManager = LogManager();
      await logManager.logError('关闭网络连接错误: $e', 'NetworkMonitorService', stackTrace);
      return false;
    }
  }

  // 启用或禁用网络适配器
  // 根据适配器ID设置适配器的启用状态
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 后续将通过Windows API启用或禁用真实网络适配器
      // 当前使用模拟实现，后续将通过ffi调用Windows API
      final logManager = LogManager();
      await logManager.logInfo(
          '${enabled ? '启用' : '禁用'}网络适配器: $adapterId', 'NetworkMonitorService');
      return true;
    } on Object catch (e, StackTrace stackTrace) {
      final logManager = LogManager();
      await logManager.logError(
          '${enabled ? '启用' : '禁用'}网络适配器错误: $e', 'NetworkMonitorService', stackTrace);
      return false;
    }
  }

  // 开始网络监控
  // 启动定时器，定期更新网络速度并通过流推送
  void startMonitoring() {
    if (_speedUpdateTimer != null && _speedUpdateTimer!.isActive) {
      return;
    }
    _speedUpdateTimer = Timer.periodic(
        const Duration(milliseconds: _speedUpdateInterval), (timer) async {
      final speed = await getNetworkSpeed();
      _networkSpeedController.add(speed);
    });
  }

  // 停止网络监控
  // 取消定时器，停止更新网络速度
  void stopMonitoring() {
    _speedUpdateTimer?.cancel();
  }

  // 释放资源
  // 取消定时器和流控制器，防止内存泄漏
  void dispose() {
    stopMonitoring();
    _networkSpeedController.close();
  }
}
