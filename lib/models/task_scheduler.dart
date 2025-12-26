// 文件名: task_scheduler.dart
// 版本: 1.0.8
// 更新日期: 2025-12-19
// 作者: Sut
// 描述: 任务调度器模型
import 'package:flutter/material.dart'; // TimeOfDay

/// 任务调度类型枚举
enum TaskScheduleType {
  daily, // 每天
  weekly, // 每周
  monthly, // 每月
  once, // 一次
  onLogon, // 登录时
  onStartup, // 启动时
}

/// 任务执行日枚举
enum TaskDay {
  monday, // 星期一
  tuesday, // 星期二
  wednesday, // 星期三
  thursday, // 星期四
  friday, // 星期五
  saturday, // 星期六
  sunday, // 星期日
}

/// 任务调度模型
class TaskSchedule {
  final TaskScheduleType type; // 调度类型
  final List<TaskDay> days; // 每周执行的日期
  final TimeOfDay time; // 执行时间
  final int monthDay; // 每月执行的日期
  final bool runAsAdministrator; // 是否以管理员身份运行
  final String? executionWindow; // 执行窗口
  final String? repeatInterval; // 重复间隔
  final String? stopAfterDuration; // 停止持续时间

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

  /// 从JSON构建 TaskSchedule 对象
  factory TaskSchedule.fromJson(Map<String, dynamic> json) {
    return TaskSchedule(
      type: json['type'] != null
          ? TaskScheduleType.values.byName(json['type'])
          : TaskScheduleType.daily,
      days: json['days'] != null
          ? (json['days'] as List)
              .map((day) => TaskDay.values.byName(day))
              .toList()
          : [],
      time: json['time'] != null
          ? TimeOfDay(
              hour: json['time']['hour'] ?? 0,
              minute: json['time']['minute'] ?? 0,
            )
          : TimeOfDay(hour: 0, minute: 0),
      monthDay: json['monthDay'] ?? 1,
      runAsAdministrator: json['runAsAdministrator'] ?? false,
      executionWindow: json['executionWindow'],
      repeatInterval: json['repeatInterval'],
      stopAfterDuration: json['stopAfterDuration'],
    );
  }

  /// 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'days': days.map((day) => day.name).toList(),
      'time': {
        'hour': time.hour,
        'minute': time.minute,
      },
      'monthDay': monthDay,
      'runAsAdministrator': runAsAdministrator,
      'executionWindow': executionWindow,
      'repeatInterval': repeatInterval,
      'stopAfterDuration': stopAfterDuration,
    };
  }
}

/// 任务执行状态枚举
enum TaskExecutionStatus {
  pending, // 待执行
  running, // 运行中
  completed, // 已完成
  failed, // 失败
  canceled, // 已取消
  skipped, // 已跳过
}

/// 任务执行结果模型
class TaskExecutionResult {
  final String id; // 结果 ID
  final String taskId; // 任务 ID
  final DateTime startTime; // 开始时间
  final DateTime? endTime; // 结束时间
  final TaskExecutionStatus status; // 执行状态
  final String? resultMessage; // 结果消息
  final int? exitCode; // 退出码
  final String? logPath; // 日志路径
  final Map<String, dynamic>? metrics; // 指标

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

  /// 从JSON构建 TaskExecutionResult 对象
  factory TaskExecutionResult.fromJson(Map<String, dynamic> json) {
    return TaskExecutionResult(
      id: json['id'] ?? '',
      taskId: json['taskId'] ?? '',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      status: json['status'] != null
          ? TaskExecutionStatus.values.byName(json['status'])
          : TaskExecutionStatus.pending,
      resultMessage: json['resultMessage'],
      exitCode: json['exitCode'],
      logPath: json['logPath'],
      metrics: json['metrics'],
    );
  }

  /// 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'status': status.name,
      'resultMessage': resultMessage,
      'exitCode': exitCode,
      'logPath': logPath,
      'metrics': metrics,
    };
  }
}

/// 任务依赖模型
class TaskDependency {
  final String taskId; // 依赖任务 ID
  final bool waitForCompletion; // 是否等待完成
  final bool continueOnFailure; // 失败时是否继续

  TaskDependency({
    required this.taskId,
    this.waitForCompletion = true,
    this.continueOnFailure = false,
  });

  /// 从JSON构建 TaskDependency 对象
  factory TaskDependency.fromJson(Map<String, dynamic> json) {
    return TaskDependency(
      taskId: json['taskId'] ?? '',
      waitForCompletion: json['waitForCompletion'] ?? true,
      continueOnFailure: json['continueOnFailure'] ?? false,
    );
  }

  /// 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'taskId': taskId,
      'waitForCompletion': waitForCompletion,
      'continueOnFailure': continueOnFailure,
    };
  }
}

/// 任务触发器模型
class TaskTrigger {
  final String type; // 触发器类型
  final Map<String, dynamic> parameters; // 触发器参数

  TaskTrigger({
    required this.type,
    required this.parameters,
  });

  /// 从JSON构建 TaskTrigger 对象
  factory TaskTrigger.fromJson(Map<String, dynamic> json) {
    return TaskTrigger(
      type: json['type'] ?? '',
      parameters: json['parameters'] ?? {},
    );
  }

  /// 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'parameters': parameters,
    };
  }
}

/// 计划任务模型
class ScheduledTask {
  final String id; // 任务 ID
  final String name; // 任务名称
  final String description; // 任务描述
  final bool enabled; // 是否启用
  final TaskSchedule schedule; // 任务调度
  final List<TaskTrigger> triggers; // 任务触发器
  final List<TaskDependency> dependencies; // 任务依赖
  final String action; // 执行动作
  final String? arguments; // 动作参数
  final String? workingDirectory; // 工作目录
  final String? userAccount; // 用户账户
  final bool hidden; // 是否隐藏
  final List<String> tags; // 任务标签
  final DateTime createdAt; // 创建时间
  final DateTime updatedAt; // 更新时间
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

  /// 从JSON构建 ScheduledTask 对象
  factory ScheduledTask.fromJson(Map<String, dynamic> json) {
    return ScheduledTask(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      enabled: json['enabled'] ?? false,
      schedule: json['schedule'] != null
          ? TaskSchedule.fromJson(json['schedule'])
          : TaskSchedule(
              type: TaskScheduleType.daily,
              time: TimeOfDay(hour: 0, minute: 0)),
      triggers: json['triggers'] != null
          ? (json['triggers'] as List)
              .map((trigger) => TaskTrigger.fromJson(trigger))
              .toList()
          : [],
      dependencies: json['dependencies'] != null
          ? (json['dependencies'] as List)
              .map((dep) => TaskDependency.fromJson(dep))
              .toList()
          : [],
      action: json['action'] ?? '',
      arguments: json['arguments'],
      workingDirectory: json['workingDirectory'],
      userAccount: json['userAccount'],
      hidden: json['hidden'] ?? false,
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      lastExecutionResult: json['lastExecutionResult'] != null
          ? TaskExecutionResult.fromJson(json['lastExecutionResult'])
          : null,
    );
  }

  /// 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'enabled': enabled,
      'schedule': schedule.toJson(),
      'triggers': triggers.map((trigger) => trigger.toJson()).toList(),
      'dependencies': dependencies.map((dep) => dep.toJson()).toList(),
      'action': action,
      'arguments': arguments,
      'workingDirectory': workingDirectory,
      'userAccount': userAccount,
      'hidden': hidden,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastExecutionResult': lastExecutionResult?.toJson(),
    };
  }
}

/// 任务执行日志模型
class TaskExecutionLog {
  final String id; // 日志 ID
  final String taskId; // 任务 ID
  final String executionId; // 执行 ID
  final DateTime timestamp; // 时间戳
  final String level; // 日志级别
  final String message; // 日志消息
  final String? details; // 日志详情

  TaskExecutionLog({
    required this.id,
    required this.taskId,
    required this.executionId,
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });

  /// 从JSON构建 TaskExecutionLog 对象
  factory TaskExecutionLog.fromJson(Map<String, dynamic> json) {
    return TaskExecutionLog(
      id: json['id'] ?? '',
      taskId: json['taskId'] ?? '',
      executionId: json['executionId'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      level: json['level'] ?? 'info',
      message: json['message'] ?? '',
      details: json['details'],
    );
  }

  /// 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'executionId': executionId,
      'timestamp': timestamp.toIso8601String(),
      'level': level,
      'message': message,
      'details': details,
    };
  }
}

/// 任务分类模型
class TaskCategory {
  final String id; // 分类 ID
  final String name; // 分类名称
  final String description; // 分类描述
  final String icon; // 分类图标
  final int taskCount; // 任务数量

  TaskCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.taskCount = 0,
  });

  /// 从JSON构建 TaskCategory 对象
  factory TaskCategory.fromJson(Map<String, dynamic> json) {
    return TaskCategory(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '',
      taskCount: json['taskCount'] ?? 0,
    );
  }

  /// 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'taskCount': taskCount,
    };
  }
}

/// 任务优先级枚举
enum TaskPriority {
  low, // 低优先级
  normal, // 正常优先级
  high, // 高优先级
  critical, // 紧急优先级
}

/// 任务执行上下文模型
class TaskExecutionContext {
  final String executionId; // 执行 ID
  final String taskId; // 任务 ID
  final DateTime startTime; // 开始时间
  final Map<String, dynamic> environment; // 环境变量
  final Map<String, dynamic> parameters; // 执行参数
  final String workingDirectory; // 工作目录

  TaskExecutionContext({
    required this.executionId,
    required this.taskId,
    required this.startTime,
    this.environment = const {},
    this.parameters = const {},
    required this.workingDirectory,
  });

  /// 从JSON构建 TaskExecutionContext 对象
  factory TaskExecutionContext.fromJson(Map<String, dynamic> json) {
    return TaskExecutionContext(
      executionId: json['executionId'] ?? '',
      taskId: json['taskId'] ?? '',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      environment: Map<String, dynamic>.from(json['environment'] ?? {}),
      parameters: Map<String, dynamic>.from(json['parameters'] ?? {}),
      workingDirectory: json['workingDirectory'] ?? '',
    );
  }

  /// 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'executionId': executionId,
      'taskId': taskId,
      'startTime': startTime.toIso8601String(),
      'environment': environment,
      'parameters': parameters,
      'workingDirectory': workingDirectory,
    };
  }
}
