// lib/models/task_models.dart v1.6.3
// 任务实体与执行上下文模型（从 task_scheduler.dart 抽离）。
import 'task_scheduler_core.dart';

/// 计划任务类型
class ScheduledTask {
  final String id; // 任务 ID
  final String name; // 任务名称
  final String description; // 任务描述
  final bool enabled; // 是否启用
  final TaskSchedule schedule; // 任务计划
  final List<TaskTrigger> triggers; // 任务触发器
  final List<TaskDependency> dependencies; // 任务依赖
  final String action; // 执行操作
  final String? arguments; // 操作参数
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
              time: DateTime(2000, 1, 1, 0, 0),
            ),
      triggers: json['triggers'] != null
          ? (json['triggers'] as List).map((trigger) => TaskTrigger.fromJson(trigger)).toList()
          : [],
      dependencies: json['dependencies'] != null
          ? (json['dependencies'] as List).map((dep) => TaskDependency.fromJson(dep)).toList()
          : [],
      action: json['action'] ?? '',
      arguments: json['arguments'],
      workingDirectory: json['workingDirectory'],
      userAccount: json['userAccount'],
      hidden: json['hidden'] ?? false,
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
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

/// 任务执行日志类型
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
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : DateTime.now(),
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

/// 任务分类类型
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

/// 任务执行上下文类型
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
      startTime: json['startTime'] != null ? DateTime.parse(json['startTime']) : DateTime.now(),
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
