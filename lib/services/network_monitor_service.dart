// 文件名: network_monitor_service.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 网络监控服务，提供网络速度、流量、连接和适配器监控功能
import 'dart:async';
import 'package:sysmaster_pro/models/network_info.dart';
import '../modules/log_manager.dart';

/// 网络监控服务类
class NetworkMonitorService {
  // 单例实例
  static final NetworkMonitorService _instance = NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();

  // 网络速度更新频率（毫秒）
  static const int _speedUpdateInterval = 1000;
  
  // 上次获取的网络字节数
  int _lastUploadBytes = 0;
  int _lastDownloadBytes = 0;
  DateTime _lastUpdateTime = DateTime.now();

  /// 获取网络速度
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      // 这里应该调用 Windows API 获取实际的网络速度数据
      // 目前返回模拟数据，实际实现需要使用 ffi 调用 Windows API
      final now = DateTime.now();
      final elapsed = now.difference(_lastUpdateTime).inMilliseconds / 1000.0;
      
      // 模拟数据：随机生成上传和下载速度
      final uploadBytes = _lastUploadBytes + (100000 + (DateTime.now().millisecondsSinceEpoch % 500000)).toInt();
      final downloadBytes = _lastDownloadBytes + (200000 + (DateTime.now().millisecondsSinceEpoch % 1000000)).toInt();
      
      final uploadSpeed = (uploadBytes - _lastUploadBytes) / elapsed / 1024.0;
      final downloadSpeed = (downloadBytes - _lastDownloadBytes) / elapsed / 1024.0;
      
      _lastUploadBytes = uploadBytes;
      _lastDownloadBytes = downloadBytes;
      _lastUpdateTime = now;
      
      return NetworkSpeed(
        downloadSpeed: downloadSpeed.toInt(),
        uploadSpeed: uploadSpeed.toInt(),
        timestamp: now,
      );
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('获取网络速度失败: $e', 'NetworkMonitorService');
      // 返回默认值
      return NetworkSpeed(
        downloadSpeed: 0,
        uploadSpeed: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 获取网络流量
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      // 这里应该调用 Windows API 获取实际的网络流量数据
      // 目前返回模拟数据，实际实现需要使用 ffi 调用 Windows API
      final now = DateTime.now();
      
      // 模拟数据：根据时间范围生成随机流量数据
      final totalUpload = (1000000 + (DateTime.now().millisecondsSinceEpoch % 5000000)).toInt();
      final totalDownload = (2000000 + (DateTime.now().millisecondsSinceEpoch % 10000000)).toInt();
      
      return NetworkTraffic(
        totalDownload: totalDownload,
        totalUpload: totalUpload,
        timestamp: now,
      );
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('获取网络流量失败: $e', 'NetworkMonitorService');
      // 返回默认值
      return NetworkTraffic(
        totalDownload: 0,
        totalUpload: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 获取网络连接
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      // 这里应该调用 Windows API 获取实际的网络连接数据
      // 目前返回模拟数据，实际实现需要使用 ffi 调用 Windows API
      List<NetworkConnection> connections = [];
      
      // 模拟 TCP 连接数据
      connections.add(NetworkConnection(
        id: '1',
        localIp: '192.168.1.100',
        remoteIp: '104.26.10.129',
        localPort: 54321,
        remotePort: 443,
        protocol: NetworkProtocol.tcp,
        processName: 'chrome.exe',
        processId: 1234,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 30)),
      ));
      
      connections.add(NetworkConnection(
        id: '2',
        localIp: '192.168.1.100',
        remoteIp: '91.198.174.192',
        localPort: 65432,
        remotePort: 443,
        protocol: NetworkProtocol.tcp,
        processName: 'firefox.exe',
        processId: 5678,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 15)),
      ));
      
      return connections;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('获取网络连接失败: $e', 'NetworkMonitorService');
      return [];
    }
  }

  /// 关闭网络连接
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 这里应该调用 Windows API 关闭实际的网络连接
      // 目前返回模拟结果，实际实现需要使用 ffi 调用 Windows API
      final logManager = LogManager();
      await logManager.logInfo('关闭网络连接: ${connection.localIp}:${connection.localPort} -> ${connection.remoteIp}:${connection.remotePort}', 'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('关闭网络连接失败: $e', 'NetworkMonitorService');
      return false;
    }
  }

  /// 获取网络适配器
  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      // 这里应该调用 Windows API 获取实际的网络适配器数据
      // 目前返回模拟数据，实际实现需要使用 ffi 调用 Windows API
      List<NetworkAdapter> adapters = [];
      
      adapters.add(NetworkAdapter(
        id: 'Ethernet0',
        name: '以太网',
        description: 'Intel(R) Ethernet Connection (7) I219-V',
        macAddress: '00:11:22:33:44:55',
        ipAddresses: ['192.168.1.100', 'fe80::1234:5678:9abc:def0'],
        subnetMask: '255.255.255.0',
        defaultGateway: '192.168.1.1',
        dnsServers: '8.8.8.8, 8.8.4.4',
        status: AdapterStatus.enabled,
        speed: 1000,
        isWireless: false,
      ));
      
      adapters.add(NetworkAdapter(
        id: 'Wi-Fi0',
        name: 'Wi-Fi',
        description: 'Intel(R) Dual Band Wireless-AC 8265',
        macAddress: '66:77:88:99:AA:BB',
        ipAddresses: [],
        subnetMask: '',
        defaultGateway: '',
        dnsServers: '',
        status: AdapterStatus.disabled,
        speed: 0,
        isWireless: true,
      ));
      
      adapters.add(NetworkAdapter(
        id: 'Loopback0',
        name: '本地连接* 1',
        description: 'Microsoft Loopback Adapter',
        macAddress: 'CC:DD:EE:FF:00:11',
        ipAddresses: ['127.0.0.1', '::1'],
        subnetMask: '255.0.0.0',
        defaultGateway: '',
        dnsServers: '',
        status: AdapterStatus.enabled,
        speed: 10000,
        isWireless: false,
      ));
      
      return adapters;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('获取网络适配器失败: $e', 'NetworkMonitorService');
      return [];
    }
  }

  /// 启用/禁用网络适配器
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 这里应该调用 Windows API 启用/禁用实际的网络适配器
      // 目前返回模拟结果，实际实现需要使用 ffi 调用 Windows API
      final logManager = LogManager();
      await logManager.logInfo('${enabled ? '启用' : '禁用'}网络适配器: $adapterId', 'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('${enabled ? '启用' : '禁用'}网络适配器失败: $e', 'NetworkMonitorService');
      return false;
    }
  }

  /// 监听网络速度变化
  Stream<NetworkSpeed> get networkSpeedStream {
    return Stream.periodic(
      Duration(milliseconds: _speedUpdateInterval),
      (_) => getNetworkSpeed(),
    ).asyncMap((future) => future);
  }
}