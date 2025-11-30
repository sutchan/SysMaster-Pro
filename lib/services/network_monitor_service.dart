// 文件名: network_monitor_service.dart
// 版本号: 1.0.6
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 网络监控服务，提供网络速度、流量、连接和适配器监控功能

import 'dart:async';
import 'package:sysmaster_pro/models/network_info.dart';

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
        uploadSpeed: uploadSpeed,
        downloadSpeed: downloadSpeed,
        uploadBytes: uploadBytes,
        downloadBytes: downloadBytes,
        timestamp: now,
      );
    } catch (e) {
      print('获取网络速度失败: $e');
      // 返回默认值
      return NetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        uploadBytes: 0,
        downloadBytes: 0,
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
      List<NetworkSpeed> historicalData = [];
      
      // 根据时间范围生成模拟历史数据
      int dataPoints = range == TimeRange.day ? 24 : range == TimeRange.week ? 7 : 30;
      
      for (int i = 0; i < dataPoints; i++) {
        final timestamp = now.subtract(Duration(
          hours: range == TimeRange.day ? i : 0,
          days: range == TimeRange.week || range == TimeRange.month ? i : 0,
        ));
        
        historicalData.add(NetworkSpeed(
          uploadSpeed: 50 + (i * 10) + (DateTime.now().millisecondsSinceEpoch % 100),
          downloadSpeed: 100 + (i * 20) + (DateTime.now().millisecondsSinceEpoch % 200),
          uploadBytes: (50 + (i * 10)) * 1024,
          downloadBytes: (100 + (i * 20)) * 1024,
          timestamp: timestamp,
        ));
      }
      
      // 计算总流量
      int totalUpload = historicalData.fold(0, (sum, item) => sum + item.uploadBytes);
      int totalDownload = historicalData.fold(0, (sum, item) => sum + item.downloadBytes);
      
      return NetworkTraffic(
        totalUpload: totalUpload ~/ 1024,
        totalDownload: totalDownload ~/ 1024,
        totalTraffic: (totalUpload + totalDownload) ~/ 1024,
        historicalData: historicalData,
        timeRange: range,
      );
    } catch (e) {
      print('获取网络流量失败: $e');
      // 返回默认值
      return NetworkTraffic(
        totalUpload: 0,
        totalDownload: 0,
        totalTraffic: 0,
        historicalData: [],
        timeRange: range,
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
        pid: 1234,
        processName: 'chrome.exe',
        protocol: NetworkProtocol.tcp,
        localAddress: '192.168.1.100',
        localPort: 54321,
        remoteAddress: '104.26.10.129',
        remotePort: 443,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 30)),
      ));
      
      connections.add(NetworkConnection(
        pid: 5678,
        processName: 'firefox.exe',
        protocol: NetworkProtocol.tcp,
        localAddress: '192.168.1.100',
        localPort: 65432,
        remoteAddress: '91.198.174.192',
        remotePort: 443,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 15)),
      ));
      
      connections.add(NetworkConnection(
        pid: 9012,
        processName: 'system',
        protocol: NetworkProtocol.tcp,
        localAddress: '0.0.0.0',
        localPort: 80,
        remoteAddress: '0.0.0.0',
        remotePort: 0,
        status: ConnectionStatus.listening,
        startTime: DateTime.now().subtract(const Duration(hours: 2)),
      ));
      
      // 模拟 UDP 连接数据
      connections.add(NetworkConnection(
        pid: 3456,
        processName: 'discord.exe',
        protocol: NetworkProtocol.udp,
        localAddress: '192.168.1.100',
        localPort: 50000,
        remoteAddress: '162.159.136.233',
        remotePort: 5000,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 45)),
      ));
      
      return connections;
    } catch (e) {
      print('获取网络连接失败: $e');
      return [];
    }
  }

  /// 关闭网络连接
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 这里应该调用 Windows API 关闭实际的网络连接
      // 目前返回模拟结果，实际实现需要使用 ffi 调用 Windows API
      print('关闭网络连接: ${connection.localAddress}:${connection.localPort} -> ${connection.remoteAddress}:${connection.remotePort}');
      return true;
    } catch (e) {
      print('关闭网络连接失败: $e');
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
        status: AdapterStatus.up,
        speed: 1000,
        macAddress: '00:11:22:33:44:55',
        ipAddresses: ['192.168.1.100', 'fe80::1234:5678:9abc:def0'],
        dnsServers: ['8.8.8.8', '8.8.4.4'],
        gateway: '192.168.1.1',
        subnetMask: '255.255.255.0',
      ));
      
      adapters.add(NetworkAdapter(
        id: 'Wi-Fi0',
        name: 'Wi-Fi',
        description: 'Intel(R) Dual Band Wireless-AC 8265',
        status: AdapterStatus.down,
        speed: 0,
        macAddress: '66:77:88:99:AA:BB',
        ipAddresses: [],
        dnsServers: [],
        gateway: '',
        subnetMask: '',
      ));
      
      adapters.add(NetworkAdapter(
        id: 'Loopback0',
        name: '本地连接* 1',
        description: 'Microsoft Loopback Adapter',
        status: AdapterStatus.up,
        speed: 10000,
        macAddress: 'CC:DD:EE:FF:00:11',
        ipAddresses: ['127.0.0.1', '::1'],
        dnsServers: [],
        gateway: '',
        subnetMask: '255.0.0.0',
      ));
      
      return adapters;
    } catch (e) {
      print('获取网络适配器失败: $e');
      return [];
    }
  }

  /// 启用/禁用网络适配器
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 这里应该调用 Windows API 启用/禁用实际的网络适配器
      // 目前返回模拟结果，实际实现需要使用 ffi 调用 Windows API
      print('${enabled ? '启用' : '禁用'}网络适配器: $adapterId');
      return true;
    } catch (e) {
      print('${enabled ? '启用' : '禁用'}网络适配器失败: $e');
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
