// lib/models/task_scheduler_core.dart v1.6.3
// 任务计划核心枚举与基础模型（从 task_scheduler.dart 抽离）。
/// 任务计划类型枚举
enum TaskScheduleType {
  daily, // 每天
  weekly, // 每周
  monthly, // 每月
  once, // 一次
  onLogon, // 登录时
  onStartup, // 启动时
}

/// 任务执行日期枚举
enum TaskDay {
  monday, // 星期一
  tuesday, // 星期二
  wednesday, // 星期三
  thursday, // 星期四
  friday, // 星期五
  saturday, // 星期六
  sunday, // 星期日
}

/// 任务计划类型
class TaskSchedule {
  final TaskScheduleType type; // 计划类型
  final List<TaskDay> days; // 每周执行的日期
  final DateTime time; // 执行时间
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
          ? (json['days'] as List).map((day) => TaskDay.values.byName(day)).toList()
          : [],
      time: json['time'] != null
          ? DateTime(
              2000,
              1,
              1, // 使用固定日期，只关注时间部分
              json['time']['hour'] ?? 0,
              json['time']['minute'] ?? 0,
            )
          : DateTime(2000, 1, 1, 0, 0), // 默认时间：00:00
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
      'time': {'hour': time.hour, 'minute': time.minute},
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
  running, // 执行中
  completed, // 已完成
  failed, // 失败
  canceled, // 已取消
  skipped, // 已跳过
}

/// 任务执行结果类型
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

/// 任务依赖类型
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

/// 任务触发器类型
class TaskTrigger {
  final String type; // 触发器类型
  final Map<String, dynamic> parameters; // 触发器参数

  TaskTrigger({required this.type, required this.parameters});

  /// 从JSON构建 TaskTrigger 对象
  factory TaskTrigger.fromJson(Map<String, dynamic> json) {
    return TaskTrigger(
      type: json['type'] ?? '',
      parameters: json['parameters'] ?? {},
    );
  }

  /// 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {'type': type, 'parameters': parameters};
  }
}
