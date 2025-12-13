// 文件名: performance_monitor_provider.dart
// 版本: 1.0.8
// 更新日期: 2025-12-10
// 作者: Sut
// 描述: 性能监控提供者，用于管理性能监控数据的状态
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../modules/log_manager.dart';
import '../services/performance_monitor_service.dart';
// 性能监控提供者
class PerformanceMonitorProvider extends ChangeNotifier {
  // 性能监控服务
  final PerformanceMonitorService _performanceService =
      PerformanceMonitorService();
  // 当前性能数据
  Map<String, dynamic> _performanceData = {
    'cpuUsage': 0.0,
    'memoryUsage': 0.0,
    'diskUsage': 0.0,
    'uploadSpeed': 0.0,
    'downloadSpeed': 0.0,
  };
  // 是否正在监控
  bool _isMonitoring = false;
  // 是否正在加载
  bool _isLoading = false;
  // 获取当前性能数据
  Map<String, dynamic> get performanceData => _performanceData;
  // 是否正在监控
  bool get isMonitoring => _isMonitoring;
  // 是否正在加载
  bool get isLoading => _isLoading;
  // 性能数据流订阅
  StreamSubscription<Map<String, dynamic>>? _performanceStreamSubscription;
  // 开始监控
  void startMonitoring() {
    if (_isMonitoring) return;
    _isMonitoring = true;
    _performanceService.startMonitoring();
    // 订阅性能数据流
    _performanceStreamSubscription =
        _performanceService.performanceStream.listen((data) {
      _performanceData = data;
      notifyListeners();
    });
    notifyListeners();
  }
  // 停止监控
  void stopMonitoring() {
    if (!_isMonitoring) return;
    _isMonitoring = false;
    _performanceService.stopMonitoring();
    // 取消订阅
    _performanceStreamSubscription?.cancel();
    _performanceStreamSubscription = null;
    notifyListeners();
  }
  // 切换监控状态
  void toggleMonitoring() {
    if (_isMonitoring) {
      stopMonitoring();
    } else {
      startMonitoring();
    }
  }
  // 初始化监控
  Future<void> initializeMonitoring() async {
    _isLoading = true;
    notifyListeners();
    try {
      // 开始监控
      startMonitoring();
    } catch (e) {
      // 处理初始化错误
      LogManager().logError('初始化性能监控失败: $e', 'PerformanceMonitorProvider');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  // 释放资源
  @override
  void dispose() {
    stopMonitoring();
    super.dispose();
  }
}
