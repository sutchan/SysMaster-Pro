import '../utils/custom_provider.dart'; // 使用自定义的ChangeNotifier
import 'system_maintenance_scheduler.dart';
import 'performance_monitor.dart';
import '../models/app_config.dart';

/// 系统维护状态管理类 - 使用Provider模式
class SystemMaintenanceProvider extends ChangeNotifier {
  late final SystemMaintenanceScheduler _scheduler;
  final AppConfig _appConfig;
    
  // 状态变量
  bool _isMaintenanceRunning = false;
  MaintenanceResult? _lastResult;
  MaintenanceProgress? _currentProgress;
  final List<MaintenanceProgress> _progressHistory = [];
  final List<MaintenanceResult> _resultHistory = [];
  late SystemMaintenanceScheduler scheduler; // 公开的调度器实例
  
  SystemMaintenanceProvider(this._appConfig) {
    _scheduler = SystemMaintenanceScheduler();
    // 初始化调度器
    _scheduler.initialize(_appConfig);
    scheduler = _scheduler; // 初始化公开的调度器实例
    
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
    // 由于 AppConfig 没有 updateFrom 方法，我们直接初始化新的调度器
    _scheduler.initialize(newConfig);
    notifyListeners();
  }
  
  /// 启用或禁用自动维护
  void setAutoMaintenanceEnabled(bool enabled) {
    _appConfig.autoCleanupEnabled = enabled;
    _scheduler.setAutoMaintenanceEnabled(enabled);
    notifyListeners();
  }
  
  /// 设置自动维护间隔（小时）
  void setAutoMaintenanceInterval(int hours) {
    // 由于 AppConfig 没有 autoMaintenanceIntervalHours 属性，我们直接设置调度器
    _scheduler.setAutoMaintenanceInterval(Duration(hours: hours));
    notifyListeners();
  }
  
  /// 设置调度任务
  void setScheduledTasks(List<MaintenanceTaskType> tasks) {
    _scheduler.setScheduledTasks(tasks);
    notifyListeners();
  }
  
  /// 获取当前性能数据
  Future<SystemPerformanceData> getCurrentPerformanceData() async {
    return _scheduler.getCurrentPerformanceData();
  }
  
  /// 获取性能历史数据
  Future<List<SystemPerformanceData>> getPerformanceHistory() async {
    return _scheduler.getPerformanceHistory();
  }
  
  /// 获取内存清理统计信息
  Future<Map<String, dynamic>> getCleanupStatistics() async {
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
    try {
      super.dispose();
    } catch (e) {
      // 如果父类没有dispose方法，忽略异常
    }
  }
}
