﻿// File: task_scheduler.dart
// Version: 1.0.7
// Date: 2025-11-30
// Author: Sut
// Description: Task scheduler models

import 'package:flutter/material.dart'; // TimeOfDay

/// Task schedule type enumeration
enum TaskScheduleType {
  daily,      // Daily
  weekly,     // Weekly
  monthly,    // Monthly
  once,       // Once
  onLogon,    // On logon
  onStartup,  // On startup
}

/// Task day enumeration
enum TaskDay {
  monday,    // Monday
  tuesday,   // Tuesday
  wednesday, // Wednesday
  thursday,  // Thursday
  friday,    // Friday
  saturday,  // Saturday
  sunday,    // Sunday
}

/// Task schedule model
class TaskSchedule {
  final TaskScheduleType type;       // Schedule type
  final List<TaskDay> days;          // Days for weekly schedule
  final TimeOfDay time;              // Execution time
  final int monthDay;                // Day of month for monthly schedule
  final bool runAsAdministrator;     // Run as administrator
  final String? executionWindow;     // Execution window
  final String? repeatInterval;      // Repeat interval
  final String? stopAfterDuration;   // Stop after duration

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

/// Task execution status enumeration
enum TaskExecutionStatus {
  pending,    // Pending
  running,    // Running
  completed,  // Completed
  failed,     // Failed
  canceled,   // Canceled
  skipped,    // Skipped
}

/// Task execution result model
class TaskExecutionResult {
  final String id;                   // Result ID
  final String taskId;               // Task ID
  final DateTime startTime;          // Start time
  final DateTime? endTime;           // End time
  final TaskExecutionStatus status;  // Execution status
  final String? resultMessage;       // Result message
  final int? exitCode;               // Exit code
  final String? logPath;             // Log path
  final Map<String, dynamic>? metrics; // Metrics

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

/// Task dependency model
class TaskDependency {
  final String taskId;               // Dependency task ID
  final bool waitForCompletion;      // Wait for completion
  final bool continueOnFailure;      // Continue on failure
  TaskDependency({
    required this.taskId,
    this.waitForCompletion = true,
    this.continueOnFailure = false,
  });
}

/// Task trigger model
class TaskTrigger {
  final String type;                 // Trigger type
  final Map<String, dynamic> parameters; // Trigger parameters

  TaskTrigger({
    required this.type,
    required this.parameters,
  });
}

/// Scheduled task model
class ScheduledTask {
  final String id;                   // Task ID
  final String name;                 // Task name
  final String description;          // Task description
  final bool enabled;                // Is enabled
  final TaskSchedule schedule;       // Task schedule
  final List<TaskTrigger> triggers;  // Task triggers
  final List<TaskDependency> dependencies; // Task dependencies
  final String action;               // Action to execute
  final String? arguments;           // Action arguments
  final String? workingDirectory;    // Working directory
  final String? userAccount;         // User account
  final bool hidden;                 // Is hidden
  final List<String> tags;           // Task tags
  final DateTime createdAt;          // Created at
  final DateTime updatedAt;          // Updated at
  final TaskExecutionResult? lastExecutionResult; // Last execution result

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

/// Task execution log model
class TaskExecutionLog {
  final String id;                   // Log ID
  final String taskId;               // Task ID
  final String executionId;          // Execution ID
  final DateTime timestamp;          // Timestamp
  final String level;                // Log level
  final String message;              // Log message
  final String? details;             // Log details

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

/// Task category model
class TaskCategory {
  final String id;                   // Category ID
  final String name;                 // Category name
  final String description;          // Category description
  final String icon;                 // Category icon
  final int taskCount;               // Task count
  TaskCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.taskCount = 0,
  });
}

/// Task priority enumeration
enum TaskPriority {
  low,       // Low priority
  normal,    // Normal priority
  high,      // High priority
  critical,  // Critical priority
}

/// Task execution context model
class TaskExecutionContext {
  final String executionId;          // Execution ID
  final String taskId;               // Task ID
  final DateTime startTime;          // Start time
  final Map<String, dynamic> environment; // Environment variables
  final Map<String, dynamic> parameters; // Execution parameters
  final String workingDirectory;    // Working directory

  TaskExecutionContext({
    required this.executionId,
    required this.taskId,
    required this.startTime,
    this.environment = const {},
    this.parameters = const {},
    required this.workingDirectory,
  });
}
