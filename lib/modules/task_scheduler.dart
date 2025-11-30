// :? task_scheduler.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : ?
import 'dart:async';
import '../models/task_scheduler.dart';

/// ?class TaskScheduler {
  // 
  static final TaskScheduler _instance = TaskScheduler._internal();
  factory TaskScheduler() => _instance;
  TaskScheduler._internal();
  
  // 
  final List<ScheduledTask> _tasks = [];
  
  // ?  final Map<String, Timer> _taskTimers = {};
  
  // ?  final Map<String, TaskExecutionStatus> _taskStatus = {};
  
  /// 
  Future<void> initialize() async {
    // ?    _tasks.clear();
    _taskTimers.clear();
    _taskStatus.clear();
  }
  
  /// 
  Future<void> addTask(ScheduledTask task) async {
    _tasks.add(task);
    if (task.enabled) {
      await scheduleTask(task);
    }
  }
  
  /// 
  Future<void> updateTask(ScheduledTask task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      // 
      await unscheduleTask(_tasks[index]);
      
      // 
      _tasks[index] = task;
      
      // ?      if (task.enabled) {
        await scheduleTask(task);
      }
    }
  }
  
  /// 
  Future<void> deleteTask(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('?));
    await unscheduleTask(task);
    _tasks.removeWhere((t) => t.id == taskId);
    _taskStatus.remove(taskId);
  }
  
  /// ?  List<ScheduledTask> getAllTasks() {
    return List.from(_tasks);
  }
  
  /// 
  ScheduledTask getTask(String taskId) {
    return _tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('?));
  }
  
  /// 
  Future<void> enableTask(String taskId) async {
    final task = getTask(taskId);
    final updatedTask = ScheduledTask(
      id: task.id,
      name: task.name,
      description: task.description,
      enabled: true,
      schedule: task.schedule,
      triggers: task.triggers,
      dependencies: task.dependencies,
      action: task.action,
      arguments: task.arguments,
      workingDirectory: task.workingDirectory,
      userAccount: task.userAccount,
      hidden: task.hidden,
      tags: task.tags,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
      lastExecutionResult: task.lastExecutionResult,
    );
    await updateTask(updatedTask);
  }
  
  /// 
  Future<void> disableTask(String taskId) async {
    final task = getTask(taskId);
    final updatedTask = ScheduledTask(
      id: task.id,
      name: task.name,
      description: task.description,
      enabled: false,
      schedule: task.schedule,
      triggers: task.triggers,
      dependencies: task.dependencies,
      action: task.action,
      arguments: task.arguments,
      workingDirectory: task.workingDirectory,
      userAccount: task.userAccount,
      hidden: task.hidden,
      tags: task.tags,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
      lastExecutionResult: task.lastExecutionResult,
    );
    await updateTask(updatedTask);
  }
  
  /// 
  Future<TaskExecutionResult> executeTaskImmediately(String taskId) async {
    final task = getTask(taskId);
    return await _executeTask(task);
  }
  
  /// 
  Future<void> scheduleTask(ScheduledTask task) async {
    // 
    final nextExecutionTime = _calculateNextExecutionTime(task.schedule);
    if (nextExecutionTime == null) {
      return;
    }
    
    // 
    final delay = nextExecutionTime.difference(DateTime.now());
    if (delay.isNegative) {
      return;
    }
    
    // ?    final timer = Timer(delay, () async {
      await _executeTask(task);
      // ?      if (task.enabled && task.schedule.type != TaskScheduleType.once) {
        await scheduleTask(task);
      }
    });
    
    _taskTimers[task.id] = timer;
  }
  
  /// 
  Future<void> unscheduleTask(ScheduledTask task) async {
    final timer = _taskTimers.remove(task.id);
    timer?.cancel();
  }
  
  /// 
  DateTime? _calculateNextExecutionTime(TaskSchedule schedule) {
    final now = DateTime.now();
    
    switch (schedule.type) {
      case TaskScheduleType.daily:
        // 
        final nextExecution = DateTime(now.year, now.month, now.day, schedule.time.hour, schedule.time.minute);
        if (nextExecution.isBefore(now)) {
          return nextExecution.add(const Duration(days: 1));
        }
        return nextExecution;
        
      case TaskScheduleType.weekly:
        // 
        if (schedule.days.isEmpty) {
          return null;
        }
        
        // 
        int daysUntilNext = 7;
        for (final day in schedule.days) {
          final dayIndex = day.index;
          final nowDayIndex = now.weekday - 1; // ?-6
          
          int daysUntil = dayIndex - nowDayIndex;
          if (daysUntil <= 0) {
            daysUntil += 7;
          }
          
          if (daysUntil < daysUntilNext) {
            daysUntilNext = daysUntil;
          }
        }
        
        final nextExecution = DateTime(now.year, now.month, now.day, schedule.time.hour, schedule.time.minute)
            .add(Duration(days: daysUntilNext));
        return nextExecution;
        
      case TaskScheduleType.monthly:
        // 
        final nextExecution = DateTime(now.year, now.month, schedule.monthDay, schedule.time.hour, schedule.time.minute);
        if (nextExecution.isBefore(now)) {
          // ?          if (now.month == 12) {
            return DateTime(now.year + 1, 1, schedule.monthDay, schedule.time.hour, schedule.time.minute);
          } else {
            return DateTime(now.year, now.month + 1, schedule.monthDay, schedule.time.hour, schedule.time.minute);
          }
        }
        return nextExecution;
        
      case TaskScheduleType.once:
        // ?        final executionTime = DateTime(now.year, now.month, now.day, schedule.time.hour, schedule.time.minute);
        return executionTime.isAfter(now) ? executionTime : null;
        
      case TaskScheduleType.onLogon:
        // ?        return null;
        
      case TaskScheduleType.onStartup:
        // ?        return null;
    }
  }
  
  /// 
  Future<TaskExecutionResult> _executeTask(ScheduledTask task) async {
    final executionId = '${task.id}_${DateTime.now().millisecondsSinceEpoch}';
    
    // 
    final result = TaskExecutionResult(
      id: executionId,
      taskId: task.id,
      startTime: DateTime.now(),
      status: TaskExecutionStatus.running,
    );
    
    // ?    _taskStatus[task.id] = TaskExecutionStatus.running;
    
    try {
      // 
      await Future.delayed(const Duration(seconds: 2));
      
      // 
      final completedResult = TaskExecutionResult(
        id: executionId,
        taskId: task.id,
        startTime: result.startTime,
        endTime: DateTime.now(),
        status: TaskExecutionStatus.completed,
        resultMessage: '',
        exitCode: 0,
      );
      
      // ?      _taskStatus[task.id] = TaskExecutionStatus.completed;
      
      return completedResult;
    } catch (e) {
      // 
      final failedResult = TaskExecutionResult(
        id: executionId,
        taskId: task.id,
        startTime: result.startTime,
        endTime: DateTime.now(),
        status: TaskExecutionStatus.failed,
        resultMessage: ': $e',
        exitCode: 1,
      );
      
      // ?      _taskStatus[task.id] = TaskExecutionStatus.failed;
      
      return failedResult;
    }
  }
  
  /// ?  TaskExecutionStatus? getTaskStatus(String taskId) {
    return _taskStatus[taskId];
  }
  
  /// ?  Future<void> close() async {
    // 
    for (final timer in _taskTimers.values) {
      timer.cancel();
    }
    _taskTimers.clear();
    _tasks.clear();
    _taskStatus.clear();
  }
}


