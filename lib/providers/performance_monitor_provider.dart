/// 文件名: performance_monitor_provider.dart
/// 版本: 1.0.7
/// 更新日期: 2025-11-30
/// 描述: 性能监控提供者，用于管理性能监控的状态和数据
/// 作者: Sut

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/performance_monitor_service.dart';

/// 性能监控提供者
class PerformanceMonitorProvider extends ChangeNotifier {
  /// 性能监控服务实例
  final PerformanceMonitorService _performanceService = PerformanceMonitorService();
  
  /// 性能数据
  Map<String, dynamic> _performanceData = {
    'cpuUsage': 0.0,
    'memoryUsage': 0.0,
    'diskUsage': 0.0,
    'uploadSpeed': 0.0,
    'downloadSpeed': 0.0,
  };
  
  /// 是否正在监控
  bool _isMonitoring = false;
  
  /// 是否正在加载
  bool _isLoading = false;
  
  /// 获取性能数据
  Map<String, dynamic> get performanceData => _performanceData;
  
  /// 获取监控状态
  bool get isMonitoring => _isMonitoring;
  
  /// 获取加载状态
  bool get isLoading => _isLoading;
  
  /// 流订阅
  StreamSubscription<Map<String, dynamic>>? _performanceStreamSubscription;
  
  /// 开始监控
  void startMonitoring() {
    if (_isMonitoring) return;
    
    _isMonitoring = true;
    _performanceService.startMonitoring();
    
    // 监听性能数据流
    _performanceStreamSubscription = _performanceService.performanceStream.listen((data) {
      _performanceData = data;
      notifyListeners();
    });
    
    notifyListeners();
  }
  
  /// 停止监控
  void stopMonitoring() {
    if (!_isMonitoring) return;
    
    _isMonitoring = false;
    _performanceService.stopMonitoring();
    
    // 取消流订阅
    _performanceStreamSubscription?.cancel();
    _performanceStreamSubscription = null;
    
    notifyListeners();
  }
  
  /// 切换监控状态
  void toggleMonitoring() {
    if (_isMonitoring) {
      stopMonitoring();
    } else {
      startMonitoring();
    }
  }
  
  /// 初始化监控
  void initializeMonitoring() {
    _isLoading = true;
    notifyListeners();
    
    // 延迟启动监控，避免UI卡顿
    Future.delayed(const Duration(milliseconds: 500), () {
      startMonitoring();
      _isLoading = false;
      notifyListeners();
    });
  }
}
