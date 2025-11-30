// 文件名: network_monitor_provider.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 网络监控提供者，用于管理网络监控数据

import 'package:flutter/foundation.dart';
import '../models/network_info.dart';
import '../services/network_monitor_service.dart';
import '../modules/log_manager.dart';

/// 网络监控提供者
class NetworkMonitorProvider extends ChangeNotifier {
  // 网络速度
  NetworkSpeed? _networkSpeed;
  
  // 网络流量
  NetworkTraffic? _networkTraffic;
  
  // 网络连接列表
  List<NetworkConnection> _networkConnections = [];
  
  // 网络适配器列表
  List<NetworkAdapter> _networkAdapters = [];
  
  // 是否正在加载
  bool _isLoading = false;
  
  // 网络监控服务
  final NetworkMonitorService _networkMonitorService = NetworkMonitorService();
  
  // 获取网络速度
  NetworkSpeed? get networkSpeed => _networkSpeed;
  
  // 获取网络流量
  NetworkTraffic? get networkTraffic => _networkTraffic;
  
  // 获取网络连接列表
  List<NetworkConnection> get networkConnections => _networkConnections;
  
  // 获取网络适配器列表
  List<NetworkAdapter> get networkAdapters => _networkAdapters;
  
  // 获取加载状态
  bool get isLoading => _isLoading;
  
  /// 初始化网络监控
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // 加载初始数据
      await loadNetworkData();
      
      // 开始监听网络速度变化
      _startMonitoring();
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('初始化网络监控失败: $e', 'NetworkMonitorProvider');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// 加载网络数据
  Future<void> loadNetworkData() async {
    try {
      // 并行加载网络数据
      final futures = [
        _networkMonitorService.getNetworkSpeed(),
        _networkMonitorService.getNetworkTraffic(TimeRange.lastHour),
        _networkMonitorService.getNetworkConnections(),
        _networkMonitorService.getNetworkAdapters(),
      ];
      
      final results = await Future.wait(futures);
      
      _networkSpeed = results[0] as NetworkSpeed;
      _networkTraffic = results[1] as NetworkTraffic;
      _networkConnections = results[2] as List<NetworkConnection>;
      _networkAdapters = results[3] as List<NetworkAdapter>;
      
      notifyListeners();
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('加载网络数据失败: $e', 'NetworkMonitorProvider');
    }
  }
  
  /// 开始监控网络速度
  void _startMonitoring() {
    // 监听网络速度变化
    _networkMonitorService.networkSpeedStream.listen((speed) {
      _networkSpeed = speed;
      notifyListeners();
    });
  }
  
  /// 关闭网络连接
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      final result = await _networkMonitorService.closeConnection(connection);
      if (result) {
        // 从列表中移除已关闭的连接
        _networkConnections.removeWhere((conn) => conn.id == connection.id);
        notifyListeners();
      }
      return result;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('关闭网络连接失败: $e', 'NetworkMonitorProvider');
      return false;
    }
  }
  
  /// 启用/禁用网络适配器
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      final result = await _networkMonitorService.setAdapterEnabled(adapterId, enabled);
      if (result) {
        // 更新适配器状态
        final index = _networkAdapters.indexWhere((adapter) => adapter.id == adapterId);
        if (index != -1) {
          final adapter = _networkAdapters[index];
          _networkAdapters[index] = NetworkAdapter(
            id: adapter.id,
            name: adapter.name,
            description: adapter.description,
            macAddress: adapter.macAddress,
            ipAddresses: adapter.ipAddresses,
            subnetMask: adapter.subnetMask,
            defaultGateway: adapter.defaultGateway,
            dnsServers: adapter.dnsServers,
            status: enabled ? AdapterStatus.enabled : AdapterStatus.disabled,
            speed: adapter.speed,
            isWireless: adapter.isWireless,
          );
          notifyListeners();
        }
      }
      return result;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('启用/禁用网络适配器失败: $e', 'NetworkMonitorProvider');
      return false;
    }
  }
  
  /// 刷新网络连接列表
  Future<void> refreshNetworkConnections() async {
    try {
      _networkConnections = await _networkMonitorService.getNetworkConnections();
      notifyListeners();
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('刷新网络连接列表失败: $e', 'NetworkMonitorProvider');
    }
  }
  
  /// 刷新网络适配器列表
  Future<void> refreshNetworkAdapters() async {
    try {
      _networkAdapters = await _networkMonitorService.getNetworkAdapters();
      notifyListeners();
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('刷新网络适配器列表失败: $e', 'NetworkMonitorProvider');
    }
  }
}