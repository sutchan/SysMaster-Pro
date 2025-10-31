import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'system_maintenance_scheduler.dart';
import '../config/app_config.dart';

/// 系统维护状态管理类 - 使用Provider模式
class SystemMaintenanceProvider extends ChangeNotifier {
  final SystemMaintenanceScheduler _scheduler = SystemMaintenanceScheduler();
  final AppConfig _appConfig;
  
  // 状态变量
  bool _isMaintenanceRunning = false;
  MaintenanceResult? _lastResult;
  MaintenanceProgress? _currentProgress;
  List<MaintenanceProgress> _progressHistory = [];
  List<MaintenanceResult> _resultHistory = [];
  
  SystemMaintenanceProvider(this._appConfig) {
    // 初始化调度器
    _scheduler.initialize(_appConfig);
    
    // 监听进度更新
    _scheduler.progressStream.listen((progress) {
      _currentProgress = progress;
      _progressHistory.add(progress);
      // 限制历史记录大小
      if (_progressHistory.length > 100) {
        _progressHistory.removeAt(0);
      }
      notifyListeners();
    });
    
    // 监听结果更新
    _scheduler.resultStream.listen((result) {
      _lastResult = result;
      _resultHistory.add(result);
      // 限制历史记录大小
      if (_resultHistory.length > 50) {
        _resultHistory.removeAt(0);
      }
      _isMaintenanceRunning = false;
      notifyListeners();
    });
  }
  
  /// 执行系统维护任务
  Future<void> performMaintenance(List<MaintenanceTaskType> taskTypes) async {
    if (!_isMaintenanceRunning) {
      _isMaintenanceRunning = true;
      notifyListeners();
      await _scheduler.performMaintenance(taskTypes);
      // 不需要在这里设置_isMaintenanceRunning = false，因为会在结果流回调中处理
    }
  }
  
  /// 暂停维护任务
  void pauseMaintenance() {
    _scheduler.pauseMaintenance();
    _isMaintenanceRunning = false;
    notifyListeners();
  }
  
  /// 恢复维护任务
  Future<void> resumeMaintenance() async {
    if (!_isMaintenanceRunning) {
      _isMaintenanceRunning = true;
      notifyListeners();
      await _scheduler.resumeMaintenance();
    }
  }
  
  /// 停止维护任务
  void stopMaintenance() {
    _scheduler.stopMaintenance();
    _isMaintenanceRunning = false;
    notifyListeners();
  }
  
  /// 更新配置
  void updateConfig(AppConfig newConfig) {
    _appConfig.updateFrom(newConfig);
    _scheduler.initialize(newConfig);
    notifyListeners();
  }
  
  /// 启用或禁用自动维护
  void setAutoMaintenanceEnabled(bool enabled) {
    _appConfig.autoMaintenanceEnabled = enabled;
    _scheduler.setAutoMaintenanceEnabled(enabled);
    notifyListeners();
  }
  
  /// 设置自动维护间隔（小时）
  void setAutoMaintenanceInterval(int hours) {
    _appConfig.autoMaintenanceIntervalHours = hours;
    _scheduler.setAutoMaintenanceInterval(Duration(hours: hours));
    notifyListeners();
  }
  
  /// 设置调度任务
  void setScheduledTasks(List<MaintenanceTaskType> tasks) {
    _scheduler.setScheduledTasks(tasks);
    notifyListeners();
  }
  
  /// 获取当前性能数据
  Future<SystemPerformanceData> getCurrentPerformanceData() {
    return _scheduler.getCurrentPerformanceData();
  }
  
  /// 获取性能历史数据
  Future<List<SystemPerformanceData>> getPerformanceHistory() {
    return _scheduler.getPerformanceHistory();
  }
  
  /// 获取内存清理统计信息
  Future<Map<String, dynamic>> getCleanupStatistics() {
    return _scheduler.getCleanupStatistics();
  }
  
  /// 状态getter
  bool get isMaintenanceRunning => _isMaintenanceRunning;
  MaintenanceResult? get lastResult => _lastResult;
  MaintenanceProgress? get currentProgress => _currentProgress;
  List<MaintenanceProgress> get progressHistory => _progressHistory;
  List<MaintenanceResult> get resultHistory => _resultHistory;
  MaintenanceSchedulerState get schedulerState => _scheduler.state;
  bool get isAutoMaintenanceEnabled => _scheduler.isAutoMaintenanceEnabled;
  Duration get autoMaintenanceInterval => _scheduler.autoMaintenanceInterval;
  List<MaintenanceTaskType> get scheduledTasks => _scheduler.scheduledTasks;
  List<String> get activeTasks => _scheduler.activeTasks;
  
  @override
  void dispose() {
    _scheduler.dispose();
    super.dispose();
  }
}
