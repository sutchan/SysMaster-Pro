/// : performance_monitor_service.dart
/// : 1.0.8
/// : 2025-12-01
/// : 
/// : Sut

import 'dart:async';

/// 
class PerformanceMonitorService {
  /// 
  final StreamController<Map<String, dynamic>> _performanceController = StreamController<Map<String, dynamic>>.broadcast();
  
  /// 
  Stream<Map<String, dynamic>> get performanceStream => _performanceController.stream;
  
  /// 
  Timer? _monitoringTimer;
  
  /// 
  void startMonitoring() {
    _monitoringTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updatePerformanceData();
    });
  }
  
  /// 
  void stopMonitoring() {
    _monitoringTimer?.cancel();
  }
  
  /// 
  void _updatePerformanceData() {
    // 
    final performanceData = {
      'cpuUsage': _generateRandomValue(0, 100),
      'memoryUsage': _generateRandomValue(0, 100),
      'diskUsage': _generateRandomValue(0, 100),
      'uploadSpeed': _generateRandomValue(0, 10000),
      'downloadSpeed': _generateRandomValue(0, 50000),
    };
    
    _performanceController.add(performanceData);
  }
  
  /// 
  double _generateRandomValue(double min, double max) {
    return min + (max - min) * (DateTime.now().millisecond / 1000);
  }
  
  /// 
  void dispose() {
    _monitoringTimer?.cancel();
    _performanceController.close();
  }
}