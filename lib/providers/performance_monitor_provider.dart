/ 文件鍚? performance_monitor_provider.dart
// 版本: 1.0.8
// 更新日期: 2025-12-10
// 作者? Sut
// 描述: 性能监控鎻愪緵鑰咃紝鐢ㄤ簬绠＄悊性能监控数据鐨勭姸鎬?
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../modules/log_manager.dart';
import '../services/performance_monitor_service.dart';
// 性能监控鎻愪緵鑰?
class PerformanceMonitorProvider extends ChangeNotifier {
  // 性能监控服务
  final PerformanceMonitorService _performanceService =
      PerformanceMonitorService();
  // 褰撳墠性能数据
  Map<String, dynamic> _performanceData = {
    'cpuUsage': 0.0,
    'memoryUsage': 0.0,
    'diskUsage': 0.0,
    'uploadSpeed': 0.0,
    'downloadSpeed': 0.0,
  };
  // 鏄惁姝ｅ湪监控
  bool _isMonitoring = false;
  // 鏄惁姝ｅ湪加载
  bool _isLoading = false;
  // 鑾峰彇褰撳墠性能数据
  Map<String, dynamic> get performanceData => _performanceData;
  // 鏄惁姝ｅ湪监控
  bool get isMonitoring => _isMonitoring;
  // 鏄惁姝ｅ湪加载
  bool get isLoading => _isLoading;
  // 性能数据娴佽闃?
  StreamSubscription<Map<String, dynamic>>? _performanceStreamSubscription;
  // 寮€濮嬬洃鎺?
  void startMonitoring() {
    if (_isMonitoring) return;
    _isMonitoring = true;
    _performanceService.startMonitoring();
    // 璁㈤槄性能数据娴?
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
    // 取消璁㈤槄
    _performanceStreamSubscription?.cancel();
    _performanceStreamSubscription = null;
    notifyListeners();
  }
  // 鍒囨崲监控状态
  void toggleMonitoring() {
    if (_isMonitoring) {
      stopMonitoring();
    } else {
      startMonitoring();
    }
  }
  // 鍒濆鍖栫洃鎺?
  Future<void> initializeMonitoring() async {
    _isLoading = true;
    notifyListeners();
    try {
      // 寮€濮嬬洃鎺?
      startMonitoring();
    } catch (e) {
      // 处理鍒濆鍖栭敊璇?
      LogManager().logError('鍒濆鍖栨€ц兘监控错误: $e', 'PerformanceMonitorProvider');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  // 释放璧勬簮
  @override
  void dispose() {
    stopMonitoring();
    super.dispose();
  }
}
