// 文件名: task_scheduler.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 任务调度相关模型定义

import 'package:flutter/material.dart'; // 导入TimeOfDay

/// 任务调度类型枚举
enum TaskScheduleType {
  daily,      // 每天
  weekly,     // 每周
  monthly,    // 每月
  once,       // 一次性
  onLogon,    // 登录时
  onStartup,  // 启动时
}

/// 任务执行日期枚举
enum TaskDay {
  monday,    // 周一
  tuesday,   // 周二
  wednesday, // 周三
  thursday,  // 周四
  friday,    // 周五
  saturday,  // 周六
  sunday,    // 周日
}

/// 任务调度模型
class TaskSchedule {
  final TaskScheduleType type;       // 调度类型
  final List<TaskDay> days;          // 执行日期（仅适用于每周）
  final TimeOfDay time;              // 执行时间
  final int monthDay;                // 每月执行日期（仅适用于每月）
  final bool runAsAdministrator;     // 是否以管理员身份运行
  final String? executionWindow;     // 执行窗口
  final String? repeatInterval;      // 重复间隔
  final String? stopAfterDuration;   // 执行超时时间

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

/// 任务执行状态枚举
enum TaskExecutionStatus {
  pending,    // 等待执行
  running,    // 正在执行
  completed,  // 执行完成
  failed,     // 执行失败
  canceled,   // 已取消
  skipped,    // 已跳过
}

/// 任务执行结果模型
class TaskExecutionResult {
  final String id;                   // 执行记录ID
  final String taskId;               // 任务ID
  final DateTime startTime;          // 开始时间
  final DateTime? endTime;           // 结束时间
  final TaskExecutionStatus status;  // 执行状态
  final String? resultMessage;       // 结果消息
  final int? exitCode;               // 退出码
  final String? logPath;             // 日志路径
  final Map<String, dynamic>? metrics; // 执行指标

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

/// 任务依赖模型
class TaskDependency {
  final String taskId;               // 依赖任务ID
  final bool waitForCompletion;      // 是否等待依赖任务完成
  final bool continueOnFailure;      // 依赖任务失败时是否继续执行

  TaskDependency({
    required this.taskId,
    this.waitForCompletion = true,
    this.continueOnFailure = false,
  });
}

/// 任务触发条件模型
class TaskTrigger {
  final String type;                 // 触发类型
  final Map<String, dynamic> parameters; // 触发参数

  TaskTrigger({
    required this.type,
    required this.parameters,
  });
}

/// 计划任务模型
class ScheduledTask {
  final String id;                   // 任务ID
  final String name;                 // 任务名称
  final String description;          // 任务描述
  final bool enabled;                // 是否启用
  final TaskSchedule schedule;       // 调度信息
  final List<TaskTrigger> triggers;  // 触发条件
  final List<TaskDependency> dependencies; // 任务依赖
  final String action;               // 执行动作
  final String? arguments;           // 执行参数
  final String? workingDirectory;    // 工作目录
  final String? userAccount;         // 执行账户
  final bool hidden;                 // 是否隐藏执行
  final List<String> tags;           // 任务标签
  final DateTime createdAt;          // 创建时间
  final DateTime updatedAt;          // 更新时间
  final TaskExecutionResult? lastExecutionResult; // 上次执行结果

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

/// 任务执行日志模型
class TaskExecutionLog {
  final String id;                   // 日志ID
  final String taskId;               // 任务ID
  final String executionId;          // 执行记录ID
  final DateTime timestamp;          // 日志时间
  final String level;                // 日志级别
  final String message;              // 日志消息
  final String? details;             // 详细信息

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

/// 任务分类模型
class TaskCategory {
  final String id;                   // 分类ID
  final String name;                 // 分类名称
  final String description;          // 分类描述
  final String icon;                 // 分类图标
  final int taskCount;               // 分类下任务数量

  TaskCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.taskCount = 0,
  });
}

/// 任务优先级枚举
enum TaskPriority {
  low,       // 低优先级
  normal,    // 正常优先级
  high,      // 高优先级
  critical,  // 关键优先级
}

/// 任务执行上下文模型
class TaskExecutionContext {
  final String executionId;          // 执行ID
  final String taskId;               // 任务ID
  final DateTime startTime;          // 开始时间
  final Map<String, dynamic> environment; // 环境变量
  final Map<String, dynamic> parameters; // 执行参数
  final String workingDirectory;    // 工作目录

  TaskExecutionContext({
    required this.executionId,
    required this.taskId,
    required this.startTime,
    this.environment = const {},
    this.parameters = const {},
    required this.workingDirectory,
  });
}


