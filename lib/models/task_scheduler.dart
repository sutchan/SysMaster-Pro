// ? task_scheduler.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : 

import 'package:flutter/material.dart'; // TimeOfDay

/// 
enum TaskScheduleType {
  daily,      // 
  weekly,     // 
  monthly,    // 
  once,       // ?  onLogon,    // ?  onStartup,  // ?}

/// 
enum TaskDay {
  monday,    // 
  tuesday,   // 
  wednesday, // 
  thursday,  // 
  friday,    // 
  saturday,  // 
  sunday,    // 
}

/// 
class TaskSchedule {
  final TaskScheduleType type;       // 
  final List<TaskDay> days;          // 
  final TimeOfDay time;              // 
  final int monthDay;                // 
  final bool runAsAdministrator;     // 
  final String? executionWindow;     // 
  final String? repeatInterval;      // 
  final String? stopAfterDuration;   // 

  TaskSchedule({
    required this.type,
    this.days = const [],
    required this.time,
    this.monthDay = 1,
    this.runAsAdministrator = false,
    this.executionWindow,
    this.repeatInterval,
    this.stopAfterDuration,
  });
}

/// ?enum TaskExecutionStatus {
  pending,    // 
  running,    // 
  completed,  // 
  failed,     // 
  canceled,   // ?  skipped,    // ?}

/// 
class TaskExecutionResult {
  final String id;                   // ID
  final String taskId;               // ID
  final DateTime startTime;          // ?  final DateTime? endTime;           // 
  final TaskExecutionStatus status;  // ?  final String? resultMessage;       // 
  final int? exitCode;               // 
  final String? logPath;             // 
  final Map<String, dynamic>? metrics; // 

  TaskExecutionResult({
    required this.id,
    required this.taskId,
    required this.startTime,
    this.endTime,
    required this.status,
    this.resultMessage,
    this.exitCode,
    this.logPath,
    this.metrics,
  });
}

/// 
class TaskDependency {
  final String taskId;               // ID
  final bool waitForCompletion;      // 
  final bool continueOnFailure;      // ?
  TaskDependency({
    required this.taskId,
    this.waitForCompletion = true,
    this.continueOnFailure = false,
  });
}

/// 
class TaskTrigger {
  final String type;                 // 
  final Map<String, dynamic> parameters; // 

  TaskTrigger({
    required this.type,
    required this.parameters,
  });
}

/// 
class ScheduledTask {
  final String id;                   // ID
  final String name;                 // 
  final String description;          // 
  final bool enabled;                // 
  final TaskSchedule schedule;       // 
  final List<TaskTrigger> triggers;  // 
  final List<TaskDependency> dependencies; // 
  final String action;               // 
  final String? arguments;           // 
  final String? workingDirectory;    // 
  final String? userAccount;         // 
  final bool hidden;                 // 
  final List<String> tags;           // 
  final DateTime createdAt;          // 
  final DateTime updatedAt;          // 
  final TaskExecutionResult? lastExecutionResult; // 

  ScheduledTask({
    required this.id,
    required this.name,
    required this.description,
    required this.enabled,
    required this.schedule,
    this.triggers = const [],
    this.dependencies = const [],
    required this.action,
    this.arguments,
    this.workingDirectory,
    this.userAccount,
    this.hidden = false,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.lastExecutionResult,
  });
}

/// 
class TaskExecutionLog {
  final String id;                   // ID
  final String taskId;               // ID
  final String executionId;          // ID
  final DateTime timestamp;          // 
  final String level;                // 
  final String message;              // 
  final String? details;             // 

  TaskExecutionLog({
    required this.id,
    required this.taskId,
    required this.executionId,
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });
}

/// 
class TaskCategory {
  final String id;                   // ID
  final String name;                 // 
  final String description;          // 
  final String icon;                 // 
  final int taskCount;               // ?
  TaskCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.taskCount = 0,
  });
}

/// ?enum TaskPriority {
  low,       // 
  normal,    // ?  high,      // 
  critical,  // ?}

/// ?class TaskExecutionContext {
  final String executionId;          // ID
  final String taskId;               // ID
  final DateTime startTime;          // ?  final Map<String, dynamic> environment; // 
  final Map<String, dynamic> parameters; // 
  final String workingDirectory;    // 

  TaskExecutionContext({
    required this.executionId,
    required this.taskId,
    required this.startTime,
    this.environment = const {},
    this.parameters = const {},
    required this.workingDirectory,
  });
}



