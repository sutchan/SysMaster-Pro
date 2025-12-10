/// 文件名: maintenance_task.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-03

/// 作者: Sut

/// 描述: 维护任务相关数据模型

import 'dart:core';

/// 维护任务模型

class MaintenanceTask {

  /// 任务ID

  final String id;

  /// 任务名称

  final String name;

  /// 任务描述

  final String description;

  /// 任务类型

  final TaskType type;

  /// 任务执行参数

  final Map<String, dynamic> parameters;

  /// 任务调度规则

  final TaskSchedule schedule;

  /// 任务优先级

  final TaskPriority priority;

  /// 任务状态

  final TaskStatus status;

  /// 依赖的任务ID列表

  final List<String> dependencies;

  /// 创建时间

  final DateTime createdAt;

  /// 最后更新时间

  final DateTime updatedAt;

  /// 最后执行时间

  final DateTime? lastExecutedAt;

  /// 执行次数

  final int executionCount;

  /// 成功执行次数

  final int successCount;

  /// 失败执行次数

  final int failureCount;

  MaintenanceTask({

    required this.id,

    required this.name,

    required this.description,

    required this.type,

    required this.parameters,

    required this.schedule,

    required this.priority,

    required this.status,

    required this.dependencies,

    required this.createdAt,

    required this.updatedAt,

    this.lastExecutedAt,

    this.executionCount = 0,

    this.successCount = 0,

    this.failureCount = 0,

  });

}

/// 任务创建请求

class TaskCreateRequest {

  /// 任务名称

  final String name;

  /// 任务描述

  final String description;

  /// 任务类型

  final TaskType type;

  /// 任务执行参数

  final Map<String, dynamic> parameters;

  /// 任务调度规则

  final TaskSchedule schedule;

  /// 任务优先级

  final TaskPriority priority;

  /// 依赖的任务ID列表

  final List<String> dependencies;

  TaskCreateRequest({

    required this.name,

    required this.description,

    required this.type,

    required this.parameters,

    required this.schedule,

    required this.priority,

    this.dependencies = const [],

  });

}

/// 任务更新请求

class TaskUpdateRequest {

  /// 任务名称

  final String? name;

  /// 任务描述

  final String? description;

  /// 任务执行参数

  final Map<String, dynamic>? parameters;

  /// 任务调度规则

  final TaskSchedule? schedule;

  /// 任务优先级

  final TaskPriority? priority;

  /// 任务状态

  final TaskStatus? status;

  /// 依赖的任务ID列表

  final List<String>? dependencies;

  TaskUpdateRequest({

    this.name,

    this.description,

    this.parameters,

    this.schedule,

    this.priority,

    this.status,

    this.dependencies,

  });

}

/// 任务筛选条件

class TaskFilter {

  /// 任务类型

  final TaskType? type;

  /// 任务状态

  final TaskStatus? status;

  /// 任务优先级

  final TaskPriority? priority;

  /// 关键词搜索

  final String? keyword;

  /// 开始创建时间

  final DateTime? createdAtFrom;

  /// 结束创建时间

  final DateTime? createdAtTo;

  TaskFilter({

    this.type,

    this.status,

    this.priority,

    this.keyword,

    this.createdAtFrom,

    this.createdAtTo,

  });

}

/// 任务执行结果

class TaskExecutionResult {

  /// 执行ID

  final String executionId;

  /// 任务ID

  final String taskId;

  /// 执行状态

  final ExecutionStatus status;

  /// 执行开始时间

  final DateTime startTime;

  /// 执行结束时间

  final DateTime endTime;

  /// 执行耗时

  final Duration duration;

  /// 执行结果数据

  final Map<String, dynamic> resultData;

  /// 执行日志

  final List<ExecutionLog> logs;

  /// 错误信息（如果执行失败）

  final String? errorMessage;

  TaskExecutionResult({

    required this.executionId,

    required this.taskId,

    required this.status,

    required this.startTime,

    required this.endTime,

    required this.duration,

    required this.resultData,

    required this.logs,

    this.errorMessage,

  });

}

/// 任务执行历史

class TaskExecutionHistory {

  /// 执行ID

  final String executionId;

  /// 任务ID

  final String taskId;

  /// 任务名称

  final String taskName;

  /// 执行状态

  final ExecutionStatus status;

  /// 执行开始时间

  final DateTime startTime;

  /// 执行结束时间

  final DateTime endTime;

  /// 执行耗时

  final Duration duration;

  /// 执行结果摘要

  final String resultSummary;

  TaskExecutionHistory({

    required this.executionId,

    required this.taskId,

    required this.taskName,

    required this.status,

    required this.startTime,

    required this.endTime,

    required this.duration,

    required this.resultSummary,

  });

}

/// 任务执行日志

class ExecutionLog {

  /// 日志时间

  final DateTime timestamp;

  /// 日志级别

  final LogLevel level;

  /// 日志消息

  final String message;

  /// 日志详情

  final String? details;

  ExecutionLog({

    required this.timestamp,

    required this.level,

    required this.message,

    this.details,

  });

}

/// 任务类型枚举

enum TaskType {

  /// 系统清理任务

  systemCleanup,

  /// 内存优化任务

  memoryOptimization,

  /// 磁盘碎片整理任务

  diskDefragmentation,

  /// 系统更新检查任务

  systemUpdateCheck,

  /// 自定义脚本执行任务

  customScript,

}

/// 任务优先级枚举

enum TaskPriority {

  /// 低优先级

  low,

  /// 正常优先级

  normal,

  /// 高优先级

  high,

  /// 实时优先级

  realtime,

}

/// 任务状态枚举

enum TaskStatus {

  /// 已禁用

  disabled,

  /// 已启用

  enabled,

  /// 已删除

  deleted,

}

/// 执行状态枚举

enum ExecutionStatus {

  /// 执行中

  running,

  /// 执行成功

  succeeded,

  /// 执行失败

  failed,

  /// 已取消

  canceled,

  /// 已超时

  timedOut,

}

/// 日志级别枚举

enum LogLevel {

  /// 调试信息

  debug,

  /// 普通信息

  info,

  /// 警告信息

  warning,

  /// 错误信息

  error,

  /// 致命错误

  critical,

}

/// 任务调度规则抽象类

abstract class TaskSchedule {

  /// 调度类型

  final ScheduleType type;

  /// 调度描述

  final String description;

  TaskSchedule({

    required this.type,

    required this.description,

  });

}

/// 一次性执行调度

class OneTimeSchedule extends TaskSchedule {

  /// 执行时间

  final DateTime executeAt;

  OneTimeSchedule({

    required this.executeAt,

  }) : super(

          type: ScheduleType.oneTime,

          description: '一次性执行: $executeAt',

        );

}

/// 每日执行调度

class DailySchedule extends TaskSchedule {

  /// 执行时间（小时）

  final int hour;

  /// 执行时间（分钟）

  final int minute;

  /// 执行时间（秒）

  final int second;

  DailySchedule({

    required this.hour,

    required this.minute,

    this.second = 0,

  }) : super(

          type: ScheduleType.daily,

          description: '每日执行: $hour:$minute:$second',

        );

}

/// 每周执行调度

class WeeklySchedule extends TaskSchedule {

  /// 执行星期几（0-6，0表示星期日）

  final List<int> weekdays;

  /// 执行时间（小时）

  final int hour;

  /// 执行时间（分钟）

  final int minute;

  /// 执行时间（秒）

  final int second;

  WeeklySchedule({

    required this.weekdays,

    required this.hour,

    required this.minute,

    this.second = 0,

  }) : super(

          type: ScheduleType.weekly,

          description: '每周执行: ${weekdays.join(', ')} $hour:$minute:$second',

        );

}

/// 每月执行调度

class MonthlySchedule extends TaskSchedule {

  /// 执行日期（1-31）

  final List<int> days;

  /// 执行时间（小时）

  final int hour;

  /// 执行时间（分钟）

  final int minute;

  /// 执行时间（秒）

  final int second;

  MonthlySchedule({

    required this.days,

    required this.hour,

    required this.minute,

    this.second = 0,

  }) : super(

          type: ScheduleType.monthly,

          description: '每月执行: ${days.join(', ')} $hour:$minute:$second',

        );

}

/// 自定义间隔执行调度

class IntervalSchedule extends TaskSchedule {

  /// 执行间隔（毫秒）

  final int intervalMs;

  /// 开始执行时间

  final DateTime? startTime;

  /// 结束执行时间

  final DateTime? endTime;

  IntervalSchedule({

    required this.intervalMs,

    this.startTime,

    this.endTime,

  }) : super(

          type: ScheduleType.interval,

          description: '间隔执行: ${intervalMs}ms',

        );

}

/// 系统事件触发调度

class SystemEventSchedule extends TaskSchedule {

  /// 触发事件类型

  final SystemEventType eventType;

  /// 事件触发条件

  final Map<String, dynamic>? conditions;

  SystemEventSchedule({

    required this.eventType,

    this.conditions,

  }) : super(

          type: ScheduleType.systemEvent,

          description: '系统事件触发: $eventType',

        );

}

/// 调度类型枚举

enum ScheduleType {

  /// 一次性执行

  oneTime,

  /// 每日执行

  daily,

  /// 每周执行

  weekly,

  /// 每月执行

  monthly,

  /// 自定义间隔执行

  interval,

  /// 系统事件触发

  systemEvent,

}

/// 系统事件类型枚举

enum SystemEventType {

  /// 系统启动时

  systemStartup,

  /// 系统空闲时

  systemIdle,

  /// 磁盘空间不足时

  lowDiskSpace,

  /// 内存使用率过高时

  highMemoryUsage,

  /// 系统更新完成时

  systemUpdateCompleted,

}
