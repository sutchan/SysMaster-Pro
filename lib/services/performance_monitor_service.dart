/// 文件名称: performance_monitor_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 性能监控服务类，用于实时监控系统性能
/// 作者: Sut

import 'dart:async';

/// 性能监控服务类
class PerformanceMonitorService {
  /// 性能数据流
  final StreamController<Map<String, dynamic>> _performanceController = StreamController<Map<String, dynamic>>.broadcast();
  
  /// 获取性能数据流
  Stream<Map<String, dynamic>> get performanceStream => _performanceController.stream;
  
  /// 定时器
  Timer? _monitoringTimer;
  
  /// 开始监控
  void startMonitoring() {
    _monitoringTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updatePerformanceData();
    });
  }
  
  /// 停止监控
  void stopMonitoring() {
    _monitoringTimer?.cancel();
  }
  
  /// 更新性能数据
  void _updatePerformanceData() {
    // 模拟性能数据
    final performanceData = {
      'cpuUsage': _generateRandomValue(0, 100),
      'memoryUsage': _generateRandomValue(0, 100),
      'diskUsage': _generateRandomValue(0, 100),
      'uploadSpeed': _generateRandomValue(0, 10000),
      'downloadSpeed': _generateRandomValue(0, 50000),
    };
    
    _performanceController.add(performanceData);
  }
  
  /// 生成随机值
  double _generateRandomValue(double min, double max) {
    return min + (max - min) * (DateTime.now().millisecond / 1000);
  }
  
  /// 关闭资源
  void dispose() {
    _monitoringTimer?.cancel();
    _performanceController.close();
  }
}