import 'dart:async';
import 'package:flutter/foundation.dart';
import '../modules/log_manager.dart' as log;
import '../utils/system_optimizer_util.dart';
import '../utils/cleanup_task_scheduler.dart';

/// 维护任务类型枚举
enum MaintenanceTaskType {
  /// 内存清理
  memoryCleanup,
  /// 磁盘清理
  diskCleanup,
  /// 服务优化
  serviceOptimization,
  /// 启动项优化
  startupOptimization,
  /// 网络优化
  networkOptimization,
  /// 系统更新检查
  systemUpdateCheck,
  /// 完整系统扫描
  fullSystemScan,
  /// 系统清理
  systemCleanup,
  /// 浏览器清理
  browserCleanup,
  /// 注册表修复
  registryRepair,
  /// 性能优化
  performanceOptimize,
  /// 磁盘碎片整理
  diskDefrag,
  /// 注册表清理
  registryCleanup,
  /// 恶意软件扫描
  malwareScan,
  /// 系统优化
  systemOptimization,
  /// 系统扫描
  systemScan,
}

/// 维护进度类
class MaintenanceProgress {
  /// 当前进度百分比
  final int progress;
  
  /// 当前任务名称
  final String currentTask;
  
  /// 是否完成
  final bool isCompleted;
  
  /// 是否成功
  final bool isSuccessful;
  
  /// 错误消息
  final String? errorMessage;
  
  /// 耗时（毫秒）
  final int? durationMs;
  
  MaintenanceProgress({
    this.progress = 0,
    this.currentTask = '',
    this.isCompleted = false,
    this.isSuccessful = false,
    this.errorMessage,
    this.durationMs,
  });
  
  /// 获取状态信息
  String get status {
    if (isCompleted) {
      if (isSuccessful) return '$currentTask 完成';
      return '$currentTask 失败: $errorMessage';
    }
    return currentTask;
  }
}

/// 维护结果类
class MaintenanceResult {
  /// 任务类型
  final MaintenanceTaskType taskType;
  
  /// 开始时间
  final DateTime startTime;
  
  /// 结束时间
  final DateTime endTime;
  
  /// 是否成功
  final bool success;
  
  /// 结果消息
  final String message;
  
  /// 释放的资源（例如内存、磁盘空间，单位MB）
  final int? resourcesFreed;
  
  MaintenanceResult({
    required this.taskType,
    required this.startTime,
    required this.endTime,
    required this.success,
    required this.message,
    this.resourcesFreed = 0,
  });
  
  /// 获取时间戳（使用startTime作为时间戳）
  DateTime get timestamp => startTime;
  
  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'taskType': taskType.toString(),
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
      'success': success,
      'message': message,
      'resourcesFreed': resourcesFreed,
    };
  }
  
  /// 获取耗时（秒）
  int get durationInSeconds => endTime.difference(startTime).inSeconds;
  
  /// 转换为Map，用于数据传递
  Map<String, dynamic> toMap() {
    return {
      'taskType': taskType.name,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'success': success,
      'message': message,
      'resourcesFreed': resourcesFreed,
      'durationInSeconds': durationInSeconds,
    };
  }
}

/// 系统维护提供者类，负责管理系统维护相关的状态和操作
class SystemMaintenanceProvider extends ChangeNotifier {
  /// 系统优化工具实例
  final SystemOptimizerUtil _systemOptimizer = SystemOptimizerUtil.instance;
  
  /// 清理任务调度器实例
  final CleanupTaskScheduler _cleanupScheduler = CleanupTaskScheduler.instance;
  
  /// 当前维护进度
  MaintenanceProgress _progress = MaintenanceProgress();
  
  /// 维护结果历史记录
  List<MaintenanceResult> _resultHistory = [];
  
  /// 是否正在执行维护任务
  bool _isPerformingMaintenance = false;
  bool _isRunning = false; // 添加isRunning标志
  
  // StreamControllers用于进度和结果更新
  final StreamController<MaintenanceProgress> _progressController = StreamController<MaintenanceProgress>.broadcast();
  final StreamController<MaintenanceResult> _resultController = StreamController<MaintenanceResult>.broadcast();
  
  /// 是否启用自动维护
  bool _autoMaintenanceEnabled = false;
  
  /// 维护间隔（分钟）
  int _maintenanceInterval = 60 * 24; // 默认24小时
  
  // 维护设置
  bool _isAutoMaintenanceEnabled = false;
  int _autoMaintenanceInterval = 7; // 默认7天
  
  // Getters
  bool get isAutoMaintenanceEnabled => _isAutoMaintenanceEnabled;
  int get autoMaintenanceInterval => _autoMaintenanceInterval;
  bool get isMaintenanceRunning => _isRunning;
  
  /// 获取当前维护进度
  MaintenanceProgress get progress => _progress;
  
  /// 获取维护结果历史
  List<MaintenanceResult> get resultHistory => _resultHistory;
  
  /// 获取是否正在执行维护任务
    bool get isPerformingMaintenance => _isPerformingMaintenance;
    
    /// 获取是否正在运行维护
    bool get isMaintenanceRunning => _isRunning;
    
    // Stream getters
    Stream<MaintenanceProgress> get progressStream => _progressController.stream;
    Stream<MaintenanceResult> get resultStream => _resultController.stream;
  
  /// 获取是否启用自动维护
  bool get autoMaintenanceEnabled => _autoMaintenanceEnabled;
  
  /// 获取维护间隔（分钟）
  int get maintenanceInterval => _maintenanceInterval;
  
  /// 执行单个维护任务
  Future<void> performMaintenanceTask(MaintenanceTaskType taskType) async {
    if (_isPerformingMaintenance) {
      log.LogManager.logWarning('已有维护任务在执行中，忽略新请求', 'SystemMaintenanceProvider');
      return;
    }
    
    _isPerformingMaintenance = true;
    _progress = MaintenanceProgress(
      progress: 0,
      currentTask: getTaskTypeName(taskType),
      isCompleted: false,
      isSuccessful: false,
    );
    
    final startTime = DateTime.now();
    notifyListeners();
    
    try {
      log.LogManager.logInfo('开始执行维护任务: ${getTaskTypeName(taskType)}', 'SystemMaintenanceProvider');
      
      // 模拟进度更新
      for (int i = 10; i <= 90; i += 10) {
        await Future.delayed(Duration(milliseconds: 200));
        _progress = MaintenanceProgress(
          progress: i,
          currentTask: getTaskTypeName(taskType),
          isCompleted: false,
          isSuccessful: false,
        );
        notifyListeners();
      }
      
      // 执行实际的维护操作
      int? resourcesFreed = await _executeActualMaintenance(taskType);
      
      final endTime = DateTime.now();
      final durationMs = endTime.difference(startTime).inMilliseconds;
      
      // 更新进度为完成
        _progress = MaintenanceProgress(
          progress: 100,
          currentTask: getTaskTypeName(taskType),
          isCompleted: true,
          isSuccessful: true,
          durationMs: durationMs,
        );
        
        // 发送进度更新到流
        _progressController.add(_progress);
      
      // 添加到历史记录
      final result = MaintenanceResult(
        taskType: taskType,
        startTime: startTime,
        endTime: endTime,
        success: true,
        message: '${getTaskTypeName(taskType)} 完成',
        resourcesFreed: resourcesFreed,
      );
      
      // 发送结果到流
      _resultController.add(result);
      _resultHistory.insert(0, result);
      // 限制历史记录数量
      if (_resultHistory.length > 10) {
        _resultHistory = _resultHistory.sublist(0, 10);
      }
      
      log.LogManager.logInfo('维护任务完成: ${getTaskTypeName(taskType)}', 'SystemMaintenanceProvider');
    } catch (e) {
      log.LogManager.logError('维护任务执行失败: $e', 'SystemMaintenanceProvider');
      
      _progress = MaintenanceProgress(
        progress: 100,
        currentTask: getTaskTypeName(taskType),
        isCompleted: true,
        isSuccessful: false,
        errorMessage: e.toString(),
      );
      
      // 发送进度更新到流
      _progressController.add(_progress);
      
      // 添加失败结果到历史记录
      final result = MaintenanceResult(
        taskType: taskType,
        startTime: startTime,
        endTime: DateTime.now(),
        success: false,
        message: '${getTaskTypeName(taskType)} 失败: $e',
      );
      
      // 发送结果到流
      _resultController.add(result);
        _resultHistory.insert(0, result);
      } finally {
        _isPerformingMaintenance = false;
        notifyListeners();
      }
    }
    
    /// 停止正在进行的维护任务
    Future<void> stopMaintenance() async {
      _isPerformingMaintenance = false;
      _isRunning = false;
      
      // 重置进度
      _progress = MaintenanceProgress(
        progress: 0,
        currentTask: '',
        isCompleted: false,
      );
      
      // 发送进度更新到流
      _progressController.add(_progress);
      notifyListeners();
    }
    
    /// 执行所有维护任务
    Future<void> performMaintenance() async {
      _isRunning = true;
      // 执行所有维护任务
      for (var taskType in [MaintenanceTaskType.memoryCleanup, MaintenanceTaskType.diskCleanup, MaintenanceTaskType.systemOptimization]) {
        await performMaintenanceTask(taskType);
      }
      _isRunning = false;
    }
    
    /// 停止正在进行的维护任务
    Future<void> stopMaintenance() async {
      _isPerformingMaintenance = false;
      _isRunning = false;
      
      // 重置进度
      _progress = MaintenanceProgress(
        progress: 0,
        currentTask: '',
        isCompleted: false,
      );
      
      // 发送进度更新到流
      _progressController.add(_progress);
      notifyListeners();
    }
  
  /// 执行实际的维护操作
  Future<int?> _executeActualMaintenance(MaintenanceTaskType taskType) async {
    switch (taskType) {
      case MaintenanceTaskType.memoryCleanup:
        return await _systemOptimizer.cleanMemory() as int?;
      case MaintenanceTaskType.diskCleanup:
        return await _systemOptimizer.cleanDisk() as int?;
      case MaintenanceTaskType.serviceOptimization:
        await _systemOptimizer.optimizeServices();
        return null;
      case MaintenanceTaskType.startupOptimization:
        await _systemOptimizer.optimizeStartup();
        return null;
      case MaintenanceTaskType.networkOptimization:
        await _systemOptimizer.optimizeNetwork();
        return null;
      case MaintenanceTaskType.systemUpdateCheck:
        // 模拟检查更新
        await Future.delayed(Duration(seconds: 1));
        return null;
      case MaintenanceTaskType.fullSystemScan:
        // 执行完整系统扫描
        await _performFullSystemScan();
        return null;
      default:
        return null;
    }
  }
  
  /// 执行完整系统扫描
  Future<void> _performFullSystemScan() async {
    // 这里会依次执行所有的维护任务
    for (var taskType in MaintenanceTaskType.values) {
      if (taskType != MaintenanceTaskType.fullSystemScan) {
        _progress = MaintenanceProgress(
          progress: 100 ~/ (MaintenanceTaskType.values.length - 1) * MaintenanceTaskType.values.indexOf(taskType),
          currentTask: '完整扫描 - ${getTaskTypeName(taskType)}',
          isCompleted: false,
          isSuccessful: false,
        );
        notifyListeners();
        
        await _executeActualMaintenance(taskType);
      }
    }
  }
  
  /// 设置自动维护状态
  void setAutoMaintenanceEnabled(bool enabled) {
    _autoMaintenanceEnabled = enabled;
    _cleanupScheduler.setAutoCleanupEnabled(enabled);
    notifyListeners();
  }
  
  // 设置自动维护状态
  void setAutoMaintenance(bool enabled) {
    _isAutoMaintenanceEnabled = enabled;
    notifyListeners();
  }
  
  // 设置自动维护间隔
  void setAutoMaintenanceInterval(int days) {
    _autoMaintenanceInterval = days;
    notifyListeners();
  }
  
  /// 设置维护间隔
  void setMaintenanceInterval(int minutes) {
    _maintenanceInterval = minutes;
    _cleanupScheduler.setCleanupInterval(minutes);
    notifyListeners();
  }
  
  /// 获取任务类型的中文名称
  String getTaskTypeName(MaintenanceTaskType taskType) {
    switch (taskType) {
      case MaintenanceTaskType.memoryCleanup:
        return '内存清理';
      case MaintenanceTaskType.diskCleanup:
        return '磁盘清理';
      case MaintenanceTaskType.serviceOptimization:
        return '服务优化';
      case MaintenanceTaskType.startupOptimization:
        return '启动项优化';
      case MaintenanceTaskType.networkOptimization:
        return '网络优化';
      case MaintenanceTaskType.systemUpdateCheck:
        return '系统更新检查';
      case MaintenanceTaskType.fullSystemScan:
        return '完整系统扫描';
      default:
        return '未知任务';
    }
  }
  
  /// 清除历史记录
  void clearHistory() {
    _resultHistory.clear();
    notifyListeners();
  }
  
  /// 取消当前正在执行的维护任务
  void cancelMaintenance() {
    // 这里可以添加取消维护任务的逻辑
    // 注意：在实际应用中，可能需要更复杂的取消机制
    _isPerformingMaintenance = false;
    _progress = MaintenanceProgress();
    notifyListeners();
  }
  
  /// 执行所有维护任务
  Future<void> performMaintenance() async {
    _isRunning = true;
    // 执行所有维护任务
    for (var taskType in [MaintenanceTaskType.memoryCleanup, MaintenanceTaskType.diskCleanup, MaintenanceTaskType.systemOptimization]) {
      await performMaintenanceTask(taskType);
    }
    _isRunning = false;
  }
}