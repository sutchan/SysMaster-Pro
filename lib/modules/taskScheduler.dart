/// 文件名: taskScheduler.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
import '../config/appConfig.dart' show LogLevel;
import '../utils/config_manager.dart';
import 'log_manager.dart';

/// 任务类型枚举
enum TaskType {
  /// 系统维护任务
  systemMaintenance,
  /// 分析类型任务
  analysis,
  /// 自定义脚本任务
  customScript,
  /// 清理任务
  cleanup,
  /// 监控任务
  monitoring,
}

/// 任务执行频率枚举
enum TaskFrequency {
  /// 一次性执行任务
  once,
  /// 每天
  daily,
  /// 每周
  weekly,
  /// 每月
  monthly,
  /// 自定义间隔
  custom,
}

/// 任务状态枚举
enum TaskStatus {
  /// 未启动
  notStarted,
  /// 执行中
  running,
  /// 已完成
  completed,
  /// 错误
  failed,
  /// 已暂停
  paused,
  /// 已禁用
  disabled,
}

/// 定时任务类
class ScheduledTask {
  /// 任务唯一标识符
  final String id;
  
  /// 任务名称
  final String name;
  
  /// 任务描述
  final String description;
  
  /// 任务类型
  final TaskType type;
  
  /// 执行频率
  final TaskFrequency frequency;
  
  /// 下次执行时间
  final DateTime nextRunTime;
  
  /// 自定义间隔(分钟)
  final int customIntervalMinutes;
  
  /// 任务参数
  final Map<String, dynamic> parameters;
  
  /// 是否启用
  final bool isEnabled;
  
  /// 最后执行状态
  final TaskStatus lastStatus;
  
  /// 最后执行时间
  final DateTime? lastRunTime;
  
  /// 构造函数
  ScheduledTask({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.frequency,
    required this.nextRunTime,
    this.customIntervalMinutes = 60,
    this.parameters = const {},
    this.isEnabled = true,
    this.lastStatus = TaskStatus.notStarted,
    this.lastRunTime,
  });

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.index,
      'frequency': frequency.index,
      'nextRunTime': nextRunTime.toIso8601String(),
      'customIntervalMinutes': customIntervalMinutes,
      'parameters': parameters,
      'isEnabled': isEnabled,
      'lastStatus': lastStatus.index,
      'lastRunTime': lastRunTime?.toIso8601String(),
    };
  }

  /// 从Map创建实例
  factory ScheduledTask.fromMap(Map<String, dynamic> map) {
    return ScheduledTask(
      id: map['id'],
      name: map['name'],
      description: map['description'] ?? '',
      type: TaskType.values[map['type']],
      frequency: TaskFrequency.values[map['frequency']],
      nextRunTime: DateTime.parse(map['nextRunTime']),
      customIntervalMinutes: map['customIntervalMinutes'] ?? 60,
      parameters: Map<String, dynamic>.from(map['parameters'] ?? {}),
      isEnabled: map['isEnabled'] ?? true,
      lastStatus: TaskStatus.values[map['lastStatus'] ?? 0],
      lastRunTime: map['lastRunTime'] != null ? DateTime.parse(map['lastRunTime']) : null,
    );
  }

  /// 创建副本
  ScheduledTask copyWith({
    String? id,
    String? name,
    String? description,
    TaskType? type,
    TaskFrequency? frequency,
    DateTime? nextRunTime,
    int? customIntervalMinutes,
    Map<String, dynamic>? parameters,
    bool? isEnabled,
    TaskStatus? lastStatus,
    DateTime? lastRunTime,
  }) {
    return ScheduledTask(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      frequency: frequency ?? this.frequency,
      nextRunTime: nextRunTime ?? this.nextRunTime,
      customIntervalMinutes: customIntervalMinutes ?? this.customIntervalMinutes,
      parameters: parameters ?? this.parameters,
      isEnabled: isEnabled ?? this.isEnabled,
      lastStatus: lastStatus ?? this.lastStatus,
      lastRunTime: lastRunTime ?? this.lastRunTime,
    );
  }

  /// 计算下次执行时间
  DateTime calculateNextRunTime() {
    final now = DateTime.now();
    
    switch (frequency) {
      case TaskFrequency.once:
        if (nextRunTime.isBefore(now)) {
          // 一次性执行任务已过期，不再执行
          return DateTime.fromMillisecondsSinceEpoch(0);
        }
        return nextRunTime;
        
      case TaskFrequency.daily:
        var next = DateTime(now.year, now.month, now.day, 
            nextRunTime.hour, nextRunTime.minute, nextRunTime.second);
        if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
          next = next.add(const Duration(days: 1));
        }
        return next;

      case TaskFrequency.monthly:
        var next = DateTime(now.year, now.month, nextRunTime.day,
            nextRunTime.hour, nextRunTime.minute, nextRunTime.second);
        if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
          next = DateTime(now.year, now.month + 1, nextRunTime.day,
              nextRunTime.hour, nextRunTime.minute, nextRunTime.second);
        }
        return next;

      case TaskFrequency.custom:
        var next = lastRunTime ?? nextRunTime;
        while (next.isBefore(now) || next.isAtSameMomentAs(now)) {
          next = next.add(Duration(minutes: customIntervalMinutes));
        }
        return next;
    }
  }
}

/// 任务执行结果类
class TaskExecutionResult {
  /// 是否成功
  final bool success;
  
  /// 错误消息
  final String errorMessage;
  
  /// 执行时间(毫秒)
  final int executionTimeMs;
  
  /// 额外结果数据
  final Map<String, dynamic> resultData;
  
  /// 构造函数
  TaskExecutionResult({
    required this.success,
    this.errorMessage = '',
    this.executionTimeMs = 0,
    this.resultData = const {},
  });

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'errorMessage': errorMessage,
      'executionTimeMs': executionTimeMs,
      'resultData': resultData,
    };
  }
}

/// 任务执行历史记录类
class TaskExecutionHistory {
  /// 执行ID
  final String executionId;
  
  /// 任务ID
  final String taskId;
  
  /// 开始时间
  final DateTime startTime;
  
  /// 结束时间
  final DateTime endTime;
  
  /// 执行结果
  final TaskExecutionResult result;
  
  /// 构造函数
  TaskExecutionHistory({
    required this.executionId,
    required this.taskId,
    required this.startTime,
    required this.endTime,
    required this.result,
  });

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'executionId': executionId,
      'taskId': taskId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'result': result.toMap(),
    };
  }

  /// 从Map创建实例
  factory TaskExecutionHistory.fromMap(Map<String, dynamic> map) {
    return TaskExecutionHistory(
      executionId: map['executionId'],
      taskId: map['taskId'],
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      result: TaskExecutionResult(
        success: map['result']['success'],
        errorMessage: map['result']['errorMessage'] ?? '',
        executionTimeMs: map['result']['executionTimeMs'] ?? 0,
        resultData: Map<String, dynamic>.from(map['result']['resultData'] ?? {}),
      ),
    );
  }
}

/// 任务调度器类
class TaskScheduler {
  // 单例模式
  static final TaskScheduler _instance = TaskScheduler._internal();
  factory TaskScheduler() => _instance;

  // 私有构造函数
  TaskScheduler._internal() {
    _loadTasks();
    _loadExecutionHistory();
    _initializeScheduler();
    LogManager.logInfo('定时任务调度器初始化完成', 'TaskScheduler');
  }

  // 任务列表
  final List<ScheduledTask> _tasks = [];
  
  // 执行历史记录
  final List<TaskExecutionHistory> _executionHistory = [];
  
  // 定时器
  Timer? _schedulerTimer;
  
  // 任务执行控制器
  final StreamController<TaskExecutionHistory> _executionController = 
      StreamController<TaskExecutionHistory>.broadcast();

  /// 获取任务执行流
Stream<TaskExecutionHistory> get executionStream => _executionController.stream;

  /// 初始化调度器
  void _initializeScheduler() {
    // 每分钟检查一次任务执行    _schedulerTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkAndExecuteTasks();
    });
    
    // 立即执行一次检查    _checkAndExecuteTasks();
  }

  /// 检测并执行到期任务
  void _checkAndExecuteTasks() {
    final now = DateTime.now();
    
    for (var task in List.from(_tasks)) {
      if (!task.isEnabled) continue;
      
      if (task.nextRunTime.isBefore(now) || task.nextRunTime.isAtSameMomentAs(now)) {
        _executeTask(task);
      }
    }
  }

  /// 执行任务
  Future<void> _executeTask(ScheduledTask task) async {
    LogManager.logInfo('开始执行任务: ${task.name} (ID: ${task.id})', 'TaskScheduler');
    
    final executionId = 'exec_${DateTime.now().millisecondsSinceEpoch}_${task.id}';
    final startTime = DateTime.now();
    TaskExecutionResult? result;
    
    try {
      // 根据任务类型执行不同的操作      switch (task.type) {
        case TaskType.systemMaintenance:
          result = await _executeSystemMaintenanceTask(task);
          break;
        case TaskType.analysis:
          result = await _executeAnalysisTask(task);
          break;
        case TaskType.customScript:
          result = await _executeCustomScriptTask(task);
          break;
        case TaskType.cleanup:
          result = await _executeCleanupTask(task);
          break;
        case TaskType.monitoring:
          result = await _executeMonitoringTask(task);
          break;
        default:
          throw Exception('未知的任务类型: ${task.type}');
      }
    } catch (e) {
      LogManager.logError('任务执行错误: $e', 'TaskScheduler');
      result = TaskExecutionResult(
        success: false,
        errorMessage: e.toString(),
      );
    } finally {
      if (result != null) {
        final endTime = DateTime.now();
        final executionTimeMs = endTime.difference(startTime).inMilliseconds;
        
        final history = TaskExecutionHistory(
          executionId: executionId,
          taskId: task.id,
          startTime: startTime,
          endTime: endTime,
          result: result.copyWith(executionTimeMs: executionTimeMs),
        );
        
        // 更新任务状态        final updatedTask = task.copyWith(
          lastRunTime: startTime,
          lastStatus: result.success ? TaskStatus.completed : TaskStatus.failed,
          nextRunTime: task.frequency == TaskFrequency.once 
              ? DateTime.fromMillisecondsSinceEpoch(0) // 一次性任务标记为已完成              : task.calculateNextRunTime(),
        );
        
        _updateTask(updatedTask);
        _addExecutionHistory(history);
        _executionController.add(history);
        
        LogManager.logInfo(
          '任务执行完成: ${task.name}, 状态: ${result.success ? '成功' : '错误'}, 耗时: ${executionTimeMs}ms', 
          'TaskScheduler'
        );
      }
    }
  }

  /// 执行系统维护任务
  Future<TaskExecutionResult> _executeSystemMaintenanceTask(ScheduledTask task) async {
    // 这里需要集成系统维护模块    // 临时返回模拟结果
    return TaskExecutionResult(
      success: true,
      resultData: {'maintenanceType': task.parameters['maintenanceType'] ?? 'general'},
    );
  }

  /// 执行分析任务
  Future<TaskExecutionResult> _executeAnalysisTask(ScheduledTask task) async {
    // 临时返回模拟结果
    return TaskExecutionResult(
      success: true,
      resultData: {'analysisResult': '系统状态良好'},
    );
  }

  /// 执行自定义脚本任务
Future<TaskExecutionResult> _executeCustomScriptTask(ScheduledTask task) async {
    // 安全检测和执行自定义脚本    // 临时返回模拟结果
    return TaskExecutionResult(
      success: true,
      resultData: {'scriptOutput': '脚本执行成功'},
    );
  }

  /// 执行清理任务
  Future<TaskExecutionResult> _executeCleanupTask(ScheduledTask task) async {
    // 临时返回模拟结果
    return TaskExecutionResult(
      success: true,
      resultData: {'cleanedSpaceMB': 1024, 'filesCleaned': 156},
    );
  }

  /// 执行监控任务
  Future<TaskExecutionResult> _executeMonitoringTask(ScheduledTask task) async {
    // 临时返回模拟结果
    return TaskExecutionResult(
      success: true,
      resultData: {'monitoringData': '系统监控数据已采集'},
    );
  }

  /// 添加任务
  String addTask(ScheduledTask task) {
    _tasks.add(task);
    _saveTasks();
    LogManager.logInfo('添加任务: ${task.name} (ID: ${task.id})', 'TaskScheduler');
    return task.id;
  }

  /// 更新任务
  void updateTask(ScheduledTask task) {
    _updateTask(task);
    _saveTasks();
    LogManager.logInfo('更新任务: ${task.name} (ID: ${task.id})', 'TaskScheduler');
  }

  /// 内部更新任务方法
  void _updateTask(ScheduledTask task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
  }

  /// 删除任务
  void deleteTask(String taskId) {
    _tasks.removeWhere((task) => task.id == taskId);
    _saveTasks();
    LogManager.logInfo('删除任务: $taskId', 'TaskScheduler');
  }

  /// 启用/禁用任务
  void toggleTaskEnabled(String taskId, bool enabled) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isEnabled: enabled);
      _saveTasks();
      LogManager.logInfo(
        '${enabled ? '启用' : '禁用'}任务: ${_tasks[index].name} (ID: $taskId)', 
        'TaskScheduler'
      );
    }
  }

  /// 手动执行任务
  Future<void> executeTaskManually(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('任务不存在'));
    await _executeTask(task);
  }

  /// 获取所有任务
List<ScheduledTask> getAllTasks() {
    return List.from(_tasks);
  }

  /// 获取任务
  ScheduledTask? getTask(String taskId) {
    return _tasks.firstWhere((task) => task.id == taskId, orElse: () => null);
  }

  /// 获取任务执行历史
  List<TaskExecutionHistory> getTaskHistory(String taskId, {int limit = 10}) {
    return _executionHistory
        .where((history) => history.taskId == taskId)
        .toList()
        .reversed
        .take(limit)
        .toList();
  }

  /// 添加执行历史
  void _addExecutionHistory(TaskExecutionHistory history) {
    _executionHistory.add(history);
    
    // 只保存最近1000条历史记录    if (_executionHistory.length > 1000) {
      _executionHistory.removeRange(0, _executionHistory.length - 1000);
    }
    
    _saveExecutionHistory();
  }

  /// 保存任务到存储
void _saveTasks() {
    try {
      final tasksData = json.encode(_tasks.map((task) => task.toMap()).toList());
      ConfigManager.saveValue('scheduledTasks', tasksData);
    } catch (e) {
      LogManager.logError('保存任务错误: $e', 'TaskScheduler');
    }
  }

  /// 加载任务
  void _loadTasks() {
    try {
      final tasksData = ConfigManager.getValue('scheduledTasks');
      if (tasksData != null) {
        final List<dynamic> tasksJson = json.decode(tasksData);
        _tasks.addAll(tasksJson.map((json) => ScheduledTask.fromMap(json)));
        LogManager.logInfo('加载了 ${_tasks.length} 个任务', 'TaskScheduler');
      }
    } catch (e) {
      LogManager.logError('加载任务错误: $e', 'TaskScheduler');
      _tasks.clear();
    }
  }

  /// 保存执行历史到存储
  void _saveExecutionHistory() {
    try {
      final historyData = json.encode(_executionHistory.map((history) => history.toMap()).toList());
      ConfigManager.saveValue('taskExecutionHistory', historyData);
    } catch (e) {
      LogManager.logError('保存执行历史错误: $e', 'TaskScheduler');
    }
  }

  /// 加载执行历史
  void _loadExecutionHistory() {
    try {
      final historyData = ConfigManager.getValue('taskExecutionHistory');
      if (historyData != null) {
        final List<dynamic> historyJson = json.decode(historyData);
        _executionHistory.addAll(
            historyJson.map((json) => TaskExecutionHistory.fromMap(json as Map<String, dynamic>)));
        LogManager.logInfo('加载了 ${_executionHistory.length} 条执行历史', 'TaskScheduler');
      }
    } catch (e) {
      LogManager.logError('加载执行历史错误: $e', 'TaskScheduler');
      _executionHistory.clear();
    }
  }

