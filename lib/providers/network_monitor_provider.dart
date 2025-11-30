// 文件名: network_monitor_provider.dart
// 版本号: 1.0.6
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 网络监控状态管理，使用Provider管理网络监控数据

import 'dart:async';
import 'package:flutter/material.dart';
import '../models/network_info.dart';
import '../services/network_monitor_service.dart';
import '../services/port_monitor_service.dart';
import '../services/network_diagnostic_service.dart';

/// 网络监控状态管理
class NetworkMonitorProvider extends ChangeNotifier {
  /// 网络监控服务
  final NetworkMonitorService _networkMonitorService = NetworkMonitorService();
  
  /// 端口监控服务
  final PortMonitorService _portMonitorService = PortMonitorService();
  
  /// 网络诊断服务
  final NetworkDiagnosticService _networkDiagnosticService = NetworkDiagnosticService();

  /// 当前网络速度
  NetworkSpeed? _currentNetworkSpeed;
  
  /// 网络流量数据
  NetworkTraffic? _networkTraffic;
  
  /// 网络连接列表
  List<NetworkConnection> _networkConnections = [];
  
  /// 网络适配器列表
  List<NetworkAdapter> _networkAdapters = [];
  
  /// 端口占用列表
  List<PortOccupancy> _portOccupancies = [];
  
  /// 端口转发规则列表
  List<PortForwardingRule> _portForwardingRules = [];
  
  /// 诊断报告
  DiagnosticReport? _diagnosticReport;
  
  /// 是否正在监控网络速度
  bool _isMonitoringSpeed = false;
  
  /// 是否正在加载数据
  bool _isLoading = false;
  
  /// 订阅流
  StreamSubscription<NetworkSpeed>? _speedSubscription;

  /// 获取当前网络速度
  NetworkSpeed? get currentNetworkSpeed => _currentNetworkSpeed;
  
  /// 获取网络流量数据
  NetworkTraffic? get networkTraffic => _networkTraffic;
  
  /// 获取网络连接列表
  List<NetworkConnection> get networkConnections => _networkConnections;
  
  /// 获取网络适配器列表
  List<NetworkAdapter> get networkAdapters => _networkAdapters;
  
  /// 获取端口占用列表
  List<PortOccupancy> get portOccupancies => _portOccupancies;
  
  /// 获取端口转发规则列表
  List<PortForwardingRule> get portForwardingRules => _portForwardingRules;
  
  /// 获取诊断报告
  DiagnosticReport? get diagnosticReport => _diagnosticReport;
  
  /// 获取网络速度监控状态
  bool get isMonitoringSpeed => _isMonitoringSpeed;
  
  /// 获取加载状态
  bool get isLoading => _isLoading;

  /// 开始监控网络速度
  void startSpeedMonitoring() {
    if (_isMonitoringSpeed) return;
    
    _speedSubscription = _networkMonitorService.networkSpeedStream.listen((speed) {
      _currentNetworkSpeed = speed;
      notifyListeners();
    });
    
    _isMonitoringSpeed = true;
    notifyListeners();
  }

  /// 停止监控网络速度
  void stopSpeedMonitoring() {
    _speedSubscription?.cancel();
    _isMonitoringSpeed = false;
    notifyListeners();
  }

  /// 初始化数据
  Future<void> initializeData() async {
    await loadAllData();
  }

  /// 加载所有数据
  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // 并行加载数据
      await Future.wait([
        loadNetworkTraffic(),
        loadNetworkConnections(),
        loadNetworkAdapters(),
        loadPortOccupancies(),
        loadPortForwardingRules(),
      ]);
    } catch (e) {
      print('加载网络监控数据失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 加载网络流量数据
  Future<void> loadNetworkTraffic({TimeRange range = TimeRange.day}) async {
    try {
      final traffic = await _networkMonitorService.getNetworkTraffic(range);
      _networkTraffic = traffic;
      notifyListeners();
    } catch (e) {
      print('加载网络流量数据失败: $e');
    }
  }

  /// 加载网络连接数据
  Future<void> loadNetworkConnections() async {
    try {
      final connections = await _networkMonitorService.getNetworkConnections();
      _networkConnections = connections;
      notifyListeners();
    } catch (e) {
      print('加载网络连接数据失败: $e');
    }
  }

  /// 加载网络适配器数据
  Future<void> loadNetworkAdapters() async {
    try {
      final adapters = await _networkMonitorService.getNetworkAdapters();
      _networkAdapters = adapters;
      notifyListeners();
    } catch (e) {
      print('加载网络适配器数据失败: $e');
    }
  }

  /// 加载端口占用数据
  Future<void> loadPortOccupancies() async {
    try {
      final occupancies = await _portMonitorService.getPortOccupancies();
      _portOccupancies = occupancies;
      notifyListeners();
    } catch (e) {
      print('加载端口占用数据失败: $e');
    }
  }

  /// 加载端口转发规则数据
  Future<void> loadPortForwardingRules() async {
    try {
      final rules = await _portMonitorService.getPortForwardingRules();
      _portForwardingRules = rules;
      notifyListeners();
    } catch (e) {
      print('加载端口转发规则数据失败: $e');
    }
  }

  /// 生成诊断报告
  Future<void> generateDiagnosticReport() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final report = await _networkDiagnosticService.generateDiagnosticReport();
      _diagnosticReport = report;
    } catch (e) {
      print('生成诊断报告失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 关闭网络连接
  Future<void> closeConnection(NetworkConnection connection) async {
    try {
      await _networkMonitorService.closeConnection(connection);
      await loadNetworkConnections();
    } catch (e) {
      print('关闭网络连接失败: $e');
    }
  }

  /// 设置网络适配器启用状态
  Future<void> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      await _networkMonitorService.setAdapterEnabled(adapterId, enabled);
      await loadNetworkAdapters();
    } catch (e) {
      print('设置网络适配器状态失败: $e');
    }
  }

  /// 设置端口转发规则启用状态
  Future<void> setPortForwardingRuleEnabled(String ruleId, bool enabled) async {
    try {
      await _portMonitorService.setPortForwardingRuleEnabled(ruleId, enabled);
      await loadPortForwardingRules();
    } catch (e) {
      print('设置端口转发规则状态失败: $e');
    }
  }

  /// 扫描端口
  Future<List<PortInfo>> scanPorts(String ipAddress, PortRange range, ScanType type) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final results = await _portMonitorService.scanPorts(ipAddress, range, type);
      return results;
    } catch (e) {
      print('端口扫描失败: $e');
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    stopSpeedMonitoring();
    super.dispose();
  }
}
