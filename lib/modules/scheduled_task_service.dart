// lib/modules/scheduled_task_service.dart v1.7.0
import 'package:flutter/foundation.dart' show debugPrint;
import '../models/scheduled_task_models.dart';
import '../utils/custom_error.dart';
import 'scheduled_task_mapper.dart';
import 'scheduled_task_simulation.dart';
import 'scheduled_task_storage.dart';

// 定时任务管理服务
class ScheduledTaskService {
  final List<ScheduledTask> _tasks = [];
  final Map<String, List<TaskExecutionHistory>> _executionHistory = {};
  static const String _storageFile = 'scheduled_tasks.json';
  static const String _historyFile = 'task_execution_history.json';

  Future<List<ScheduledTask>> getTasks() async {
    await _loadFromStorage();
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
    return buildTaskDetail(task, _executionHistory[taskId] ?? []);
  }

  Future<bool> createTask(ScheduledTaskCreateRequest request) async {
    try {
      _tasks.add(_newTask(request));
      await _loadFromStorage();
      await _saveToStorage();
      return true;
    } catch (e) {
      _log('创建任务失败', e);
      return false;
    }
  }
  Future<bool> updateTask(
      String taskId, ScheduledTaskUpdateRequest request) async {
    try {
      await _loadFromStorage();
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;
      _tasks[index] = _copyTask(_tasks[index],
          name: request.name,
          description: request.description,
          triggers: request.triggers,
          actionParameters: request.actionParameters,
          priority: request.priority);
      await _saveToStorage();
      return true;
    } catch (e) {
      _log('更新任务失败', e);
      return false;
    }
  }
  Future<bool> deleteTask(String taskId) async {
    try {
      await _loadFromStorage();
      _tasks.removeWhere((task) => task.id == taskId);
      _executionHistory.remove(taskId);
      await _saveToStorage();
      await saveExecutionHistory(_historyFile, _executionHistory);
      return true;
    } catch (e) {
      _log('删除任务失败', e);
      return false;
    }
  }

  Future<bool> executeTask(String taskId) async {
    try {
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;
      final history = await simulateExecution(taskId);
      await _recordExecution(taskId, history);
      return history.result.success;
    } catch (e) {
      _log('执行任务失败', e);
      return false;
    }
  }

  Future<bool> pauseTask(String taskId) async {
    try {
      await _loadFromStorage();
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;
      _tasks[index] = _copyTask(_tasks[index], status: TaskStatus.paused);
      await _saveToStorage();
      return true;
    } catch (e) {
      _log('暂停任务失败', e);
      return false;
    }
  }

  Future<bool> resumeTask(String taskId) async {
    try {
      await _loadFromStorage();
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;
      if (_tasks[index].status != TaskStatus.paused) return false;
      _tasks[index] = _copyTask(_tasks[index], status: TaskStatus.enabled);
      await _saveToStorage();
      return true;
    } catch (e) {
      _log('恢复任务失败', e);
      return false;
    }
  }

  Future<List<TaskExecutionHistory>> getTaskExecutionHistory(String taskId,
      {int limit = 10}) async {
    await _loadExecutionHistory(taskId);
    return (_executionHistory[taskId] ?? []).take(limit).toList();
  }

  // 根据创建请求生成新任务（默认 disabled 状态）。
  ScheduledTask _newTask(ScheduledTaskCreateRequest request) {
    return ScheduledTask(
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
  }

  // 基于既有任务生成更新副本，仅覆盖传入的可选字段。
  ScheduledTask _copyTask(
    ScheduledTask task, {
    String? name,
    String? description,
    TaskStatus? status,
    List<TriggerConfig>? triggers,
    Map<String, dynamic>? actionParameters,
    int? priority,
  }) {
    return ScheduledTask(
      id: task.id,
      name: name ?? task.name,
      description: description ?? task.description,
      type: task.type,
      status: status ?? task.status,
      triggers: triggers ?? task.triggers,
      actionParameters: actionParameters ?? task.actionParameters,
      priority: priority ?? task.priority,
      isSystemTask: task.isSystemTask,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
      nextRunTime: task.nextRunTime,
    );
  }

  Future<void> _recordExecution(
      String taskId, TaskExecutionHistory history) async {
    await _loadExecutionHistory(taskId);
    _executionHistory[taskId] ??= [];
    _executionHistory[taskId]!.insert(0, history);
    if (_executionHistory[taskId]!.length > 100) {
      _executionHistory[taskId] =
          _executionHistory[taskId]!.take(100).toList();
    }
    await saveExecutionHistory(_historyFile, _executionHistory);

  }

  void _log(String action, Object e) {
    debugPrint('$action: $e');
  }

  Future<void> _loadFromStorage() async {
    final loaded = await loadTasksFromJson(_storageFile);
    _tasks
      ..clear()
      ..addAll(loaded);
  }

  Future<void> _saveToStorage() async {
    await saveTasksToJson(_storageFile, _tasks);
  }

  Future<void> _loadExecutionHistory(String taskId) async {
    _executionHistory[taskId] =
        await loadExecutionHistory(_historyFile, taskId);
  }
}
