/// 文件名: performance_monitor_provider.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 性能监控状态管理，使用Provider管理性能数据
/// 作者: Sut

import 'package:flutter/material.dart';
import '../models/performance_data.dart';
import '../services/performance_monitor_service.dart';

/// 性能监控状态管理
class PerformanceMonitorProvider extends ChangeNotifier {
  /// 性能监控服务
  final PerformanceMonitorService _service = PerformanceMonitorService();
  
  /// 当前性能数据
  PerformanceData? _currentPerformanceData;
  
  /// 历史性能数据列表
  final List<PerformanceData> _historyData = [];
  
  /// 最大历史数据条数
  static const int _maxHistoryData = 60;
  
  /// 是否正在监控
  bool _isMonitoring = false;
  
  /// 获取当前性能数据
  PerformanceData? get currentPerformanceData => _currentPerformanceData;
  
  /// 获取历史性能数据
  List<PerformanceData> get historyData => _historyData;
  
  /// 获取监控状态
  bool get isMonitoring => _isMonitoring;
  
  /// 开始监控
  void startMonitoring({int interval = 1000}) {
    if (_isMonitoring) return;
    
    _service.startMonitoring(
      interval: interval,
      onPerformanceData: (data) {
        _updatePerformanceData(data);
      },
    );
    
    _isMonitoring = true;
    notifyListeners();
  }
  
  /// 停止监控
  void stopMonitoring() {
    if (!_isMonitoring) return;
    
    _service.stopMonitoring();
    _isMonitoring = false;
    notifyListeners();
  }
  
  /// 更新性能数据
  void _updatePerformanceData(PerformanceData data) {
    _currentPerformanceData = data;
    
    // 添加到历史数据
    _historyData.add(data);
    
    // 限制历史数据条数
    if (_historyData.length > _maxHistoryData) {
      _historyData.removeAt(0);
    }
    
    notifyListeners();
  }
  
  /// 清空历史数据
  void clearHistoryData() {
    _historyData.clear();
    notifyListeners();
  }
  
  /// 生成性能报告
  Future<String> generateReport(DateTime start, DateTime end, String format) {
    return _service.generateReport(start, end, format);
  }
  
  /// 释放资源
  @override
  void dispose() {
    stopMonitoring();
    super.dispose();
  }
}