// 文件名: maintenance_task.dart
// 版本: 1.0.8
// 更新日期: 2025-12-14
// 作者: Sut
// 描述: 维护任务相关数据类型，包括任务定义、调度规则、执行结果等

import 'dart:core';

// 维护任务类型
class MaintenanceTask {
  // 任务ID
  final String id;
  // 任务名称
  final String name;
  // 任务描述
  final String description;
  // 任务类型
  final TaskType type;
  // 任务执行参数
  final Map<String, dynamic> parameters;
  // 任务调度规则
  final TaskSchedule schedule;
  // 任务优先级
  final TaskPriority priority;
  // 任务状态
  final TaskStatus status;
  // 依赖的任务ID列表
  final List<String> dependencies;
  // 创建时间
  final DateTime createdAt;
  // 最后更新时间
  final DateTime updatedAt;
  // 最后执行时间
  final DateTime? lastExecutedAt;
  // 执行次数
  final int executionCount;
  // 成功执行次数
  final int successCount;
  // 错误执行次数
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

  // 从JSON创建MaintenanceTask实例
  factory MaintenanceTask.fromJson(Map<String, dynamic> json) {
    return MaintenanceTask(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      type: TaskType.values.byName(json['type'] as String),
      parameters: json['parameters'] as Map<String, dynamic>,
      schedule: _parseSchedule(json['schedule'] as Map<String, dynamic>),
      priority: TaskPriority.values.byName(json['priority'] as String),
      status: TaskStatus.values.byName(json['status'] as String),
      dependencies: List<String>.from(json['dependencies'] as List),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      lastExecutedAt: json['lastExecutedAt'] != null
          ? DateTime.parse(json['lastExecutedAt'] as String)
          : null,
      executionCount: json['executionCount'] as int? ?? 0,
      successCount: json['successCount'] as int? ?? 0,
      failureCount: json['failureCount'] as int? ?? 0,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.name,
      'parameters': parameters,
      'schedule': _serializeSchedule(schedule),
      'priority': priority.name,
      'status': status.name,
      'dependencies': dependencies,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastExecutedAt': lastExecutedAt?.toIso8601String(),
      'executionCount': executionCount,
      'successCount': successCount,
      'failureCount': failureCount,
    };
  }
}

// 解析调度规则
TaskSchedule _parseSchedule(Map<String, dynamic> json) {
  final type = ScheduleType.values.byName(json['type'] as String);

  switch (type) {
    case ScheduleType.oneTime:
      return OneTimeSchedule.fromJson(json);
    case ScheduleType.daily:
      return DailySchedule.fromJson(json);
    case ScheduleType.weekly:
      return WeeklySchedule.fromJson(json);
    case ScheduleType.monthly:
      return MonthlySchedule.fromJson(json);
    case ScheduleType.interval:
      return IntervalSchedule.fromJson(json);
    case ScheduleType.systemEvent:
      return SystemEventSchedule.fromJson(json);
  }
}

// 序列化调度规则
Map<String, dynamic> _serializeSchedule(TaskSchedule schedule) {
  if (schedule is OneTimeSchedule) {
    return schedule.toJson();
  } else if (schedule is DailySchedule) {
    return schedule.toJson();
  } else if (schedule is WeeklySchedule) {
    return schedule.toJson();
  } else if (schedule is MonthlySchedule) {
    return schedule.toJson();
  } else if (schedule is IntervalSchedule) {
    return schedule.toJson();
  } else if (schedule is SystemEventSchedule) {
    return schedule.toJson();
  } else {
    throw UnsupportedError(
        'Unsupported schedule type: ${schedule.runtimeType}');
  }
}

// 任务创建请求
class TaskCreateRequest {
  // 任务名称
  final String name;
  // 任务描述
  final String description;
  // 任务类型
  final TaskType type;
  // 任务执行参数
  final Map<String, dynamic> parameters;
  // 任务调度规则
  final TaskSchedule schedule;
  // 任务优先级
  final TaskPriority priority;
  // 依赖的任务ID列表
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

  // 从JSON创建TaskCreateRequest实例
  factory TaskCreateRequest.fromJson(Map<String, dynamic> json) {
    return TaskCreateRequest(
      name: json['name'] as String,
      description: json['description'] as String,
      type: TaskType.values.byName(json['type'] as String),
      parameters: json['parameters'] as Map<String, dynamic>,
      schedule: _parseSchedule(json['schedule'] as Map<String, dynamic>),
      priority: TaskPriority.values.byName(json['priority'] as String),
      dependencies:
          List<String>.from(json['dependencies'] as List? ?? const []),
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'type': type.name,
      'parameters': parameters,
      'schedule': _serializeSchedule(schedule),
      'priority': priority.name,
      'dependencies': dependencies,
    };
  }
}

// 任务更新请求
class TaskUpdateRequest {
  // 任务名称
  final String? name;
  // 任务描述
  final String? description;
  // 任务执行参数
  final Map<String, dynamic>? parameters;
  // 任务调度规则
  final TaskSchedule? schedule;
  // 任务优先级
  final TaskPriority? priority;
  // 任务状态
  final TaskStatus? status;
  // 依赖的任务ID列表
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

  // 从JSON创建TaskUpdateRequest实例
  factory TaskUpdateRequest.fromJson(Map<String, dynamic> json) {
    return TaskUpdateRequest(
      name: json['name'] as String?,
      description: json['description'] as String?,
      parameters: json['parameters'] as Map<String, dynamic>?,
      schedule: json['schedule'] != null
          ? _parseSchedule(json['schedule'] as Map<String, dynamic>)
          : null,
      priority: json['priority'] != null
          ? TaskPriority.values.byName(json['priority'] as String)
          : null,
      status: json['status'] != null
          ? TaskStatus.values.byName(json['status'] as String)
          : null,
      dependencies: json['dependencies'] != null
          ? List<String>.from(json['dependencies'] as List)
          : null,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'parameters': parameters,
      'schedule': schedule != null ? _serializeSchedule(schedule!) : null,
      'priority': priority?.name,
      'status': status?.name,
      'dependencies': dependencies,
    };
  }
}

// 任务过滤条件
class TaskFilter {
  // 任务类型
  final TaskType? type;
  // 任务状态
  final TaskStatus? status;
  // 任务优先级
  final TaskPriority? priority;
  // 关键词搜索
  final String? keyword;
  // 开始创建时间
  final DateTime? createdAtFrom;
  // 结束创建时间
  final DateTime? createdAtTo;

  TaskFilter({
    this.type,
    this.status,
    this.priority,
    this.keyword,
    this.createdAtFrom,
    this.createdAtTo,
  });

  // 从JSON创建TaskFilter实例
  factory TaskFilter.fromJson(Map<String, dynamic> json) {
    return TaskFilter(
      type: json['type'] != null
          ? TaskType.values.byName(json['type'] as String)
          : null,
      status: json['status'] != null
          ? TaskStatus.values.byName(json['status'] as String)
          : null,
      priority: json['priority'] != null
          ? TaskPriority.values.byName(json['priority'] as String)
          : null,
      keyword: json['keyword'] as String?,
      createdAtFrom: json['createdAtFrom'] != null
          ? DateTime.parse(json['createdAtFrom'] as String)
          : null,
      createdAtTo: json['createdAtTo'] != null
          ? DateTime.parse(json['createdAtTo'] as String)
          : null,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'type': type?.name,
      'status': status?.name,
      'priority': priority?.name,
      'keyword': keyword,
      'createdAtFrom': createdAtFrom?.toIso8601String(),
      'createdAtTo': createdAtTo?.toIso8601String(),
    };
  }
}

// 任务执行结果
class TaskExecutionResult {
  // 执行ID
  final String executionId;
  // 任务ID
  final String taskId;
  // 执行状态
  final ExecutionStatus status;
  // 执行开始时间
  final DateTime startTime;
  // 执行结束时间
  final DateTime endTime;
  // 执行耗时
  final Duration duration;
  // 执行结果数据
  final Map<String, dynamic> resultData;
  // 执行日志
  final List<ExecutionLog> logs;
  // 错误信息（如果执行失败）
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

  // 从JSON创建TaskExecutionResult实例
  factory TaskExecutionResult.fromJson(Map<String, dynamic> json) {
    return TaskExecutionResult(
      executionId: json['executionId'] as String,
      taskId: json['taskId'] as String,
      status: ExecutionStatus.values.byName(json['status'] as String),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      duration: Duration(milliseconds: json['durationMs'] as int),
      resultData: json['resultData'] as Map<String, dynamic>,
      logs: (json['logs'] as List)
          .map((log) => ExecutionLog.fromJson(log as Map<String, dynamic>))
          .toList(),
      errorMessage: json['errorMessage'] as String?,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'executionId': executionId,
      'taskId': taskId,
      'status': status.name,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'durationMs': duration.inMilliseconds,
      'resultData': resultData,
      'logs': logs.map((log) => log.toJson()).toList(),
      'errorMessage': errorMessage,
    };
  }
}

// 任务执行历史
class TaskExecutionHistory {
  // 执行ID
  final String executionId;
  // 任务ID
  final String taskId;
  // 任务名称
  final String taskName;
  // 执行状态
  final ExecutionStatus status;
  // 执行开始时间
  final DateTime startTime;
  // 执行结束时间
  final DateTime endTime;
  // 执行耗时
  final Duration duration;
  // 执行结果摘要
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

  // 从JSON创建TaskExecutionHistory实例
  factory TaskExecutionHistory.fromJson(Map<String, dynamic> json) {
    return TaskExecutionHistory(
      executionId: json['executionId'] as String,
      taskId: json['taskId'] as String,
      taskName: json['taskName'] as String,
      status: ExecutionStatus.values.byName(json['status'] as String),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      duration: Duration(milliseconds: json['durationMs'] as int),
      resultSummary: json['resultSummary'] as String,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'executionId': executionId,
      'taskId': taskId,
      'taskName': taskName,
      'status': status.name,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'durationMs': duration.inMilliseconds,
      'resultSummary': resultSummary,
    };
  }
}

// 任务执行日志
class ExecutionLog {
  // 日志时间
  final DateTime timestamp;
  // 日志级别
  final LogLevel level;
  // 日志消息
  final String message;
  // 日志详情
  final String? details;

  ExecutionLog({
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });

  // 从JSON创建ExecutionLog实例
  factory ExecutionLog.fromJson(Map<String, dynamic> json) {
    return ExecutionLog(
      timestamp: DateTime.parse(json['timestamp'] as String),
      level: LogLevel.values.byName(json['level'] as String),
      message: json['message'] as String,
      details: json['details'] as String?,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'level': level.name,
      'message': message,
      'details': details,
    };
  }
}

// 任务类型枚举
enum TaskType {
  // 系统清理任务
  systemCleanup,
  // 内存优化任务
  memoryOptimization,
  // 磁盘碎片整理任务
  diskDefragmentation,
  // 系统更新检查任务
  systemUpdateCheck,
  // 自定义脚本执行任务
  customScript,
}

// 任务优先级枚举
enum TaskPriority {
  // 低优先级
  low,
  // 普通优先级
  normal,
  // 高优先级
  high,
  // 实时优先级
  realtime,
}

// 任务状态枚举
enum TaskStatus {
  // 已禁用
  disabled,
  // 已启用
  enabled,
  // 已删除
  deleted,
}

// 执行状态枚举
enum ExecutionStatus {
  // 执行中
  running,
  // 执行成功
  succeeded,
  // 执行失败
  failed,
  // 已取消
  canceled,
  // 已超时
  timedOut,
}

// 日志级别枚举
enum LogLevel {
  // 调试信息
  debug,
  // 日志信息
  info,
  // 警告信息
  warning,
  // 错误信息
  error,
  // 致命错误
  critical,
}

// 任务调度规则抽象类
abstract class TaskSchedule {
  // 调度类型
  final ScheduleType type;
  // 调度描述
  final String description;

  TaskSchedule({
    required this.type,
    required this.description,
  });
}

// 一次性执行调度
class OneTimeSchedule extends TaskSchedule {
  // 执行时间
  final DateTime executeAt;

  OneTimeSchedule({
    required this.executeAt,
  }) : super(
          type: ScheduleType.oneTime,
          description: '一次性执行: $executeAt',
        );

  // 从JSON创建OneTimeSchedule实例
  factory OneTimeSchedule.fromJson(Map<String, dynamic> json) {
    return OneTimeSchedule(
      executeAt: DateTime.parse(json['executeAt'] as String),
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'executeAt': executeAt.toIso8601String(),
    };
  }
}

// 每日执行调度
class DailySchedule extends TaskSchedule {
  // 执行时间（小时）
  final int hour;
  // 执行时间（分钟）
  final int minute;
  // 执行时间（秒）
  final int second;

  DailySchedule({
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.daily,
          description: '每日执行: $hour:$minute:$second',
        );

  // 从JSON创建DailySchedule实例
  factory DailySchedule.fromJson(Map<String, dynamic> json) {
    return DailySchedule(
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      second: json['second'] as int? ?? 0,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'hour': hour,
      'minute': minute,
      'second': second,
    };
  }
}

// 每周执行调度
class WeeklySchedule extends TaskSchedule {
  // 执行星期几（0-6，表示星期日）
  final List<int> weekdays;
  // 执行时间（小时）
  final int hour;
  // 执行时间（分钟）
  final int minute;
  // 执行时间（秒）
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

  // 从JSON创建WeeklySchedule实例
  factory WeeklySchedule.fromJson(Map<String, dynamic> json) {
    return WeeklySchedule(
      weekdays: List<int>.from(json['weekdays'] as List),
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      second: json['second'] as int? ?? 0,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'weekdays': weekdays,
      'hour': hour,
      'minute': minute,
      'second': second,
    };
  }
}

// 每月执行调度
class MonthlySchedule extends TaskSchedule {
  // 执行日期（1-31）
  final List<int> days;
  // 执行时间（小时）
  final int hour;
  // 执行时间（分钟）
  final int minute;
  // 执行时间（秒）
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

  // 从JSON创建MonthlySchedule实例
  factory MonthlySchedule.fromJson(Map<String, dynamic> json) {
    return MonthlySchedule(
      days: List<int>.from(json['days'] as List),
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      second: json['second'] as int? ?? 0,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'days': days,
      'hour': hour,
      'minute': minute,
      'second': second,
    };
  }
}

// 自定义间隔执行调度
class IntervalSchedule extends TaskSchedule {
  // 执行间隔（毫秒）
  final int intervalMs;
  // 开始执行时间
  final DateTime? startTime;
  // 结束执行时间
  final DateTime? endTime;

  IntervalSchedule({
    required this.intervalMs,
    this.startTime,
    this.endTime,
  }) : super(
          type: ScheduleType.interval,
          description: '间隔执行: ${intervalMs}ms',
        );

  // 从JSON创建IntervalSchedule实例
  factory IntervalSchedule.fromJson(Map<String, dynamic> json) {
    return IntervalSchedule(
      intervalMs: json['intervalMs'] as int,
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'] as String)
          : null,
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'intervalMs': intervalMs,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
    };
  }
}

// 系统事件触发调度
class SystemEventSchedule extends TaskSchedule {
  // 触发事件类型
  final SystemEventType eventType;
  // 事件触发条件
  final Map<String, dynamic>? conditions;

  SystemEventSchedule({
    required this.eventType,
    this.conditions,
  }) : super(
          type: ScheduleType.systemEvent,
          description: '系统事件触发: $eventType',
        );

  // 从JSON创建SystemEventSchedule实例
  factory SystemEventSchedule.fromJson(Map<String, dynamic> json) {
    return SystemEventSchedule(
      eventType: SystemEventType.values.byName(json['eventType'] as String),
      conditions: json['conditions'] as Map<String, dynamic>?,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'eventType': eventType.name,
      'conditions': conditions,
    };
  }
}

// 调度类型枚举
enum ScheduleType {
  // 一次性执行
  oneTime,
  // 每日执行
  daily,
  // 每周执行
  weekly,
  // 每月执行
  monthly,
  // 间隔执行
  interval,
  // 系统事件触发
  systemEvent,
}

// 系统事件类型枚举
enum SystemEventType {
  // 系统启动时
  systemStartup,
  // 系统空闲时
  systemIdle,
  // 磁盘空间不足时
  lowDiskSpace,
  // 内存使用率过高时
  highMemoryUsage,
  // 系统更新完成时
  systemUpdateCompleted,
}
