import 'dart:async';
import '../utils/custom_provider.dart'; // 使用自定义的ChangeNotifier
import '../modules/maintenance_task.dart'; // 注意这里是modules而不是models
import '../modules/maintenance_result.dart';
import '../models/maintenance_progress.dart';
import '../models/app_config.dart';
import '../modules/system_maintenance_scheduler.dart'; // 导入MaintenanceTaskType
import '../modules/performance_monitor.dart'; // 导入SystemPerformanceData

// TaskStatus枚举定义可能在其他文件中，暂时添加一个简单的枚举实现
enum TaskStatus {
  pending,
  inProgress,
  completed,
  failed,
  cancelled
}

/// 系统维护提供者类 - 继承ChangeNotifier以支持Provider模式
class SystemMaintenanceProvider extends ChangeNotifier {
  /// 单例实例
  static final SystemMaintenanceProvider _instance = SystemMaintenanceProvider._internal();
  
  /// 获取单例实例
  factory SystemMaintenanceProvider() => _instance;
  
  /// 私有构造函数
  SystemMaintenanceProvider._internal() {
    _initialize();
  }
  
  // 内部状态变量
  SystemMaintenanceScheduler? _scheduler;
  final List<MaintenanceTask> _taskHistory = [];
  bool _isMaintenanceRunning = false;
  bool _isAutoMaintenanceEnabled = false;
  Duration _autoMaintenanceInterval = const Duration(days: 7);
  List<MaintenanceTaskType> _scheduledTasks = [MaintenanceTaskType.memoryCleanup];
  
  // 控制器
  final StreamController<MaintenanceProgress> _progressController = 
      StreamController<MaintenanceProgress>.broadcast();
  
  final StreamController<MaintenanceResult> _resultController = 
      StreamController<MaintenanceResult>.broadcast();
  
  // 监听定时器
  Timer? _maintenanceTimer;
  
  void _initialize() {
    // 初始化调度器和其他依赖项
    _scheduler = SystemMaintenanceScheduler();
    _setupListeners();
    _loadTaskHistory();
    // 启动自动维护已在setAutoMaintenanceEnabled中处理
  }
  
  void _setupListeners() {
    if (_scheduler != null) {
      // 监听进度更新
      _scheduler!.progressStream.listen((progress) {
        _progressController.add(progress);
        notifyListeners();
      });
      
      // 监听结果更新
      _scheduler!.resultStream.listen((result) {
        _resultController.add(result);
        _isMaintenanceRunning = false;
        notifyListeners();
      });
    }
  }
  
  void _loadTaskHistory() {
    // 加载历史任务 - 实际实现可能从持久化存储加载
    _taskHistory.addAll([
      MaintenanceTask(
        id: '1',
        name: '内存清理',
        type: MaintenanceTaskType.memoryCleanup,
        status: TaskStatus.completed,
        startTime: DateTime.now().subtract(const Duration(days: 2)),
        endTime: DateTime.now().subtract(const Duration(days: 2, minutes: 5)),
        result: MaintenanceResult(success: true, results: {}),
      ),
      MaintenanceTask(
        id: '2',
        name: '系统优化',
        type: MaintenanceTaskType.systemOptimization,
        status: TaskStatus.completed,
        startTime: DateTime.now().subtract(const Duration(days: 5)),
        endTime: DateTime.now().subtract(const Duration(days: 5, minutes: 10)),
        result: MaintenanceResult(success: true, results: {}),
      ),
    ]);
  }
  
  /// 执行维护任务
  Future<void> performMaintenance(List<MaintenanceTaskType> taskTypes) async {
    if (_isMaintenanceRunning) return;
    
    _isMaintenanceRunning = true;
    notifyListeners();
    
    try {
      if (_scheduler != null) {
        await _scheduler!.performMaintenance(taskTypes);
      }
    } catch (e) {
      _isMaintenanceRunning = false;
      notifyListeners();
      rethrow;
    }
  }
  
  /// 暂停维护任务
  void pauseMaintenance() {
    if (_scheduler != null) {
      _scheduler!.pauseMaintenance();
      _isMaintenanceRunning = false;
      notifyListeners();
    }
  }
  
  /// 恢复维护任务
  Future<void> resumeMaintenance() async {
    if (_isMaintenanceRunning) return;
    
    _isMaintenanceRunning = true;
    notifyListeners();
    
    if (_scheduler != null) {
      await _scheduler!.resumeMaintenance();
    }
  }
  
  /// 停止维护任务
  void stopMaintenance() {
    if (_scheduler != null) {
      _scheduler!.stopMaintenance();
      _isMaintenanceRunning = false;
      notifyListeners();
    }
  }
  
  /// 更新应用配置
  void updateConfig(AppConfig config) {
    // 更新自动维护设置
    _isAutoMaintenanceEnabled = config.autoCleanupEnabled;
    
    if (_scheduler != null) {
      _scheduler!.setAutoMaintenanceEnabled(_isAutoMaintenanceEnabled);
    }
    
    notifyListeners();
  }
  
  /// 设置自动维护启用状态
  void setAutoMaintenanceEnabled(bool enabled) {
    _isAutoMaintenanceEnabled = enabled;
    
    if (_scheduler != null) {
      _scheduler!.setAutoMaintenanceEnabled(enabled);
      
      if (enabled) {
        _scheduleNextMaintenance();
        print('Auto maintenance scheduled every $_autoMaintenanceInterval days');
      } else {
        _cancelMaintenanceTimer();
        print('Auto maintenance disabled');
      }
    }
    
    notifyListeners();
  }
  
  /// 设置自动维护间隔
  void setAutoMaintenanceInterval(int days) {
    _autoMaintenanceInterval = Duration(days: days);
    
    if (_scheduler != null) {
      _scheduler!.setAutoMaintenanceInterval(_autoMaintenanceInterval);
      
      if (_isAutoMaintenanceEnabled) {
        _scheduleNextMaintenance();
      }
    }
    
    notifyListeners();
  }
  
  void _scheduleNextMaintenance() {
    _cancelMaintenanceTimer();
    
    _maintenanceTimer = Timer(_autoMaintenanceInterval, () async {
      await performMaintenance(_scheduledTasks);
      _scheduleNextMaintenance();
    });
  }
  
  void _cancelMaintenanceTimer() {
    if (_maintenanceTimer != null) {
      _maintenanceTimer!.cancel();
      _maintenanceTimer = null;
    }
  }
  
  // Getters
  bool get isMaintenanceRunning => _isMaintenanceRunning;
  bool get isAutoMaintenanceEnabled => _isAutoMaintenanceEnabled;
  Duration get autoMaintenanceInterval => _autoMaintenanceInterval;
  List<MaintenanceTask> get taskHistory => _taskHistory;
  Stream<MaintenanceProgress> get progressStream => _progressController.stream;
  Stream<MaintenanceResult> get resultStream => _resultController.stream;
  
  // 兼容方法 - 用于保持与现有代码的兼容性
  SystemMaintenanceScheduler get scheduler => _scheduler!;
  
  /// 获取当前性能数据 - 兼容原代码
  SystemPerformanceData getCurrentPerformanceData() {
    // 返回基本的性能数据，使用正确的参数名称
    return SystemPerformanceData(
      cpuUsage: 0.0,
      totalMemory: 8192,
      usedMemory: 4096,
      freeMemory: 4096,
      diskUsage: 0.0,
      diskTotal: 100000,
      diskUsed: 50000,
      diskFree: 50000,
      networkSent: 0,
      networkReceived: 0,
      timestamp: DateTime.now()
    );
  }
  
  @override
  void dispose() {
    _cleanup();
    try {
      super.dispose();
    } catch (e) {
      // 如果父类没有dispose方法，忽略异常
    }
  }
  
  void _cleanup() {
    _cancelMaintenanceTimer();
    _progressController.close();
    _resultController.close();
    if (_scheduler != null) {
      _scheduler!.dispose();
    }
  }
}