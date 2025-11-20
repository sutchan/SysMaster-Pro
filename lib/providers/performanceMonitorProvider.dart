import 'dart:async';
import 'package:flutter/foundation.dart';
import '../modules/log_manager.dart';

/// 性能监控Provider类，用于管理系统性能监控状态
class PerformanceMonitorProvider extends ChangeNotifier {
  // 性能状态 - 使用基本数据类型
  Map<String, dynamic>? _currentPerformanceData;
  
  // 性能历史数据
  List<Map<String, dynamic>> _performanceHistory = [];
  
  // 监控状态
  bool _isMonitoring = false;
  
  // 定时器
  Timer? _performanceUpdateTimer;
  
  // Getters
  Map<String, dynamic>? get currentPerformanceData => _currentPerformanceData;
  List<Map<String, dynamic>> get performanceHistory => _performanceHistory;
  bool get isMonitoring => _isMonitoring;
  
  /// 初始化性能监控Provider
  Future<void> initialize() async {
    try {
      LogManager.logInfo('初始化性能监控Provider', 'PerformanceMonitorProvider');
      
      // 加载初始性能数据
      await _loadInitialPerformanceData();
      
      notifyListeners();
    } catch (e) {
      LogManager.logError('初始化性能监控Provider失败: $e', 'PerformanceMonitorProvider');
    }
  }
  
  /// 加载初始性能数据
  Future<void> _loadInitialPerformanceData() async {
    try {
      final performanceData = await _collectPerformanceData();
      if (performanceData != null) {
        _currentPerformanceData = performanceData;
        _performanceHistory.add(performanceData);
      }
    } catch (e) {
      LogManager.logError('加载初始性能数据失败: $e', 'PerformanceMonitorProvider');
    }
  }
  
  /// 开始性能监控
  void startMonitoring() {
    try {
      if (_isMonitoring) return;
      
      _isMonitoring = true;
      
      // 优化：每2000毫秒更新一次性能数据，平衡实时性和资源消耗
      _performanceUpdateTimer = Timer.periodic(const Duration(milliseconds: 2000), (_) async {
        try {
          await _updatePerformanceData();
        } catch (e) {
          LogManager.logError('更新性能数据失败: $e', 'PerformanceMonitorProvider');
        }
      });
      
      LogManager.logInfo('性能监控已启动', 'PerformanceMonitorProvider');
      notifyListeners();
    } catch (e) {
      _isMonitoring = false;
      LogManager.logError('启动性能监控错误: $e', 'PerformanceMonitorProvider');
    }
  }
  
  /// 停止性能监控
  void stopMonitoring() {
    try {
      if (!_isMonitoring) return;
      
      _performanceUpdateTimer?.cancel();
      _performanceUpdateTimer = null;
      _isMonitoring = false;
      
      LogManager.logInfo('性能监控已停止', 'PerformanceMonitorProvider');
      notifyListeners();
    } catch (e) {
      LogManager.logError('停止性能监控错误: $e', 'PerformanceMonitorProvider');
    }
  }
  
  /// 更新性能数据
  Future<void> _updatePerformanceData() async {
    try {
      final performanceData = await _collectPerformanceData();
      if (performanceData != null) {
        _currentPerformanceData = performanceData;
        _performanceHistory.add(performanceData);
        
        // 限制历史数据大小，保持合理的内存占用
        if (_performanceHistory.length > 100) {
          _performanceHistory = _performanceHistory.sublist(_performanceHistory.length - 100);
        }
        
        notifyListeners();
      }
    } catch (e) {
      LogManager.logError('更新性能数据错误: $e', 'PerformanceMonitorProvider');
    }
  }
  
  /// 收集性能数据
  Future<Map<String, dynamic>?> _collectPerformanceData() async {
    try {
      // 创建模拟性能数据 - 实际项目中应替换为系统API调用
      // 添加异常处理确保即使部分数据获取失败也能返回可用结果
      final timestamp = DateTime.now();
      
      // 模拟不同负载下的性能数据
      final cpuUsage = 30.0 + (DateTime.now().millisecond % 70);
      final memoryUsagePercent = 40.0 + (DateTime.now().millisecond % 40);
      final diskUsagePercent = 50.0 + (DateTime.now().millisecond % 30);
      
      return {
        'cpuUsage': cpuUsage,
        'totalMemory': 8192,
        'usedMemory': (8192 * memoryUsagePercent / 100).round(),
        'freeMemory': (8192 * (100 - memoryUsagePercent) / 100).round(),
        'diskUsage': diskUsagePercent,
        'diskTotal': 100000,
        'diskUsed': (100000 * diskUsagePercent / 100).round(),
        'diskFree': (100000 * (100 - diskUsagePercent) / 100).round(),
        'networkSent': 1024 + (DateTime.now().millisecond % 2048),
        'networkReceived': 2048 + (DateTime.now().millisecond % 4096),
        'gpuUsage': 20.0 + (DateTime.now().millisecond % 60),
        'diskReadSpeed': 800.0 + (DateTime.now().millisecond % 1200),
        'diskWriteSpeed': 400.0 + (DateTime.now().millisecond % 800),
        'timestamp': timestamp,
      };
    } catch (e, stackTrace) {
      LogManager.logError('收集性能数据错误: $e', 'PerformanceMonitorProvider');
      LogManager.logDebug('错误堆栈: $stackTrace', 'PerformanceMonitorProvider');
      return null;
    }
  }
  
  /// 获取性能摘要数据
  Map<String, dynamic> getPerformanceSummary() {
    return {
      'timestamp': DateTime.now(),
      'cpuUsage': _currentPerformanceData?['cpuUsage'] ?? 0.0,
      'diskUsage': _currentPerformanceData?['diskUsage'] ?? 0.0,
      'gpuUsage': _currentPerformanceData?['gpuUsage'] ?? 0.0,
    };
  }
  
  /// 重置性能数据
  void resetPerformanceData() {
    _currentPerformanceData = null;
    _performanceHistory.clear();
    LogManager.logInfo('重置性能数据', 'PerformanceMonitorProvider');
    notifyListeners();
  }
  
  /// 释放资源
  @override
  void dispose() {
    stopMonitoring();
    super.dispose();
  }
}