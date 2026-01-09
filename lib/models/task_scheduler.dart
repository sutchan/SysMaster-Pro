// 鏂囦欢鍚? task_scheduler.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-19
// 浣滆€? Sut
// 鎻忚堪: 浠诲姟璋冨害鍣ㄦā鍨?
import 'package:flutter/material.dart'; // TimeOfDay

/// 浠诲姟璋冨害绫诲瀷鏋氫妇
enum TaskScheduleType {
  daily, // 姣忓ぉ
  weekly, // 姣忓懆
  monthly, // 姣忔湀
  once, // 涓€娆?
  onLogon, // 鐧诲綍鏃?
  onStartup, // 鍚姩鏃?
}

/// 浠诲姟鎵ц鏃ユ灇涓?
enum TaskDay {
  monday, // 鏄熸湡涓€
  tuesday, // 鏄熸湡浜?
  wednesday, // 鏄熸湡涓?
  thursday, // 鏄熸湡鍥?
  friday, // 鏄熸湡浜?
  saturday, // 鏄熸湡鍏?
  sunday, // 鏄熸湡鏃?
}

/// 浠诲姟璋冨害妯″瀷
class TaskSchedule {
  final TaskScheduleType type; // 璋冨害绫诲瀷
  final List<TaskDay> days; // 姣忓懆鎵ц鐨勬棩鏈?
  final TimeOfDay time; // 鎵ц鏃堕棿
  final int monthDay; // 姣忔湀鎵ц鐨勬棩鏈?
  final bool runAsAdministrator; // 鏄惁浠ョ鐞嗗憳韬唤杩愯
  final String? executionWindow; // 鎵ц绐楀彛
  final String? repeatInterval; // 閲嶅闂撮殧
  final String? stopAfterDuration; // 鍋滄鎸佺画鏃堕棿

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

  /// 浠嶫SON鏋勫缓 TaskSchedule 瀵硅薄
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

  /// 杞崲涓篔SON鏍煎紡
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

/// 浠诲姟鎵ц鐘舵€佹灇涓?
enum TaskExecutionStatus {
  pending, // 寰呮墽琛?
  running, // 杩愯涓?
  completed, // 宸插畬鎴?
  failed, // 澶辫触
  canceled, // 宸插彇娑?
  skipped, // 宸茶烦杩?
}

/// 浠诲姟鎵ц缁撴灉妯″瀷
class TaskExecutionResult {
  final String id; // 缁撴灉 ID
  final String taskId; // 浠诲姟 ID
  final DateTime startTime; // 寮€濮嬫椂闂?
  final DateTime? endTime; // 缁撴潫鏃堕棿
  final TaskExecutionStatus status; // 鎵ц鐘舵€?
  final String? resultMessage; // 缁撴灉娑堟伅
  final int? exitCode; // 閫€鍑虹爜
  final String? logPath; // 鏃ュ織璺緞
  final Map<String, dynamic>? metrics; // 鎸囨爣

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

  /// 浠嶫SON鏋勫缓 TaskExecutionResult 瀵硅薄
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

  /// 杞崲涓篔SON鏍煎紡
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

/// 浠诲姟渚濊禆妯″瀷
class TaskDependency {
  final String taskId; // 渚濊禆浠诲姟 ID
  final bool waitForCompletion; // 鏄惁绛夊緟瀹屾垚
  final bool continueOnFailure; // 澶辫触鏃舵槸鍚︾户缁?

  TaskDependency({
    required this.taskId,
    this.waitForCompletion = true,
    this.continueOnFailure = false,
  });

  /// 浠嶫SON鏋勫缓 TaskDependency 瀵硅薄
  factory TaskDependency.fromJson(Map<String, dynamic> json) {
    return TaskDependency(
      taskId: json['taskId'] ?? '',
      waitForCompletion: json['waitForCompletion'] ?? true,
      continueOnFailure: json['continueOnFailure'] ?? false,
    );
  }

  /// 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'taskId': taskId,
      'waitForCompletion': waitForCompletion,
      'continueOnFailure': continueOnFailure,
    };
  }
}

/// 浠诲姟瑙﹀彂鍣ㄦā鍨?
class TaskTrigger {
  final String type; // 瑙﹀彂鍣ㄧ被鍨?
  final Map<String, dynamic> parameters; // 瑙﹀彂鍣ㄥ弬鏁?

  TaskTrigger({
    required this.type,
    required this.parameters,
  });

  /// 浠嶫SON鏋勫缓 TaskTrigger 瀵硅薄
  factory TaskTrigger.fromJson(Map<String, dynamic> json) {
    return TaskTrigger(
      type: json['type'] ?? '',
      parameters: json['parameters'] ?? {},
    );
  }

  /// 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'parameters': parameters,
    };
  }
}

/// 璁″垝浠诲姟妯″瀷
class ScheduledTask {
  final String id; // 浠诲姟 ID
  final String name; // 浠诲姟鍚嶇О
  final String description; // 浠诲姟鎻忚堪
  final bool enabled; // 鏄惁鍚敤
  final TaskSchedule schedule; // 浠诲姟璋冨害
  final List<TaskTrigger> triggers; // 浠诲姟瑙﹀彂鍣?
  final List<TaskDependency> dependencies; // 浠诲姟渚濊禆
  final String action; // 鎵ц鍔ㄤ綔
  final String? arguments; // 鍔ㄤ綔鍙傛暟
  final String? workingDirectory; // 宸ヤ綔鐩綍
  final String? userAccount; // 鐢ㄦ埛璐︽埛
  final bool hidden; // 鏄惁闅愯棌
  final List<String> tags; // 浠诲姟鏍囩
  final DateTime createdAt; // 鍒涘缓鏃堕棿
  final DateTime updatedAt; // 鏇存柊鏃堕棿
  final TaskExecutionResult? lastExecutionResult; // 涓婃鎵ц缁撴灉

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

  /// 浠嶫SON鏋勫缓 ScheduledTask 瀵硅薄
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

  /// 杞崲涓篔SON鏍煎紡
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

/// 浠诲姟鎵ц鏃ュ織妯″瀷
class TaskExecutionLog {
  final String id; // 鏃ュ織 ID
  final String taskId; // 浠诲姟 ID
  final String executionId; // 鎵ц ID
  final DateTime timestamp; // 鏃堕棿鎴?
  final String level; // 鏃ュ織绾у埆
  final String message; // 鏃ュ織娑堟伅
  final String? details; // 鏃ュ織璇︽儏

  TaskExecutionLog({
    required this.id,
    required this.taskId,
    required this.executionId,
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });

  /// 浠嶫SON鏋勫缓 TaskExecutionLog 瀵硅薄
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

  /// 杞崲涓篔SON鏍煎紡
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

/// 浠诲姟鍒嗙被妯″瀷
class TaskCategory {
  final String id; // 鍒嗙被 ID
  final String name; // 鍒嗙被鍚嶇О
  final String description; // 鍒嗙被鎻忚堪
  final String icon; // 鍒嗙被鍥炬爣
  final int taskCount; // 浠诲姟鏁伴噺

  TaskCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.taskCount = 0,
  });

  /// 浠嶫SON鏋勫缓 TaskCategory 瀵硅薄
  factory TaskCategory.fromJson(Map<String, dynamic> json) {
    return TaskCategory(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '',
      taskCount: json['taskCount'] ?? 0,
    );
  }

  /// 杞崲涓篔SON鏍煎紡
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

/// 浠诲姟浼樺厛绾ф灇涓?
enum TaskPriority {
  low, // 浣庝紭鍏堢骇
  normal, // 姝ｅ父浼樺厛绾?
  high, // 楂樹紭鍏堢骇
  critical, // 绱ф€ヤ紭鍏堢骇
}

/// 浠诲姟鎵ц涓婁笅鏂囨ā鍨?
class TaskExecutionContext {
  final String executionId; // 鎵ц ID
  final String taskId; // 浠诲姟 ID
  final DateTime startTime; // 寮€濮嬫椂闂?
  final Map<String, dynamic> environment; // 鐜鍙橀噺
  final Map<String, dynamic> parameters; // 鎵ц鍙傛暟
  final String workingDirectory; // 宸ヤ綔鐩綍

  TaskExecutionContext({
    required this.executionId,
    required this.taskId,
    required this.startTime,
    this.environment = const {},
    this.parameters = const {},
    required this.workingDirectory,
  });

  /// 浠嶫SON鏋勫缓 TaskExecutionContext 瀵硅薄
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

  /// 杞崲涓篔SON鏍煎紡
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

