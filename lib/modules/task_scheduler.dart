/// 文件名: task_scheduler.dart
/// 版本号: 1.0.0
/// 更新日期: 2025-11-22
/// 描述: 任务调度模块，负责定义任务、任务执行历史、任务状态以及任务调度器。
///      提供任务的创建、读取、更新、删除和执行功能。
import 'dart:async';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'dart:io' as io;
import '../modules/logManager.dart' as log;

/// 任务状态枚举
enum TaskStatus {
  notStarted,
  running,
  completed,
  failed,
  paused,
  disabled,
}

/// 任务执行结果类
class TaskExecutionResult {
  final bool success;
  final String errorMessage;
  final int executionTimeMs; // 执行时间，毫秒

  TaskExecutionResult({
    required this.success,
    this.errorMessage = '',
    required this.executionTimeMs,
  });

  Map<String, dynamic> toJson() => {
        'success': success,
        'errorMessage': errorMessage,
        'executionTimeMs': executionTimeMs,
      };

  factory TaskExecutionResult.fromJson(Map<String, dynamic> json) =>
      TaskExecutionResult(
        success: json['success'] as bool,
        errorMessage: json['errorMessage'] as String,
        executionTimeMs: json['executionTimeMs'] as int,
      );
}

/// 任务执行历史类
class TaskExecutionHistory {
  final String taskId;
  final DateTime startTime;
  final TaskExecutionResult result;

  TaskExecutionHistory({
    required this.taskId,
    required this.startTime,
    required this.result,
  });

  Map<String, dynamic> toJson() => {
        'taskId': taskId,
        'startTime': startTime.toIso8601String(),
        'result': result.toJson(),
      };

  factory TaskExecutionHistory.fromJson(Map<String, dynamic> json) =>
      TaskExecutionHistory(
        taskId: json['taskId'] as String,
        startTime: DateTime.parse(json['startTime'] as String),
        result: TaskExecutionResult.fromJson(
            json['result'] as Map<String, dynamic>),
      );
}

/// 计划任务类
class ScheduledTask {
  final String id;
  final String name;
  final String description;
  final bool isEnabled;
  final DateTime nextRunTime;
  final TaskStatus lastStatus;
  final String taskType; // 例如 'memory_cleanup', 'disk_cleanup'
  final Map<String, dynamic> taskConfig; // 任务的具体配置

  ScheduledTask({
    String? id,
    required this.name,
    this.description = '',
    this.isEnabled = true,
    required this.nextRunTime,
    this.lastStatus = TaskStatus.notStarted,
    required this.taskType,
    this.taskConfig = const {},
  }) : id = id ?? const Uuid().v4();

  ScheduledTask copyWith({
    String? id,
    String? name,
    String? description,
    bool? isEnabled,
    DateTime? nextRunTime,
    TaskStatus? lastStatus,
    String? taskType,
    Map<String, dynamic>? taskConfig,
  }) {
    return ScheduledTask(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isEnabled: isEnabled ?? this.isEnabled,
      nextRunTime: nextRunTime ?? this.nextRunTime,
      lastStatus: lastStatus ?? this.lastStatus,
      taskType: taskType ?? this.taskType,
      taskConfig: taskConfig ?? this.taskConfig,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'isEnabled': isEnabled,
        'nextRunTime': nextRunTime.toIso8601String(),
        'lastStatus': lastStatus.name,
        'taskType': taskType,
        'taskConfig': taskConfig,
      };

  factory ScheduledTask.fromJson(Map<String, dynamic> json) => ScheduledTask(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        isEnabled: json['isEnabled'] as bool,
        nextRunTime: DateTime.parse(json['nextRunTime'] as String),
        lastStatus: TaskStatus.values.byName(json['lastStatus'] as String),
        taskType: json['taskType'] as String,
        taskConfig: json['taskConfig'] as Map<String, dynamic>,
      );
}

/// 任务调度器类
class TaskScheduler {
  static const String _tasksKey = 'scheduledTasks';
  static const String _historyKey = 'taskExecutionHistory';
  late SharedPreferences _prefs;
  List<ScheduledTask> _tasks = [];
  List<TaskExecutionHistory> _history = [];
  Timer? _schedulerTimer;

  TaskScheduler() {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadTasksFromPrefs();
    await _loadHistoryFromPrefs();
    _startScheduler();
  }

  /// 从 SharedPreferences 加载任务
  Future<void> _loadTasksFromPrefs() async {
    final tasksJson = _prefs.getStringList(_tasksKey) ?? [];
    _tasks = tasksJson
        .map((jsonString) => ScheduledTask.fromJson(
            json.decode(jsonString) as Map<String, dynamic>))
        .toList();
    log.LogManager.logInfo('加载了 ${_tasks.length} 个计划任务', 'TaskScheduler');
  }

  /// 将任务保存到 SharedPreferences
  Future<void> _saveTasksToPrefs() async {
    final tasksJson = _tasks.map((task) => json.encode(task.toJson())).toList();
    await _prefs.setStringList(_tasksKey, tasksJson);
    log.LogManager.logInfo('保存了 ${_tasks.length} 个计划任务', 'TaskScheduler');
  }

  /// 从 SharedPreferences 加载历史记录
  Future<void> _loadHistoryFromPrefs() async {
    final historyJson = _prefs.getStringList(_historyKey) ?? [];
    _history = historyJson
        .map((jsonString) => TaskExecutionHistory.fromJson(
            json.decode(jsonString) as Map<String, dynamic>))
        .toList();
    // 限制历史记录数量，例如只保留最新的100条
    if (_history.length > 100) {
      _history = _history.sublist(_history.length - 100);
    }
    log.LogManager.logInfo('加载了 ${_history.length} 条任务历史记录', 'TaskScheduler');
  }

  /// 将历史记录保存到 SharedPreferences
  Future<void> _saveHistoryToPrefs() async {
    final historyJson =
        _history.map((entry) => json.encode(entry.toJson())).toList();
    await _prefs.setStringList(_historyKey, historyJson);
    log.LogManager.logInfo('保存了 ${_history.length} 条任务历史记录', 'TaskScheduler');
  }

  /// 启动任务调度器
  void _startScheduler() {
    _schedulerTimer?.cancel();
    _schedulerTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkAndExecuteTasks();
    });
    log.LogManager.logInfo('任务调度器已启动', 'TaskScheduler');
  }

  /// 检查并执行符合条件的任务
  Future<void> _checkAndExecuteTasks() async {
    final now = DateTime.now();
    for (var i = 0; i < _tasks.length; i++) {
      var task = _tasks[i];
      if (task.isEnabled &&
          task.nextRunTime.isBefore(now) &&
          task.lastStatus != TaskStatus.running) {
        log.LogManager.logInfo('准备执行任务: ${task.name}', 'TaskScheduler');
        _tasks[i] = task.copyWith(lastStatus: TaskStatus.running);
        await _saveTasksToPrefs();
        _executeTask(task.id);
      }
    }
  }

  /// 执行单个任务
  Future<void> _executeTask(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    final startTime = DateTime.now();
    TaskExecutionResult result;

    try {
      // 模拟任务执行
      log.LogManager.logInfo('执行任务: ${task.name}', 'TaskScheduler');
      await Future.delayed(const Duration(seconds: 5)); // 模拟耗时操作

      // 根据 taskType 执行不同的逻辑
      switch (task.taskType) {
        case 'memory_cleanup':
          // TODO: 调用 MemoryCleaner 进行内存清理
          log.LogManager.logInfo('执行内存清理任务', 'TaskScheduler');
          break;
        case 'disk_cleanup':
          // TODO: 调用 DiskCleaner 进行磁盘清理
          log.LogManager.logInfo('执行磁盘清理任务', 'TaskScheduler');
          break;
        default:
          log.LogManager.logWarning(
              '未知任务类型: ${task.taskType}', 'TaskScheduler');
      }

      result = TaskExecutionResult(
          success: true,
          executionTimeMs: DateTime.now().difference(startTime).inMilliseconds);
      _updateTaskStatus(taskId, TaskStatus.completed,
          nextRunTime:
              task.nextRunTime.add(const Duration(days: 1))); // 示例：每日任务
    } catch (e) {
      result = TaskExecutionResult(
          success: false,
          errorMessage: e.toString(),
          executionTimeMs: DateTime.now().difference(startTime).inMilliseconds);
      _updateTaskStatus(taskId, TaskStatus.failed);
      log.LogManager.logError('任务执行失败: ${task.name}, 错误: $e', 'TaskScheduler');
    }

    _addHistoryEntry(TaskExecutionHistory(
      taskId: taskId,
      startTime: startTime,
      result: result,
    ));
  }

  /// 更新任务状态
  void _updateTaskStatus(String taskId, TaskStatus status,
      {DateTime? nextRunTime}) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(
        lastStatus: status,
        nextRunTime: nextRunTime ?? _tasks[index].nextRunTime,
      );
      _saveTasksToPrefs();
    }
  }

  /// 添加任务历史记录
  void _addHistoryEntry(TaskExecutionHistory entry) {
    _history.add(entry);
    // 限制历史记录数量
    if (_history.length > 100) {
      _history.removeAt(0);
    }
    _saveHistoryToPrefs();
  }

  /// 获取所有计划任务
  List<ScheduledTask> getAllTasks() {
    return List.unmodifiable(_tasks);
  }

  /// 获取指定任务的历史记录
  List<TaskExecutionHistory> getTaskHistory(String taskId) {
    return List.unmodifiable(
        _history.where((entry) => entry.taskId == taskId).toList());
  }

  /// 添加新任务
  Future<void> addTask(ScheduledTask task) async {
    _tasks.add(task);
    await _saveTasksToPrefs();
  }

  /// 更新任务
  Future<void> updateTask(ScheduledTask updatedTask) async {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      await _saveTasksToPrefs();
    }
  }

  /// 切换任务启用状态
  Future<void> toggleTaskEnabled(String taskId, bool enabled) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isEnabled: enabled);
      await _saveTasksToPrefs();
    }
  }

  /// 手动执行任务
  Future<void> executeTaskManually(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    if (task.isEnabled) {
      await _executeTask(taskId);
    } else {
      log.LogManager.logWarning('任务 ${task.name} 已禁用，无法手动执行', 'TaskScheduler');
    }
  }

  /// 删除任务
  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
    _history.removeWhere((entry) => entry.taskId == taskId); // 同时删除相关历史记录
    await _saveTasksToPrefs();
    await _saveHistoryToPrefs();
  }

  /// 清理所有任务和历史记录
  Future<void> clearAll() async {
    _tasks.clear();
    _history.clear();
    await _saveTasksToPrefs();
    await _saveHistoryToPrefs();
  }

  /// 停止调度器
  void dispose() {
    _schedulerTimer?.cancel();
    log.LogManager.logInfo('任务调度器已停止', 'TaskScheduler');
  }
}
