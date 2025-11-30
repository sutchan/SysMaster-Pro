// 文件名: task_scheduler.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 任务调度器模块，用于管理和执行计划任务

import 'dart:async';
import '../models/task_scheduler.dart';

/// 任务调度器
class TaskScheduler {
  // 单例实例
  static final TaskScheduler _instance = TaskScheduler._internal();
  factory TaskScheduler() => _instance;
  TaskScheduler._internal();
  
  // 任务列表
  final List<ScheduledTask> _tasks = [];
  
  // 任务执行计时器
  final Map<String, Timer> _taskTimers = {};
  
  // 任务执行状态
  final Map<String, TaskExecutionStatus> _taskStatus = {};
  
  /// 初始化任务调度器
  Future<void> initialize() async {
    // 初始化任务列表
    _tasks.clear();
    _taskTimers.clear();
    _taskStatus.clear();
  }
  
  /// 添加任务
  Future<void> addTask(ScheduledTask task) async {
    _tasks.add(task);
    if (task.enabled) {
      await scheduleTask(task);
    }
  }
  
  /// 更新任务
  Future<void> updateTask(ScheduledTask task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      // 取消旧任务的调度
      await unscheduleTask(_tasks[index]);
      
      // 更新任务
      _tasks[index] = task;
      
      // 如果任务启用，重新调度
      if (task.enabled) {
        await scheduleTask(task);
      }
    }
  }
  
  /// 删除任务
  Future<void> deleteTask(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('任务不存在'));
    await unscheduleTask(task);
    _tasks.removeWhere((t) => t.id == taskId);
    _taskStatus.remove(taskId);
  }
  
  /// 获取所有任务
  List<ScheduledTask> getAllTasks() {
    return List.from(_tasks);
  }
  
  /// 获取任务
  ScheduledTask getTask(String taskId) {
    return _tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('任务不存在'));
  }
  
  /// 启用任务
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
  
  /// 禁用任务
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
  
  /// 立即执行任务
  Future<TaskExecutionResult> executeTaskImmediately(String taskId) async {
    final task = getTask(taskId);
    return await _executeTask(task);
  }
  
  /// 调度任务
  Future<void> scheduleTask(ScheduledTask task) async {
    // 计算下次执行时间
    final nextExecutionTime = _calculateNextExecutionTime(task.schedule);
    if (nextExecutionTime == null) {
      return;
    }
    
    // 计算延迟时间
    final delay = nextExecutionTime.difference(DateTime.now());
    if (delay.isNegative) {
      return;
    }
    
    // 创建计时器
    final timer = Timer(delay, () async {
      await _executeTask(task);
      // 重新调度任务（如果是重复任务）
      if (task.enabled && task.schedule.type != TaskScheduleType.once) {
        await scheduleTask(task);
      }
    });
    
    _taskTimers[task.id] = timer;
  }
  
  /// 取消任务调度
  Future<void> unscheduleTask(ScheduledTask task) async {
    final timer = _taskTimers.remove(task.id);
    timer?.cancel();
  }
  
  /// 计算下次执行时间
  DateTime? _calculateNextExecutionTime(TaskSchedule schedule) {
    final now = DateTime.now();
    
    switch (schedule.type) {
      case TaskScheduleType.daily:
        // 每天执行
        final nextExecution = DateTime(now.year, now.month, now.day, schedule.time.hour, schedule.time.minute);
        if (nextExecution.isBefore(now)) {
          return nextExecution.add(const Duration(days: 1));
        }
        return nextExecution;
        
      case TaskScheduleType.weekly:
        // 每周执行
        if (schedule.days.isEmpty) {
          return null;
        }
        
        // 找到下一个执行日
        int daysUntilNext = 7;
        for (final day in schedule.days) {
          final dayIndex = day.index;
          final nowDayIndex = now.weekday - 1; // 转换为0-6
          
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
        // 每月执行
        final nextExecution = DateTime(now.year, now.month, schedule.monthDay, schedule.time.hour, schedule.time.minute);
        if (nextExecution.isBefore(now)) {
          // 如果本月的执行日已过，计算下月的执行日
          if (now.month == 12) {
            return DateTime(now.year + 1, 1, schedule.monthDay, schedule.time.hour, schedule.time.minute);
          } else {
            return DateTime(now.year, now.month + 1, schedule.monthDay, schedule.time.hour, schedule.time.minute);
          }
        }
        return nextExecution;
        
      case TaskScheduleType.once:
        // 一次性执行，仅执行一次
        final executionTime = DateTime(now.year, now.month, now.day, schedule.time.hour, schedule.time.minute);
        return executionTime.isAfter(now) ? executionTime : null;
        
      case TaskScheduleType.onLogon:
        // 登录时执行，由系统触发
        return null;
        
      case TaskScheduleType.onStartup:
        // 启动时执行，由系统触发
        return null;
    }
  }
  
  /// 执行任务
  Future<TaskExecutionResult> _executeTask(ScheduledTask task) async {
    final executionId = '${task.id}_${DateTime.now().millisecondsSinceEpoch}';
    
    // 创建执行结果
    final result = TaskExecutionResult(
      id: executionId,
      taskId: task.id,
      startTime: DateTime.now(),
      status: TaskExecutionStatus.running,
    );
    
    // 更新任务状态
    _taskStatus[task.id] = TaskExecutionStatus.running;
    
    try {
      // 模拟执行任务
      await Future.delayed(const Duration(seconds: 2));
      
      // 更新执行结果
      final completedResult = TaskExecutionResult(
        id: executionId,
        taskId: task.id,
        startTime: result.startTime,
        endTime: DateTime.now(),
        status: TaskExecutionStatus.completed,
        resultMessage: '任务执行成功',
        exitCode: 0,
      );
      
      // 更新任务状态
      _taskStatus[task.id] = TaskExecutionStatus.completed;
      
      return completedResult;
    } catch (e) {
      // 更新执行结果（失败）
      final failedResult = TaskExecutionResult(
        id: executionId,
        taskId: task.id,
        startTime: result.startTime,
        endTime: DateTime.now(),
        status: TaskExecutionStatus.failed,
        resultMessage: '任务执行失败: $e',
        exitCode: 1,
      );
      
      // 更新任务状态
      _taskStatus[task.id] = TaskExecutionStatus.failed;
      
      return failedResult;
    }
  }
  
  /// 获取任务执行状态
  TaskExecutionStatus? getTaskStatus(String taskId) {
    return _taskStatus[taskId];
  }
  
  /// 关闭任务调度器
  Future<void> close() async {
    // 取消所有计时器
    for (final timer in _taskTimers.values) {
      timer.cancel();
    }
    _taskTimers.clear();
    _tasks.clear();
    _taskStatus.clear();
  }
}

