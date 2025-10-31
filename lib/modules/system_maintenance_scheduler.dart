import 'dart:async';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../utils/log_manager.dart';
import 'memory_cleaner.dart';
import 'performance_monitor.dart';
import 'system_optimizer.dart';

/// 系统维护调度器状态枚举
enum MaintenanceSchedulerState {
  idle,      // 空闲状态
  running,   // 正在运行
  paused,    // 已暂停
  completed, // 已完成
  error,     // 发生错误
}

/// 系统维护任务类型枚举
enum MaintenanceTaskType {
  memoryCleanup,    // 内存清理
  systemOptimization, // 系统优化
  performanceMonitor, // 性能监控
  allTasks,         // 所有任务
}

/// 系统维护结果类
class MaintenanceResult {
  final bool success;                // 是否成功
  final Map<String, dynamic> results; // 各任务结果
  final String errorMessage;         // 错误信息
  final int totalFreedSpaceMB;       // 总共释放空间(MB)
  final int totalCleanedFiles;       // 总共清理文件数

  MaintenanceResult({
    required this.success,
    this.results = const {},
    this.errorMessage = '',
    this.totalFreedSpaceMB = 0,
    this.totalCleanedFiles = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'results': results,
      'errorMessage': errorMessage,
      'totalFreedSpaceMB': totalFreedSpaceMB,
      'totalCleanedFiles': totalCleanedFiles,
    };
  }
}

/// 系统维护进度类
class MaintenanceProgress {
  final String taskName;      // 当前任务名称
  final double progress;      // 进度(0.0-1.0)
  final String statusMessage; // 状态消息
  final bool isCompleted;     // 是否完成

  MaintenanceProgress({
    required this.taskName,
    this.progress = 0.0,
    this.statusMessage = '',
    this.isCompleted = false,
  });
}

/// 系统维护调度器类 - 负责协调内存清理、性能监控和系统优化
class SystemMaintenanceScheduler {
  static final SystemMaintenanceScheduler _instance = SystemMaintenanceScheduler._internal();
  factory SystemMaintenanceScheduler() => _instance;

  // 模块实例
  late final MemoryCleaner _memoryCleaner;
  late final PerformanceMonitor _performanceMonitor;
  late final SystemOptimizer _systemOptimizer;

  // 状态控制
  MaintenanceSchedulerState _state = MaintenanceSchedulerState.idle;
  StreamController<MaintenanceProgress> _progressController = StreamController<MaintenanceProgress>.broadcast();
  StreamController<MaintenanceResult> _resultController = StreamController<MaintenanceResult>.broadcast();
  Timer? _scheduledTaskTimer;
  List<String> _activeTasks = [];
  bool _isPaused = false;

  // 配置
  bool _autoMaintenanceEnabled = false;
  Duration _autoMaintenanceInterval = const Duration(days: 1);
  List<MaintenanceTaskType> _scheduledTasks = [MaintenanceTaskType.memoryCleanup];

  SystemMaintenanceScheduler._internal() {
    _memoryCleaner = MemoryCleaner();
    _performanceMonitor = PerformanceMonitor();
    _systemOptimizer = SystemOptimizer();
    LogManager.logInfo('系统维护调度器初始化完成', 'SystemMaintenanceScheduler');
  }

  /// 初始化调度器
  void initialize(AppConfig config) {
    _autoMaintenanceEnabled = config.autoMaintenanceEnabled;
    _autoMaintenanceInterval = Duration(hours: config.autoMaintenanceIntervalHours);
    _scheduledTasks = _getScheduledTasksFromConfig(config);
    
    // 初始化性能监控
    _performanceMonitor.initialize(
      updateInterval: Duration(seconds: config.performanceMonitorIntervalSeconds),
      historySize: config.performanceHistorySize,
    );

    LogManager.logInfo('系统维护调度器配置已更新', 'SystemMaintenanceScheduler');
    LogManager.logDebug('自动维护: $_autoMaintenanceEnabled, 间隔: $_autoMaintenanceInterval, 任务: $_scheduledTasks', 'SystemMaintenanceScheduler');

    // 如果启用了自动维护，设置定期任务
    if (_autoMaintenanceEnabled) {
      _setupScheduledMaintenance();
    }
  }

  /// 从配置获取调度任务列表
  List<MaintenanceTaskType> _getScheduledTasksFromConfig(AppConfig config) {
    final tasks = <MaintenanceTaskType>[];
    
    if (config.autoMemoryCleanup) {
      tasks.add(MaintenanceTaskType.memoryCleanup);
    }
    
    if (config.autoSystemOptimization) {
      tasks.add(MaintenanceTaskType.systemOptimization);
    }
    
    // 性能监控总是运行，不需要添加到调度任务中
    return tasks;
  }

  /// 设置定期维护任务
  void _setupScheduledMaintenance() {
    // 取消现有定时器
    _cancelScheduledMaintenance();
    
    LogManager.logInfo('设置定期维护任务，间隔: $_autoMaintenanceInterval', 'SystemMaintenanceScheduler');
    
    // 设置新定时器
    _scheduledTaskTimer = Timer.periodic(_autoMaintenanceInterval, (timer) async {
      LogManager.logInfo('执行定期维护任务', 'SystemMaintenanceScheduler');
      try {
        await performMaintenance(_scheduledTasks);
      } catch (e) {
        LogManager.logError('定期维护任务执行失败: $e', 'SystemMaintenanceScheduler');
      }
    });
  }

  /// 取消定期维护任务
  void _cancelScheduledMaintenance() {
    if (_scheduledTaskTimer != null) {
      _scheduledTaskTimer?.cancel();
      _scheduledTaskTimer = null;
      LogManager.logInfo('定期维护任务已取消', 'SystemMaintenanceScheduler');
    }
  }

  /// 执行系统维护任务
  Future<MaintenanceResult> performMaintenance(List<MaintenanceTaskType> taskTypes) async {
    if (_state == MaintenanceSchedulerState.running) {
      LogManager.logWarning('维护任务已经在运行中', 'SystemMaintenanceScheduler');
      return MaintenanceResult(
        success: false,
        errorMessage: '维护任务已经在运行中',
      );
    }

    _state = MaintenanceSchedulerState.running;
    _activeTasks = taskTypes.map((e) => e.toString()).toList();
    final results = <String, dynamic>{};
    int totalFreedSpaceMB = 0;
    int totalCleanedFiles = 0;

    try {
      LogManager.logInfo('开始执行维护任务: ${taskTypes.join(', ')}', 'SystemMaintenanceScheduler');
      
      // 重置暂停状态
      _isPaused = false;
      
      // 遍历执行每个任务
      for (int i = 0; i < taskTypes.length && !_isPaused; i++) {
        final taskType = taskTypes[i];
        final taskProgress = (i + 1) / taskTypes.length;
        
        switch (taskType) {
          case MaintenanceTaskType.memoryCleanup:
            await _executeMemoryCleanup(results, totalFreedSpaceMB, totalCleanedFiles, taskProgress);
            break;
          case MaintenanceTaskType.systemOptimization:
            await _executeSystemOptimization(results, totalFreedSpaceMB, totalCleanedFiles, taskProgress);
            break;
          case MaintenanceTaskType.performanceMonitor:
            await _executePerformanceMonitor(results, taskProgress);
            break;
          case MaintenanceTaskType.allTasks:
            await _executeAllTasks(results, totalFreedSpaceMB, totalCleanedFiles, taskProgress);
            i = taskTypes.length; // 跳过其他任务，因为已经执行了所有任务
            break;
        }
      }
      
      // 检查是否被暂停
      if (_isPaused) {
        _state = MaintenanceSchedulerState.paused;
        LogManager.logInfo('维护任务已暂停', 'SystemMaintenanceScheduler');
        return MaintenanceResult(
          success: false,
          errorMessage: '维护任务已暂停',
          results: results,
          totalFreedSpaceMB: totalFreedSpaceMB,
          totalCleanedFiles: totalCleanedFiles,
        );
      }
      
      _state = MaintenanceSchedulerState.completed;
      LogManager.logInfo('所有维护任务执行完成', 'SystemMaintenanceScheduler');
      
      final finalResult = MaintenanceResult(
        success: true,
        results: results,
        totalFreedSpaceMB: totalFreedSpaceMB,
        totalCleanedFiles: totalCleanedFiles,
      );
      
      _resultController.add(finalResult);
      return finalResult;
      
    } catch (e, stackTrace) {
      _state = MaintenanceSchedulerState.error;
      LogManager.logError('维护任务执行失败: $e\n$stackTrace', 'SystemMaintenanceScheduler');
      
      final errorResult = MaintenanceResult(
        success: false,
        errorMessage: e.toString(),
        results: results,
        totalFreedSpaceMB: totalFreedSpaceMB,
        totalCleanedFiles: totalCleanedFiles,
      );
      
      _resultController.add(errorResult);
      return errorResult;
    } finally {
      _activeTasks.clear();
      // 发送完成进度
      _progressController.add(
        MaintenanceProgress(
          taskName: '系统维护',
          progress: 1.0,
          statusMessage: _state == MaintenanceSchedulerState.completed ? '维护完成' : 
                        _state == MaintenanceSchedulerState.paused ? '维护已暂停' : '维护失败',
          isCompleted: _state == MaintenanceSchedulerState.completed,
        ),
      );
    }
  }

  /// 执行内存清理任务
  Future<void> _executeMemoryCleanup(
      Map<String, dynamic> results,
      int totalFreedSpaceMB,
      int totalCleanedFiles,
      double taskProgress) async {
    LogManager.logInfo('开始执行内存清理任务', 'SystemMaintenanceScheduler');
    _progressController.add(
      MaintenanceProgress(
        taskName: '内存清理',
        progress: 0.0,
        statusMessage: '准备清理系统内存',
      ),
    );

    try {
      // 监听内存清理进度
      _memoryCleaner.cleanupProgressStream.listen((progress) {
        final overallProgress = taskProgress * 0.8 + progress.progress * 0.2; // 内存清理占20%权重
        _progressController.add(
          MaintenanceProgress(
            taskName: '内存清理',
            progress: overallProgress,
            statusMessage: progress.statusMessage,
          ),
        );
      });

      // 执行内存清理
      final cleanupResult = await _memoryCleaner.cleanMemoryAsync(CleanupLevel.normal);
      
      results['memoryCleanup'] = cleanupResult.toJson();
      totalFreedSpaceMB += cleanupResult.cleanedSpaceMB;
      totalCleanedFiles += cleanupResult.cleanedFiles;
      
      LogManager.logInfo('内存清理完成，释放空间: ${cleanupResult.cleanedSpaceMB} MB', 'SystemMaintenanceScheduler');
      _progressController.add(
        MaintenanceProgress(
          taskName: '内存清理',
          progress: taskProgress + 0.2,
          statusMessage: '内存清理完成',
        ),
      );
    } catch (e) {
      LogManager.logError('内存清理任务失败: $e', 'SystemMaintenanceScheduler');
      results['memoryCleanup'] = {'error': e.toString(), 'success': false};
      throw e; // 重新抛出异常，由上层处理
    }
  }

  /// 执行系统优化任务
  Future<void> _executeSystemOptimization(
      Map<String, dynamic> results,
      int totalFreedSpaceMB,
      int totalCleanedFiles,
      double taskProgress) async {
    LogManager.logInfo('开始执行系统优化任务', 'SystemMaintenanceScheduler');
    _progressController.add(
      MaintenanceProgress(
        taskName: '系统优化',
        progress: taskProgress,
        statusMessage: '准备优化系统设置',
      ),
    );

    try {
      // 获取应用配置（这里假设从全局获取）
      final appConfig = AppConfig(); // 实际实现中可能需要从全局状态或依赖注入获取
      
      // 执行系统优化
      final optimizationResult = await _systemOptimizer.performOptimizationAsync(appConfig);
      
      results['systemOptimization'] = optimizationResult.toJson();
      
      // 累加释放空间和清理文件数
      if (optimizationResult.diskCleanupResult != null) {
        totalFreedSpaceMB += optimizationResult.diskCleanupResult!.freedSpaceMB;
        totalCleanedFiles += optimizationResult.diskCleanupResult!.cleanedFiles;
      }
      
      LogManager.logInfo('系统优化完成', 'SystemMaintenanceScheduler');
      _progressController.add(
        MaintenanceProgress(
          taskName: '系统优化',
          progress: taskProgress + 0.4, // 系统优化占40%权重
          statusMessage: '系统优化完成',
        ),
      );
    } catch (e) {
      LogManager.logError('系统优化任务失败: $e', 'SystemMaintenanceScheduler');
      results['systemOptimization'] = {'error': e.toString(), 'success': false};
      throw e;
    }
  }

  /// 执行性能监控任务
  Future<void> _executePerformanceMonitor(
      Map<String, dynamic> results,
      double taskProgress) async {
    LogManager.logInfo('开始执行性能监控任务', 'SystemMaintenanceScheduler');
    _progressController.add(
      MaintenanceProgress(
        taskName: '性能监控',
        progress: taskProgress,
        statusMessage: '收集当前系统性能数据',
      ),
    );

    try {
      // 获取当前性能数据
      final currentData = await _performanceMonitor.getCurrentPerformanceData();
      
      // 获取性能统计信息
      final stats = await _performanceMonitor.getPerformanceStatistics();
      
      results['performanceMonitor'] = {
        'current': currentData.toJson(),
        'statistics': stats,
        'success': true,
      };
      
      LogManager.logInfo('性能监控数据收集完成', 'SystemMaintenanceScheduler');
      _progressController.add(
        MaintenanceProgress(
          taskName: '性能监控',
          progress: taskProgress + 0.1, // 性能监控占10%权重
          statusMessage: '性能监控完成',
        ),
      );
    } catch (e) {
      LogManager.logError('性能监控任务失败: $e', 'SystemMaintenanceScheduler');
      results['performanceMonitor'] = {'error': e.toString(), 'success': false};
      throw e;
    }
  }

  /// 执行所有任务
  Future<void> _executeAllTasks(
      Map<String, dynamic> results,
      int totalFreedSpaceMB,
      int totalCleanedFiles,
      double taskProgress) async {
    // 依次执行所有任务
    await _executePerformanceMonitor(results, taskProgress); // 先获取基准性能数据
    await _executeMemoryCleanup(results, totalFreedSpaceMB, totalCleanedFiles, taskProgress + 0.1);
    await _executeSystemOptimization(results, totalFreedSpaceMB, totalCleanedFiles, taskProgress + 0.3);
    await _executePerformanceMonitor(results, taskProgress + 0.7); // 再次获取性能数据进行对比
  }

  /// 暂停维护任务
  void pauseMaintenance() {
    if (_state == MaintenanceSchedulerState.running) {
      _isPaused = true;
      _state = MaintenanceSchedulerState.paused;
      LogManager.logInfo('维护任务已暂停', 'SystemMaintenanceScheduler');
    } else {
      LogManager.logWarning('无法暂停非运行中的维护任务', 'SystemMaintenanceScheduler');
    }
  }

  /// 恢复维护任务
  Future<MaintenanceResult> resumeMaintenance() async {
    if (_state == MaintenanceSchedulerState.paused) {
      LogManager.logInfo('恢复维护任务', 'SystemMaintenanceScheduler');
      _isPaused = false;
      // 重新执行剩余任务
      return performMaintenance(_scheduledTasks);
    } else {
      LogManager.logWarning('无法恢复非暂停状态的维护任务', 'SystemMaintenanceScheduler');
      return MaintenanceResult(
        success: false,
        errorMessage: '维护任务未处于暂停状态',
      );
    }
  }

  /// 停止维护任务
  void stopMaintenance() {
    if (_state == MaintenanceSchedulerState.running || _state == MaintenanceSchedulerState.paused) {
      _isPaused = true;
      _state = MaintenanceSchedulerState.idle;
      _activeTasks.clear();
      LogManager.logInfo('维护任务已停止', 'SystemMaintenanceScheduler');
      
      // 发送停止状态
      _progressController.add(
        MaintenanceProgress(
          taskName: '系统维护',
          progress: 0.0,
          statusMessage: '维护已停止',
          isCompleted: false,
        ),
      );
    } else {
      LogManager.logWarning('无法停止非运行或非暂停状态的维护任务', 'SystemMaintenanceScheduler');
    }
  }

  /// 启用或禁用自动维护
  void setAutoMaintenanceEnabled(bool enabled) {
    if (_autoMaintenanceEnabled != enabled) {
      _autoMaintenanceEnabled = enabled;
      
      if (enabled) {
        _setupScheduledMaintenance();
      } else {
        _cancelScheduledMaintenance();
      }
      
      LogManager.logInfo('自动维护已${enabled ? '启用' : '禁用'}', 'SystemMaintenanceScheduler');
    }
  }

  /// 设置自动维护间隔
  void setAutoMaintenanceInterval(Duration interval) {
    if (_autoMaintenanceInterval != interval) {
      _autoMaintenanceInterval = interval;
      
      if (_autoMaintenanceEnabled) {
        _setupScheduledMaintenance();
      }
      
      LogManager.logInfo('自动维护间隔已设置为: $interval', 'SystemMaintenanceScheduler');
    }
  }

  /// 设置要调度的任务
  void setScheduledTasks(List<MaintenanceTaskType> tasks) {
    _scheduledTasks = tasks;
    LogManager.logInfo('已设置定期任务: $tasks', 'SystemMaintenanceScheduler');
  }

  /// 获取当前状态
  MaintenanceSchedulerState get state => _state;

  /// 获取进度流
  Stream<MaintenanceProgress> get progressStream => _progressController.stream;

  /// 获取结果流
  Stream<MaintenanceResult> get resultStream => _resultController.stream;

  /// 获取活跃任务
  List<String> get activeTasks => List.unmodifiable(_activeTasks);

  /// 获取是否启用自动维护
  bool get isAutoMaintenanceEnabled => _autoMaintenanceEnabled;

  /// 获取自动维护间隔
  Duration get autoMaintenanceInterval => _autoMaintenanceInterval;

  /// 获取调度任务列表
  List<MaintenanceTaskType> get scheduledTasks => List.unmodifiable(_scheduledTasks);

  /// 获取当前性能数据
  Future<SystemPerformanceData> getCurrentPerformanceData() async {
    return await _performanceMonitor.getCurrentPerformanceData();
  }

  /// 获取性能历史数据
  Future<List<SystemPerformanceData>> getPerformanceHistory() async {
    return await _performanceMonitor.getPerformanceHistory();
  }

  /// 获取内存清理统计信息
  Future<Map<String, dynamic>> getCleanupStatistics() async {
    return await _memoryCleaner.getCleanupStatistics();
  }

  /// 释放资源
  void dispose() {
    _cancelScheduledMaintenance();
    _progressController.close();
    _resultController.close();
    _performanceMonitor.dispose();
    LogManager.logInfo('系统维护调度器已释放资源', 'SystemMaintenanceScheduler');
  }
}
