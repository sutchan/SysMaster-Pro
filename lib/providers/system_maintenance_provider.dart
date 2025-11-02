import 'dart:async';
import 'package:flutter/foundation.dart'; // 导入ChangeNotifier
import '../utils/custom_provider.dart'; // 使用自定义的ChangeNotifier
import '../modules/maintenance_task.dart' as mt; // 使用前缀避免命名冲突
import '../modules/maintenance_result.dart' as mr;
import '../models/maintenance_progress.dart' as mp;
import '../models/app_config.dart';
import '../modules/system_maintenance_scheduler.dart' as sms;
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
  /// 配置对象
  final AppConfig config;
  
  /// 构造函数
  SystemMaintenanceProvider(this.config) {
    _initialize();
  }
  
  // 内部状态变量
  sms.SystemMaintenanceScheduler? _scheduler;
  final List<mt.MaintenanceTask> _taskHistory = [];
  bool _isMaintenanceRunning = false;
  bool _isAutoMaintenanceEnabled = false;
  Duration _autoMaintenanceInterval = const Duration(days: 7);
  List<mt.MaintenanceTaskType> _scheduledTasks = [mt.MaintenanceTaskType.memoryCleanup];
  
  // 控制器
  final StreamController<mp.MaintenanceProgress> _progressController = 
      StreamController<mp.MaintenanceProgress>.broadcast();
  
  final StreamController<mr.MaintenanceResult> _resultController = 
      StreamController<mr.MaintenanceResult>.broadcast();
  
  // 监听定时器
  Timer? _maintenanceTimer;
  
  void _initialize() {
    // 初始化调度器和其他依赖项
    _scheduler = sms.SystemMaintenanceScheduler();
    _setupListeners();
    _loadTaskHistory();
    // 启动自动维护已在setAutoMaintenanceEnabled中处理
  }
  
  void _setupListeners() {
    if (_scheduler != null) {
      // 监听进度更新
      _scheduler!.progressStream.listen((progress) {
        // 转换为models中的MaintenanceProgress类型
        final modelProgress = mp.MaintenanceProgress(
          taskId: 'current_task', // 提供必要的taskId
          taskName: progress.currentTask?.name ?? 'Unknown Task', // 使用调度器中的任务信息
          taskType: mt.MaintenanceTaskType.memoryCleanup, // 使用默认类型
          progress: progress.progress ?? 0.0,
          statusMessage: 'Processing...',
          totalItems: progress.totalTasks ?? 0,
          processedItems: progress.currentTask?.taskId ?? 0
        );
        _progressController.add(modelProgress);
        notifyListeners();
      });
      
      // 监听结果更新
      _scheduler!.resultStream.listen((result) {
        // 转换为models中的MaintenanceResult类型
        final modelResult = mr.MaintenanceResult(
          id: 'result_${DateTime.now().millisecondsSinceEpoch}',
          timestamp: DateTime.now(),
          tasks: [], // 空任务列表
          status: mr.MaintenanceStatus.success
        );
        _resultController.add(modelResult);
        _isMaintenanceRunning = false;
        notifyListeners();
      });
    }
  }
  
  void _loadTaskHistory() {
    // 加载历史任务 - 实际实现可能从持久化存储加载
    _taskHistory.addAll([
      mt.MaintenanceTask(
        id: '1',
        name: '内存清理',
        type: mt.MaintenanceTaskType.memoryCleanup,
        parameters: {
          'status': 'completed',
          'startTime': DateTime.now().subtract(const Duration(days: 2)).millisecondsSinceEpoch,
          'endTime': DateTime.now().subtract(const Duration(days: 2, minutes: 5)).millisecondsSinceEpoch,
        }
      ),
      mt.MaintenanceTask(
        id: '2',
        name: '系统优化',
        type: mt.MaintenanceTaskType.systemOptimization,
        parameters: {
          'status': 'completed',
          'startTime': DateTime.now().subtract(const Duration(days: 5)).millisecondsSinceEpoch,
          'endTime': DateTime.now().subtract(const Duration(days: 5, minutes: 10)).millisecondsSinceEpoch,
        }
      ),
    ]);
  }
  
  /// 执行维护任务
  Future<void> performMaintenance(List<mt.MaintenanceTaskType> taskTypes) async {
    if (_isMaintenanceRunning) return;
    
    _isMaintenanceRunning = true;
    notifyListeners();
    
    try {
      if (_scheduler != null) {
        // 转换为调度器所需的类型
        final smsTaskTypes = taskTypes.map((type) {
          // 由于枚举类型不匹配，这里简化为只支持基本类型
          switch(type) {
            case mt.MaintenanceTaskType.memoryCleanup:
              return sms.MaintenanceTaskType.memoryCleanup;
            case mt.MaintenanceTaskType.systemOptimization:
              return sms.MaintenanceTaskType.systemOptimization;
            // 其他类型暂时映射到现有类型
            default:
              return sms.MaintenanceTaskType.memoryCleanup;
          }
        }).toList();
        await _scheduler!.performMaintenance(smsTaskTypes);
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
      // 确保使用正确类型的列表
      await performMaintenance(List<mt.MaintenanceTaskType>.from(_scheduledTasks));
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
  List<mt.MaintenanceTask> get taskHistory => _taskHistory;
  Stream<mp.MaintenanceProgress> get progressStream => _progressController.stream;
  Stream<mr.MaintenanceResult> get resultStream => _resultController.stream;
  
  // 兼容方法 - 用于保持与现有代码的兼容性
  sms.SystemMaintenanceScheduler get scheduler => _scheduler!;
  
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