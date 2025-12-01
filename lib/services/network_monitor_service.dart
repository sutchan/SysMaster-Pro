// File: network_monitor_service.dart
// Version: 1.0.8
// Date: 2025-12-01
// Author: Sut
// Description: 网络监控服务，用于监控网络速度、流量、连接和适配器

import 'dart:async';
import '../models/network_info.dart';
import '../modules/log_manager.dart';

/// 网络监控服务，用于监控和管理网络连接
/// 实现了单例模式，提供网络速度、流量、连接和适配器的监控功能
class NetworkMonitorService {
  // 单例实例
  static final NetworkMonitorService _instance = NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();

  // 速度更新间隔（毫秒）
  static const int _speedUpdateInterval = 1000;
  
  // 网络流量统计变量
  int _lastUploadBytes = 0;
  int _lastDownloadBytes = 0;
  DateTime _lastUpdateTime = DateTime.now();

  // 网络速度流控制器
  final StreamController<NetworkSpeed> _networkSpeedController = StreamController<NetworkSpeed>.broadcast();
  
  // 速度更新定时器
  Timer? _speedUpdateTimer;

  /// 网络速度流，外部可订阅获取实时网络速度
  Stream<NetworkSpeed> get networkSpeedStream => _networkSpeedController.stream;

  /// 获取当前网络速度
  /// 返回上传和下载速度，单位为KB/s
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      // 后续将通过Windows API获取真实网络速度
      // 目前使用模拟数据，后续将通过ffi调用Windows API
      final now = DateTime.now();
      final elapsed = now.difference(_lastUpdateTime).inMilliseconds / 1000.0;
      
      // 生成模拟的网络流量数据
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
      // 发生错误时返回默认值
      return NetworkSpeed(
        downloadSpeed: 0,
        uploadSpeed: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 获取网络流量统计
  /// 根据指定时间范围返回网络总流量
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      // 后续将通过Windows API获取真实网络流量
      // 目前使用模拟数据，后续将通过ffi调用Windows API
      final now = DateTime.now();
      
      // 生成模拟的网络流量数据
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
      // 发生错误时返回默认值
      return NetworkTraffic(
        totalDownload: 0,
        totalUpload: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 获取网络连接列表
  /// 返回当前系统所有网络连接信息
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      // 后续将通过Windows API获取真实网络连接
      // 目前使用模拟数据，后续将通过ffi调用Windows API
      List<NetworkConnection> connections = [];
      
      // 添加模拟的TCP连接
      connections.add(NetworkConnection(
        id: '1',
        localIp: '192.168.1.100',
        remoteIp: '104.26.10.129',
        localPort: 54321,
        remotePort: 443,
        protocol: NetworkProtocol.tcp,
        processName: 'Chrome',
        processId: 1234,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 5)),
      ));
      
      connections.add(NetworkConnection(
        id: '2',
        localIp: '192.168.1.100',
        remoteIp: '103.235.46.195',
        localPort: 54322,
        remotePort: 443,
        protocol: NetworkProtocol.tcp,
        processName: 'Firefox',
        processId: 5678,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 10)),
      ));
      
      return connections;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('获取网络连接失败: $e', 'NetworkMonitorService');
      // 发生错误时返回空列表
      return [];
    }
  }

  /// 获取网络适配器列表
  /// 返回当前系统所有网络适配器信息
  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      // 后续将通过Windows API获取真实网络适配器
      // 目前使用模拟数据，后续将通过ffi调用Windows API
      List<NetworkAdapter> adapters = [];
      
      // 添加模拟的以太网适配器
      adapters.add(NetworkAdapter(
        id: '1',
        name: '以太网',
        description: 'Intel(R) Ethernet Connection (7) I219-V',
        macAddress: '00:1A:2B:3C:4D:5E',
        ipAddresses: ['192.168.1.100'],
        subnetMask: '255.255.255.0',
        defaultGateway: '192.168.1.1',
        dnsServers: ['8.8.8.8', '1.1.1.1'],
        status: AdapterStatus.enabled,
        speed: 1000000000,
        isWireless: false,
      ));
      
      // 添加模拟的Wi-Fi适配器
      adapters.add(NetworkAdapter(
        id: '2',
        name: 'Wi-Fi',
        description: 'Intel(R) Wireless-AC 9560 160MHz',
        macAddress: '00:1A:2B:3C:4D:5F',
        ipAddresses: [],
        subnetMask: '',
        defaultGateway: '',
        dnsServers: [],
        status: AdapterStatus.disabled,
        speed: 867000000,
        isWireless: true,
      ));
      
      return adapters;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('获取网络适配器失败: $e', 'NetworkMonitorService');
      // 发生错误时返回空列表
      return [];
    }
  }

  /// 关闭网络连接
  /// 根据连接信息关闭指定的网络连接
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 后续将通过Windows API关闭真实网络连接
      // 目前使用模拟实现，后续将通过ffi调用Windows API
      final logManager = LogManager();
      await logManager.logInfo('关闭网络连接: ${connection.localIp}:${connection.localPort} -> ${connection.remoteIp}:${connection.remotePort}', 'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('关闭网络连接失败: $e', 'NetworkMonitorService');
      return false;
    }
  }

  /// 启用或禁用网络适配器
  /// 根据适配器ID设置适配器的启用状态
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 后续将通过Windows API启用或禁用真实网络适配器
      // 目前使用模拟实现，后续将通过ffi调用Windows API
      final logManager = LogManager();
      await logManager.logInfo('${enabled ? '启用' : '禁用'}网络适配器: $adapterId', 'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('${enabled ? '启用' : '禁用'}网络适配器失败: $e', 'NetworkMonitorService');
      return false;
    }
  }

  /// 开始网络监控
  /// 启动定时器，定期更新网络速度并通过流广播
  void startMonitoring() {
    if (_speedUpdateTimer != null && _speedUpdateTimer!.isActive) {
      return;
    }
    
    _speedUpdateTimer = Timer.periodic(const Duration(milliseconds: _speedUpdateInterval), (timer) async {
      final speed = await getNetworkSpeed();
      _networkSpeedController.add(speed);
    });
  }

  /// 停止网络监控
  /// 取消定时器，停止更新网络速度
  void stopMonitoring() {
    _speedUpdateTimer?.cancel();
  }

  /// 释放资源
  /// 关闭定时器和流控制器，防止内存泄漏
  void dispose() {
    stopMonitoring();
    _networkSpeedController.close();
  }
}