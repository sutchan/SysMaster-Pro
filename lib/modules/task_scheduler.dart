/// 文件名: task_scheduler.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-03

/// 作者: Sut

/// 描述: Task scheduler module for SysMaster-Pro

import 'dart:async';

import 'dart:convert';

import 'dart:io';

import 'package:flutter/material.dart'; // TimeOfDay

import '../models/task_scheduler.dart';

import '../modules/log_manager.dart';

/// Task scheduler service class

class TaskScheduler {

  // Singleton pattern implementation

  static final TaskScheduler _instance = TaskScheduler._internal();

  factory TaskScheduler() => _instance;

  TaskScheduler._internal();

  // Log manager instance

  final LogManager _logManager = LogManager();

  // Task storage

  final Map<String, ScheduledTask> _tasks = {};

  // Task execution timers

  final Map<String, Timer> _taskTimers = {};

  // Task execution results

  final Map<String, List<TaskExecutionResult>> _executionResults = {};

  /// Initialize the task scheduler

  Future<void> initialize() async {

    await _logManager.logInfo(

        'Initializing task scheduler...', 'TaskScheduler');

    // Load tasks from storage

    await _loadTasks();

    // Start scheduling tasks

    _startScheduling();

    await _logManager.logInfo(

        'Task scheduler initialized successfully', 'TaskScheduler');

  }

  /// Load tasks from storage

  Future<void> _loadTasks() async {

    try {

      final appDataDir = Platform.environment['APPDATA'] ?? '';

      final tasksFile = File('$appDataDir\\SysMaster-Pro\\data\\tasks.json');

      if (tasksFile.existsSync()) {

        final content = await tasksFile.readAsString();

        final List<dynamic> tasksJson = json.decode(content);

        for (final taskJson in tasksJson) {

          // Convert JSON to ScheduledTask object

          final task = _fromJson(taskJson);

          _tasks[task.id] = task;

        }

        await _logManager.logInfo(

            'Loaded ${_tasks.length} tasks from storage', 'TaskScheduler');

      }

    } catch (e) {

      await _logManager.logError('Failed to load tasks: $e', 'TaskScheduler');

    }

  }

  /// Save tasks to storage

  Future<void> _saveTasks() async {

    try {

      final appDataDir = Platform.environment['APPDATA'] ?? '';

      final dataDir = Directory('$appDataDir\\SysMaster-Pro\\data');

      if (!dataDir.existsSync()) {

        dataDir.createSync(recursive: true);

      }

      final tasksFile = File('$dataDir\\tasks.json');

      final tasksJson = _tasks.values.map((task) => _toJson(task)).toList();

      await tasksFile.writeAsString(json.encode(tasksJson));

      await _logManager.logInfo(

          'Saved ${_tasks.length} tasks to storage', 'TaskScheduler');

    } catch (e) {

      await _logManager.logError('Failed to save tasks: $e', 'TaskScheduler');

    }

  }

  /// Convert ScheduledTask to JSON

  Map<String, dynamic> _toJson(ScheduledTask task) {

    return {

      'id': task.id,

      'name': task.name,

      'description': task.description,

      'enabled': task.enabled,

      'schedule': {

        'type': task.schedule.type.toString().split('.').last,

        'days': task.schedule.days

            .map((day) => day.toString().split('.').last)

            .toList(),

        'time': {

          'hour': task.schedule.time.hour,

          'minute': task.schedule.time.minute,

        },

        'monthDay': task.schedule.monthDay,

        'runAsAdministrator': task.schedule.runAsAdministrator,

        'executionWindow': task.schedule.executionWindow,

        'repeatInterval': task.schedule.repeatInterval,

        'stopAfterDuration': task.schedule.stopAfterDuration,

      },

      'triggers': task.triggers

          .map((trigger) => {

                'type': trigger.type,

                'parameters': trigger.parameters,

              })

          .toList(),

      'dependencies': task.dependencies

          .map((dependency) => {

                'taskId': dependency.taskId,

                'waitForCompletion': dependency.waitForCompletion,

                'continueOnFailure': dependency.continueOnFailure,

              })

          .toList(),

      'action': task.action,

      'arguments': task.arguments,

      'workingDirectory': task.workingDirectory,

      'userAccount': task.userAccount,

      'hidden': task.hidden,

      'tags': task.tags,

      'createdAt': task.createdAt.toIso8601String(),

      'updatedAt': task.updatedAt.toIso8601String(),

      'lastExecutionResult': task.lastExecutionResult != null

          ? {

              'id': task.lastExecutionResult!.id,

              'taskId': task.lastExecutionResult!.taskId,

              'startTime':

                  task.lastExecutionResult!.startTime.toIso8601String(),

              'endTime': task.lastExecutionResult!.endTime?.toIso8601String(),

              'status':

                  task.lastExecutionResult!.status.toString().split('.').last,

              'resultMessage': task.lastExecutionResult!.resultMessage,

              'exitCode': task.lastExecutionResult!.exitCode,

              'logPath': task.lastExecutionResult!.logPath,

              'metrics': task.lastExecutionResult!.metrics,

            }

          : null,

    };

  }

  /// Convert JSON to ScheduledTask

  ScheduledTask _fromJson(Map<String, dynamic> json) {

    return ScheduledTask(

      id: json['id'],

      name: json['name'],

      description: json['description'],

      enabled: json['enabled'],

      schedule: TaskSchedule(

        type: TaskScheduleType.values.firstWhere(

          (e) => e.toString().split('.').last == json['schedule']['type'],

        ),

        days: (json['schedule']['days'] as List<dynamic>)

            .map((day) => TaskDay.values

                .firstWhere((e) => e.toString().split('.').last == day))

            .toList(),

        time: TimeOfDay(

          hour: json['schedule']['time']['hour'],

          minute: json['schedule']['time']['minute'],

        ),

        monthDay: json['schedule']['monthDay'],

        runAsAdministrator: json['schedule']['runAsAdministrator'],

        executionWindow: json['schedule']['executionWindow'],

        repeatInterval: json['schedule']['repeatInterval'],

        stopAfterDuration: json['schedule']['stopAfterDuration'],

      ),

      triggers: (json['triggers'] as List<dynamic>)

          .map((triggerJson) => TaskTrigger(

                type: triggerJson['type'],

                parameters:

                    Map<String, dynamic>.from(triggerJson['parameters']),

              ))

          .toList(),

      dependencies: (json['dependencies'] as List<dynamic>)

          .map((depJson) => TaskDependency(

                taskId: depJson['taskId'],

                waitForCompletion: depJson['waitForCompletion'],

                continueOnFailure: depJson['continueOnFailure'],

              ))

          .toList(),

      action: json['action'],

      arguments: json['arguments'],

      workingDirectory: json['workingDirectory'],

      userAccount: json['userAccount'],

      hidden: json['hidden'],

      tags: List<String>.from(json['tags']),

      createdAt: DateTime.parse(json['createdAt']),

      updatedAt: DateTime.parse(json['updatedAt']),

      lastExecutionResult: json['lastExecutionResult'] != null

          ? TaskExecutionResult(

              id: json['lastExecutionResult']['id'],

              taskId: json['lastExecutionResult']['taskId'],

              startTime:

                  DateTime.parse(json['lastExecutionResult']['startTime']),

              endTime: json['lastExecutionResult']['endTime'] != null

                  ? DateTime.parse(json['lastExecutionResult']['endTime'])

                  : null,

              status: TaskExecutionStatus.values.firstWhere(

                (e) =>

                    e.toString().split('.').last ==

                    json['lastExecutionResult']['status'],

              ),

              resultMessage: json['lastExecutionResult']['resultMessage'],

              exitCode: json['lastExecutionResult']['exitCode'],

              logPath: json['lastExecutionResult']['logPath'],

              metrics: json['lastExecutionResult']['metrics'] != null

                  ? Map<String, dynamic>.from(

                      json['lastExecutionResult']['metrics'])

                  : null,

            )

          : null,

    );

  }

  /// Start scheduling tasks

  void _startScheduling() {

    for (final task in _tasks.values) {

      if (task.enabled) {

        _scheduleTask(task);

      }

    }

  }

  /// Schedule a task for execution

  void _scheduleTask(ScheduledTask task) {

    // Cancel existing timer if any

    if (_taskTimers.containsKey(task.id)) {

      _taskTimers[task.id]?.cancel();

      _taskTimers.remove(task.id);

    }

    // Calculate next execution time

    final nextExecutionTime = _calculateNextExecutionTime(task.schedule);

    if (nextExecutionTime == null) return;

    // Calculate delay

    final delay = nextExecutionTime.difference(DateTime.now());

    if (delay.isNegative) return;

    // Create timer

    final timer = Timer(delay, () async {

      await _executeTask(task);

      // Reschedule if needed

      if (task.enabled) {

        _scheduleTask(task);

      }

    });

    _taskTimers[task.id] = timer;

    _logManager.logInfo(

        'Scheduled task ${task.name} (${task.id}) for $nextExecutionTime',

        'TaskScheduler');

  }

  /// Calculate next execution time for a schedule

  DateTime? _calculateNextExecutionTime(TaskSchedule schedule) {

    final now = DateTime.now();

    switch (schedule.type) {

      case TaskScheduleType.daily:

        // Daily execution at specified time

        var nextTime = DateTime(now.year, now.month, now.day,

            schedule.time.hour, schedule.time.minute);

        if (nextTime.isBefore(now)) {

          nextTime = nextTime.add(const Duration(days: 1));

        }

        return nextTime;

      case TaskScheduleType.weekly:

        // Weekly execution on specified days at specified time

        if (schedule.days.isEmpty) return null;

        // Find next day in the schedule

        int daysToAdd = 0;

        bool found = false;

        while (!found && daysToAdd < 7) {

          final nextDay = now.add(Duration(days: daysToAdd));

          final taskDay = TaskDay.values[nextDay.weekday - 1];

          if (schedule.days.contains(taskDay)) {

            // Check if time is still today and in the future

            final nextTime = DateTime(nextDay.year, nextDay.month, nextDay.day,

                schedule.time.hour, schedule.time.minute);

            if (nextTime.isAfter(now)) {

              return nextTime;

            }

          }

          daysToAdd++;

        }

        // If no day found today, find next week's first matching day

        for (int i = 0; i < 7; i++) {

          final nextDay = now.add(Duration(days: i));

          final taskDay = TaskDay.values[nextDay.weekday - 1];

          if (schedule.days.contains(taskDay)) {

            return DateTime(nextDay.year, nextDay.month, nextDay.day,

                schedule.time.hour, schedule.time.minute);

          }

        }

        return null;

      case TaskScheduleType.monthly:

        // Monthly execution on specified day at specified time

        var nextTime = DateTime(now.year, now.month, schedule.monthDay,

            schedule.time.hour, schedule.time.minute);

        // Check if day exists in current month

        if (nextTime.day != schedule.monthDay) {

          // Day doesn't exist, use last day of month

          nextTime = DateTime(now.year, now.month + 1, 0, schedule.time.hour,

              schedule.time.minute);

        }

        if (nextTime.isBefore(now)) {

          // Next month

          try {

            nextTime = DateTime(now.year, now.month + 1, schedule.monthDay,

                schedule.time.hour, schedule.time.minute);

            if (nextTime.day != schedule.monthDay) {

              nextTime = DateTime(now.year, now.month + 2, 0,

                  schedule.time.hour, schedule.time.minute);

            }

          } catch (e) {

            // Next year

            nextTime = DateTime(now.year + 1, 1, schedule.monthDay,

                schedule.time.hour, schedule.time.minute);

            if (nextTime.day != schedule.monthDay) {

              nextTime = DateTime(

                  now.year + 1, 2, 0, schedule.time.hour, schedule.time.minute);

            }

          }

        }

        return nextTime;

      case TaskScheduleType.once:

        // Execute once at specified time

        final executionTime = DateTime(now.year, now.month, now.day,

            schedule.time.hour, schedule.time.minute);

        return executionTime.isAfter(now) ? executionTime : null;

      case TaskScheduleType.onLogon:

      case TaskScheduleType.onStartup:

        // These are handled by system triggers, not timers

        return null;

    }

  }

  /// Execute a task

  Future<void> _executeTask(ScheduledTask task) async {

    await _logManager.logInfo(

        'Executing task: ${task.name} (${task.id})', 'TaskScheduler');

    // Create execution result

    final executionId = '${task.id}_${DateTime.now().millisecondsSinceEpoch}';

    final result = TaskExecutionResult(

      id: executionId,

      taskId: task.id,

      startTime: DateTime.now(),

      status: TaskExecutionStatus.running,

    );

    // Store result

    _executionResults.putIfAbsent(task.id, () => []).add(result);

    try {

      // Execute the task action

      final processResult = await Process.run(

        task.action,

        task.arguments?.split(' ') ?? [],

        workingDirectory: task.workingDirectory,

        runInShell: true,

      );

      // Update result

      final completedResult = TaskExecutionResult(

        id: executionId,

        taskId: task.id,

        startTime: result.startTime,

        endTime: DateTime.now(),

        status: processResult.exitCode == 0

            ? TaskExecutionStatus.completed

            : TaskExecutionStatus.failed,

        resultMessage: processResult.stdout.toString().trim(),

        exitCode: processResult.exitCode,

      );

      // Update stored result

      final results = _executionResults[task.id]!;

      final index = results.indexWhere((r) => r.id == executionId);

      if (index != -1) {

        results[index] = completedResult;

      }

      // Update task's last execution result

      final updatedTask = ScheduledTask(

        id: task.id,

        name: task.name,

        description: task.description,

        enabled: task.enabled,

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

        lastExecutionResult: completedResult,

      );

      _tasks[task.id] = updatedTask;

      await _saveTasks();

      await _logManager.logInfo(

          'Task executed: ${task.name} (${task.id}) with exit code: ${processResult.exitCode}',

          'TaskScheduler');

    } catch (e) {

      // Update result with error

      final errorResult = TaskExecutionResult(

        id: executionId,

        taskId: task.id,

        startTime: result.startTime,

        endTime: DateTime.now(),

        status: TaskExecutionStatus.failed,

        resultMessage: e.toString(),

      );

      // Update stored result

      final results = _executionResults[task.id]!;

      final index = results.indexWhere((r) => r.id == executionId);

      if (index != -1) {

        results[index] = errorResult;

      }

      // Update task's last execution result

      final updatedTask = ScheduledTask(

        id: task.id,

        name: task.name,

        description: task.description,

        enabled: task.enabled,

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

        lastExecutionResult: errorResult,

      );

      _tasks[task.id] = updatedTask;

      await _saveTasks();

      await _logManager.logError(

          'Failed to execute task: ${task.name} (${task.id}): $e',

          'TaskScheduler');

    }

  }

  /// Add a new task

  Future<void> addTask(ScheduledTask task) async {

    await _logManager.logInfo(

        'Adding task: ${task.name} (${task.id})', 'TaskScheduler');

    // Add task to storage

    _tasks[task.id] = task;

    await _saveTasks();

    // Schedule task if enabled

    if (task.enabled) {

      _scheduleTask(task);

    }

    await _logManager.logInfo(

        'Task added successfully: ${task.name} (${task.id})', 'TaskScheduler');

  }

  /// Update an existing task

  Future<void> updateTask(ScheduledTask task) async {

    await _logManager.logInfo(

        'Updating task: ${task.name} (${task.id})', 'TaskScheduler');

    // Check if task exists

    if (!_tasks.containsKey(task.id)) {

      throw Exception('Task not found: ${task.id}');

    }

    // Update task in storage

    _tasks[task.id] = task;

    await _saveTasks();

    // Reschedule task

    if (task.enabled) {

      _scheduleTask(task);

    } else {

      // Cancel timer if task is disabled

      if (_taskTimers.containsKey(task.id)) {

        _taskTimers[task.id]?.cancel();

        _taskTimers.remove(task.id);

      }

    }

    await _logManager.logInfo(

        'Task updated successfully: ${task.name} (${task.id})',

        'TaskScheduler');

  }

  /// Delete a task

  Future<void> deleteTask(String taskId) async {

    await _logManager.logInfo('Deleting task: $taskId', 'TaskScheduler');

    // Check if task exists

    if (!_tasks.containsKey(taskId)) {

      throw Exception('Task not found: $taskId');

    }

    // Cancel timer if any

    if (_taskTimers.containsKey(taskId)) {

      _taskTimers[taskId]?.cancel();

      _taskTimers.remove(taskId);

    }

    // Remove task from storage

    _tasks.remove(taskId);

    await _saveTasks();

    // Remove execution results

    _executionResults.remove(taskId);

    await _logManager.logInfo(

        'Task deleted successfully: $taskId', 'TaskScheduler');

  }

  /// Get all tasks

  List<ScheduledTask> getAllTasks() {

    return _tasks.values.toList();

  }

  /// Get a task by ID

  ScheduledTask? getTaskById(String taskId) {

    return _tasks[taskId];

  }

  /// Execute a task immediately

  Future<TaskExecutionResult> executeTaskImmediately(String taskId) async {

    await _logManager.logInfo(

        'Executing task immediately: $taskId', 'TaskScheduler');

    // Check if task exists

    final task = _tasks[taskId];

    if (task == null) {

      throw Exception('Task not found: $taskId');

    }

    // Execute task

    await _executeTask(task);

    // Return last execution result

    final results = _executionResults[taskId] ?? [];

    return results.last;

  }

  /// Get task execution results

  List<TaskExecutionResult> getTaskExecutionResults(String taskId) {

    return _executionResults[taskId] ?? [];

  }

  /// Enable a task

  Future<void> enableTask(String taskId) async {

    await _logManager.logInfo('Enabling task: $taskId', 'TaskScheduler');

    // Check if task exists

    final task = _tasks[taskId];

    if (task == null) {

      throw Exception('Task not found: $taskId');

    }

    // Update task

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

    await _logManager.logInfo(

        'Task enabled successfully: $taskId', 'TaskScheduler');

  }

  /// Disable a task

  Future<void> disableTask(String taskId) async {

    await _logManager.logInfo('Disabling task: $taskId', 'TaskScheduler');

    // Check if task exists

    final task = _tasks[taskId];

    if (task == null) {

      throw Exception('Task not found: $taskId');

    }

    // Update task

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

    await _logManager.logInfo(

        'Task disabled successfully: $taskId', 'TaskScheduler');

  }

  /// Close the task scheduler

  Future<void> close() async {

    await _logManager.logInfo('Closing task scheduler...', 'TaskScheduler');

    // Cancel all timers

    for (final timer in _taskTimers.values) {

      timer.cancel();

    }

    _taskTimers.clear();

    await _logManager.logInfo(

        'Task scheduler closed successfully', 'TaskScheduler');

  }

}
