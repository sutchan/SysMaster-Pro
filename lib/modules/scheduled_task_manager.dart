// lib/modules/scheduled_task_manager.dart v1.6.7
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show debugPrint;
import '../models/scheduled_task_models.dart';
import '../utils/custom_error.dart';
import '../utils/task_scheduler_utils.dart';

// 定时任务管理服务
class ScheduledTaskService {
  final List<ScheduledTask> _tasks = [];
  final Map<String, List<TaskExecutionHistory>> _executionHistory = {};
  static const String _storageFile = 'scheduled_tasks.json';
  static const String _historyFile = 'task_execution_history.json';

  Future<List<ScheduledTask>> getTasks() async {
    await _loadTasksFromStorage();
    return List<ScheduledTask>.from(_tasks);
  }

  Future<ScheduledTaskDetail> getTaskDetail(String taskId) async {
    final tasks = await getTasks();
    final task = tasks.firstWhere((t) => t.id == taskId,
        orElse: () => throw CustomError(
              type: ErrorType.dataParsing,
              message: '任务未找到',
              location: 'ScheduledTaskManager.getTaskById',
              solution: '请检查任务ID是否正确',
            ));

    await _loadExecutionHistory(taskId);
    final history = _executionHistory[taskId] ?? [];

    final successfulRuns = history.where((h) => h.result.success).length;
    final failedRuns = history.length - successfulRuns;

    return ScheduledTaskDetail(
      id: task.id,
      name: task.name,
      description: task.description,
      type: task.type,
      status: task.status,
      triggers: task.triggers,
      actionParameters: task.actionParameters,
      priority: task.priority,
      isSystemTask: task.isSystemTask,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
      nextRunTime: task.nextRunTime,
      recentHistory: history.take(10).toList(),
      totalRuns: history.length,
      successfulRuns: successfulRuns,
      failedRuns: failedRuns,
      securityLevel: 'Medium',
      requiredPermissions: ['Task Read', 'Task Execute'],
    );
  }

  Future<bool> createTask(ScheduledTaskCreateRequest request) async {
    try {
      final task = ScheduledTask(
        id: 'task_${DateTime.now().millisecondsSinceEpoch}',
        name: request.name,
        description: request.description,
        type: request.type,
        status: TaskStatus.disabled,
        triggers: request.triggers,
        actionParameters: request.actionParameters,
        priority: request.priority,
        isSystemTask: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        nextRunTime: null,
      );

      await _loadTasksFromStorage();
      _tasks.add(task);
      await _saveTasksToStorage();
      return true;
    } catch (e) {
      print('创建任务失败: $e');
      return false;
    }
  }

  Future<bool> updateTask(
      String taskId, ScheduledTaskUpdateRequest request) async {
    try {
      await _loadTasksFromStorage();
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;

      final oldTask = _tasks[index];
      final updatedTask = ScheduledTask(
        id: oldTask.id,
        name: request.name ?? oldTask.name,
        description: request.description ?? oldTask.description,
        type: oldTask.type,
        status: oldTask.status,
        triggers: request.triggers ?? oldTask.triggers,
        actionParameters: request.actionParameters ?? oldTask.actionParameters,
        priority: request.priority ?? oldTask.priority,
        isSystemTask: oldTask.isSystemTask,
        createdAt: oldTask.createdAt,
        updatedAt: DateTime.now(),
        nextRunTime: oldTask.nextRunTime,
      );

      _tasks[index] = updatedTask;
      await _saveTasksToStorage();
      return true;
    } catch (e) {
      print('更新任务失败: $e');
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      await _loadTasksFromStorage();
      _tasks.removeWhere((task) => task.id == taskId);
      _executionHistory.remove(taskId);
      await _saveTasksToStorage();
      await _saveExecutionHistory();
      return true;
    } catch (e) {
      print('删除任务失败: $e');
      return false;
    }
  }

  Future<bool> executeTask(String taskId) async {
    try {
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;

      // final task = _tasks[index];
      final startTime = DateTime.now();

      await Future.delayed(const Duration(milliseconds: 500));

      final success = math.Random().nextBool();
      final result = TaskExecutionResult(
        success: success,
        message: success ? '任务执行成功' : '任务执行失败',
        exitCode: success ? 0 : 1,
        output: success ? '任务已完成' : '执行过程中发生错误',
        startTime: startTime,
        endTime: DateTime.now(),
      );

      final history = TaskExecutionHistory(
        executionId: 'exec_${DateTime.now().millisecondsSinceEpoch}',
        taskId: taskId,
        result: result,
        timestamp: DateTime.now(),
      );

      await _loadExecutionHistory(taskId);
      _executionHistory[taskId] ??= [];
      _executionHistory[taskId]!.insert(0, history);
      if (_executionHistory[taskId]!.length > 100) {
        _executionHistory[taskId] = _executionHistory[taskId]!.take(100).toList();
      }
      await _saveExecutionHistory();

      return success;
    } catch (e) {
      print('执行任务失败: $e');
      return false;
    }
  }

  Future<bool> pauseTask(String taskId) async {
    try {
      await _loadTasksFromStorage();
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;

      final task = _tasks[index];
      _tasks[index] = ScheduledTask(
        id: task.id,
        name: task.name,
        description: task.description,
        type: task.type,
        status: TaskStatus.paused,
        triggers: task.triggers,
        actionParameters: task.actionParameters,
        priority: task.priority,
        isSystemTask: task.isSystemTask,
        createdAt: task.createdAt,
        updatedAt: DateTime.now(),
        nextRunTime: task.nextRunTime,
      );
      await _saveTasksToStorage();
      return true;
    } catch (e) {
      print('暂停任务失败: $e');
      return false;
    }
  }

  Future<bool> resumeTask(String taskId) async {
    try {
      await _loadTasksFromStorage();
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;

      final task = _tasks[index];
      if (task.status != TaskStatus.paused) return false;

      _tasks[index] = ScheduledTask(
        id: task.id,
        name: task.name,
        description: task.description,
        type: task.type,
        status: TaskStatus.enabled,
        triggers: task.triggers,
        actionParameters: task.actionParameters,
        priority: task.priority,
        isSystemTask: task.isSystemTask,
        createdAt: task.createdAt,
        updatedAt: DateTime.now(),
        nextRunTime: task.nextRunTime,
      );
      await _saveTasksToStorage();
      return true;
    } catch (e) {
      print('恢复任务失败: $e');
      return false;
    }
  }

  Future<List<TaskExecutionHistory>> getTaskExecutionHistory(String taskId,
      {int limit = 10}) async {
    await _loadExecutionHistory(taskId);
    return (_executionHistory[taskId] ?? []).take(limit).toList();
  }

  Future<void> _loadTasksFromStorage() async {
    try {
      final file = File(_storageFile);
      if (await file.exists()) {
        final content = await file.readAsString();
        final List<dynamic> jsonList = json.decode(content);
        _tasks.clear();
        for (final jsonItem in jsonList) {
          _tasks.add(ScheduledTask.fromMap(jsonItem as Map<String, dynamic>));
        }
      }
    } catch (e) {
      print('加载任务失败: $e');
    }
  }

  Future<void> _saveTasksToStorage() async {
    try {
      final file = File(_storageFile);
      await file.create(recursive: true);
      final jsonList = _tasks.map((task) => task.toMap()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      print('保存任务失败: $e');
    }
  }

  Future<void> _loadExecutionHistory(String taskId) async {
    try {
      final file = File(_historyFile);
      if (await file.exists()) {
        final content = await file.readAsString();
        final Map<String, dynamic> historyMap = json.decode(content);
        if (historyMap.containsKey(taskId)) {
          final List<dynamic> historyList = historyMap[taskId] as List<dynamic>;
          _executionHistory[taskId] = historyList
              .map((e) => TaskExecutionHistory.fromMap(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      print('加载执行历史失败: $e');
    }
  }

  Future<void> _saveExecutionHistory() async {
    try {
      final file = File(_historyFile);
      await file.create(recursive: true);
      await file.writeAsString(json.encode(_executionHistory));
    } catch (e) {
      print('保存执行历史失败: $e');
    }
  }
}

// 任务调度服务
class TaskSchedulerService {
  bool _isRunning = false;
  Timer? _schedulerTimer;

  Future<List<TriggerType>> getTriggerTypes() async {
    return TriggerType.values;
  }

  // 校验触发配置是否合法
  Future<bool> validateTrigger(TriggerConfig config) async {
    return validateTriggerConfig(config);
  }

  // 计算下一次运行时间（纯函数逻辑见 task_scheduler_utils.dart）
  Future<DateTime?> calculateNextRunTime(TriggerConfig config) async {
    return calculateNextRun(config);
  }

  DateTime _getNextWeeklyRun(
      DateTime now, int targetDayOfWeek, int hour, int minute) {
    final currentDayOfWeek = now.weekday;
    var daysUntilTarget = targetDayOfWeek - currentDayOfWeek;
    if (daysUntilTarget < 0) {
      daysUntilTarget += 7;
    }
    return now
        .add(Duration(days: daysUntilTarget))
        .copyWith(hour: hour, minute: minute, second: 0);
  }

  Future<bool> startScheduler() async {
    if (_isRunning) return true;
    _isRunning = true;
    _schedulerTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkScheduledTasks();
    });
    return true;
  }

  Future<bool> stopScheduler() async {
    _isRunning = false;
    _schedulerTimer?.cancel();
    _schedulerTimer = null;
    return true;
  }

  // 通用的资源释放方法
  Future<void> dispose() async {
    await stopScheduler();
  }

  void _checkScheduledTasks() {
    if (!_isRunning) return;
  }
}

// 任务模板服务
class TaskTemplateService {
  static final TaskTemplateService _instance = TaskTemplateService._internal();
  final List<ScheduledTaskCreateRequest> _customTemplates = [];
  final String _storagePath = 'data/task_templates';

  factory TaskTemplateService() {
    return _instance;
  }

  TaskTemplateService._internal();

  Future<void> initialize() async {
    await _loadTemplatesFromStorage();
  }

  Future<void> _loadTemplatesFromStorage() async {
    try {
      final directory = Directory(_storagePath);
      if (!directory.existsSync()) {
        directory.createSync(recursive: true);
      }
      final templatesFile = File('$_storagePath/templates.json');
      if (templatesFile.existsSync()) {
        final content = await templatesFile.readAsString();
        final jsonList = json.decode(content) as List<dynamic>;
        _customTemplates.clear();
        for (final json in jsonList) {
          _customTemplates.add(
              ScheduledTaskCreateRequest.fromMap(json as Map<String, dynamic>));
        }
      }
    } catch (e) {
      // 模板文件缺失或 JSON 损坏时不应中断启动流程，
      // 但必须留下可诊断的记录，避免静默失败。
      debugPrint('加载自定义任务模板失败，将使用空模板列表: $e');
      _customTemplates.clear();
    }
  }

  Future<void> _saveTemplatesToStorage() async {
    final directory = Directory(_storagePath);
    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    final templatesFile = File('$_storagePath/templates.json');
    final jsonList = _customTemplates.map((t) => t.toMap()).toList();
    await templatesFile.writeAsString(json.encode(jsonList));
  }

  Future<List<ScheduledTaskCreateRequest>> getBuiltinTemplates() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return [
      ScheduledTaskCreateRequest(
        name: '每日系统清理',
        description: '每天凌晨2点自动执行系统清理任务',
        type: TaskType.systemMaintenance,
        triggers: [
          TriggerConfig(
            type: TriggerType.daily,
            parameters: {'hour': 2, 'minute': 0, 'interval': 1},
          )
        ],
        actionParameters: {'task': 'cleanup'},
        priority: 4,
      ),
      ScheduledTaskCreateRequest(
        name: '每周性能优化',
        description: '每周日凌晨1点执行系统性能优化',
        type: TaskType.systemMaintenance,
        triggers: [
          TriggerConfig(
            type: TriggerType.weekly,
            parameters: {'hour': 3, 'minute': 0, 'dayOfWeek': 0},
          )
        ],
        actionParameters: {'task': 'optimize'},
        priority: 3,
      ),
      ScheduledTaskCreateRequest(
        name: '每日健康检查',
        description: '每天早上8点执行系统健康检查',
        type: TaskType.systemMaintenance,
        triggers: [
          TriggerConfig(
            type: TriggerType.daily,
            parameters: {'hour': 8, 'minute': 0, 'interval': 1},
          )
        ],
        actionParameters: {'task': 'health_check'},
        priority: 5,
      ),
    ];
  }

  Future<List<ScheduledTaskCreateRequest>> getCustomTemplates() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return List<ScheduledTaskCreateRequest>.from(_customTemplates);
  }

  Future<bool> createTemplate(
      String name, ScheduledTaskCreateRequest template) async {
    _customTemplates.add(template);
    try {
      await _saveTemplatesToStorage();
      return true;
    } catch (e) {
      // 持久化失败时回滚内存状态，避免内存与磁盘不一致。
      _customTemplates.remove(template);
      debugPrint('创建自定义模板失败: $e');
      return false;
    }
  }

  Future<bool> deleteTemplate(String templateId) async {
    final removed = _customTemplates.where((t) => t.name == templateId).toList();
    if (removed.isEmpty) return false;
    _customTemplates.removeWhere((t) => t.name == templateId);
    try {
      await _saveTemplatesToStorage();
      return true;
    } catch (e) {
      // 持久化失败时恢复被移除的模板。
      _customTemplates.addAll(removed);
      debugPrint('删除自定义模板失败: $e');
      return false;
    }
  }
}
