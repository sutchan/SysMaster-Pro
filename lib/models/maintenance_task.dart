// 鏂囦欢鍚? maintenance_task.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-14
// 浣滆€? Sut
// 鎻忚堪: 缁存姢浠诲姟鐩稿叧鏁版嵁绫诲瀷锛屽寘鎷换鍔″畾涔夈€佽皟搴﹁鍒欍€佹墽琛岀粨鏋滅瓑

import 'dart:core';

// 缁存姢浠诲姟绫诲瀷
class MaintenanceTask {
  // 浠诲姟ID
  final String id;
  // 浠诲姟鍚嶇О
  final String name;
  // 浠诲姟鎻忚堪
  final String description;
  // 浠诲姟绫诲瀷
  final TaskType type;
  // 浠诲姟鎵ц鍙傛暟
  final Map<String, dynamic> parameters;
  // 浠诲姟璋冨害瑙勫垯
  final TaskSchedule schedule;
  // 浠诲姟浼樺厛绾?
  final TaskPriority priority;
  // 浠诲姟鐘舵€?
  final TaskStatus status;
  // 渚濊禆鐨勪换鍔D鍒楄〃
  final List<String> dependencies;
  // 鍒涘缓鏃堕棿
  final DateTime createdAt;
  // 鏈€鍚庢洿鏂版椂闂?
  final DateTime updatedAt;
  // 鏈€鍚庢墽琛屾椂闂?
  final DateTime? lastExecutedAt;
  // 鎵ц娆℃暟
  final int executionCount;
  // 鎴愬姛鎵ц娆℃暟
  final int successCount;
  // 閿欒鎵ц娆℃暟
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

  // 浠嶫SON鍒涘缓MaintenanceTask瀹炰緥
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

  // 杞崲涓篔SON鏍煎紡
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

// 瑙ｆ瀽璋冨害瑙勫垯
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

// 搴忓垪鍖栬皟搴﹁鍒?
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

// 浠诲姟鍒涘缓璇锋眰
class TaskCreateRequest {
  // 浠诲姟鍚嶇О
  final String name;
  // 浠诲姟鎻忚堪
  final String description;
  // 浠诲姟绫诲瀷
  final TaskType type;
  // 浠诲姟鎵ц鍙傛暟
  final Map<String, dynamic> parameters;
  // 浠诲姟璋冨害瑙勫垯
  final TaskSchedule schedule;
  // 浠诲姟浼樺厛绾?
  final TaskPriority priority;
  // 渚濊禆鐨勪换鍔D鍒楄〃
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

  // 浠嶫SON鍒涘缓TaskCreateRequest瀹炰緥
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

  // 杞崲涓篔SON鏍煎紡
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

// 浠诲姟鏇存柊璇锋眰
class TaskUpdateRequest {
  // 浠诲姟鍚嶇О
  final String? name;
  // 浠诲姟鎻忚堪
  final String? description;
  // 浠诲姟鎵ц鍙傛暟
  final Map<String, dynamic>? parameters;
  // 浠诲姟璋冨害瑙勫垯
  final TaskSchedule? schedule;
  // 浠诲姟浼樺厛绾?
  final TaskPriority? priority;
  // 浠诲姟鐘舵€?
  final TaskStatus? status;
  // 渚濊禆鐨勪换鍔D鍒楄〃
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

  // 浠嶫SON鍒涘缓TaskUpdateRequest瀹炰緥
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

  // 杞崲涓篔SON鏍煎紡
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

// 浠诲姟杩囨护鏉′欢
class TaskFilter {
  // 浠诲姟绫诲瀷
  final TaskType? type;
  // 浠诲姟鐘舵€?
  final TaskStatus? status;
  // 浠诲姟浼樺厛绾?
  final TaskPriority? priority;
  // 鍏抽敭璇嶆悳绱?
  final String? keyword;
  // 寮€濮嬪垱寤烘椂闂?
  final DateTime? createdAtFrom;
  // 缁撴潫鍒涘缓鏃堕棿
  final DateTime? createdAtTo;

  TaskFilter({
    this.type,
    this.status,
    this.priority,
    this.keyword,
    this.createdAtFrom,
    this.createdAtTo,
  });

  // 浠嶫SON鍒涘缓TaskFilter瀹炰緥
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

  // 杞崲涓篔SON鏍煎紡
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

// 浠诲姟鎵ц缁撴灉
class TaskExecutionResult {
  // 鎵цID
  final String executionId;
  // 浠诲姟ID
  final String taskId;
  // 鎵ц鐘舵€?
  final ExecutionStatus status;
  // 鎵ц寮€濮嬫椂闂?
  final DateTime startTime;
  // 鎵ц缁撴潫鏃堕棿
  final DateTime endTime;
  // 鎵ц鑰楁椂
  final Duration duration;
  // 鎵ц缁撴灉鏁版嵁
  final Map<String, dynamic> resultData;
  // 鎵ц鏃ュ織
  final List<ExecutionLog> logs;
  // 閿欒淇℃伅锛堝鏋滄墽琛屽け璐ワ級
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

  // 浠嶫SON鍒涘缓TaskExecutionResult瀹炰緥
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

  // 杞崲涓篔SON鏍煎紡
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

// 浠诲姟鎵ц鍘嗗彶
class TaskExecutionHistory {
  // 鎵цID
  final String executionId;
  // 浠诲姟ID
  final String taskId;
  // 浠诲姟鍚嶇О
  final String taskName;
  // 鎵ц鐘舵€?
  final ExecutionStatus status;
  // 鎵ц寮€濮嬫椂闂?
  final DateTime startTime;
  // 鎵ц缁撴潫鏃堕棿
  final DateTime endTime;
  // 鎵ц鑰楁椂
  final Duration duration;
  // 鎵ц缁撴灉鎽樿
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

  // 浠嶫SON鍒涘缓TaskExecutionHistory瀹炰緥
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

  // 杞崲涓篔SON鏍煎紡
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

// 浠诲姟鎵ц鏃ュ織
class ExecutionLog {
  // 鏃ュ織鏃堕棿
  final DateTime timestamp;
  // 鏃ュ織绾у埆
  final LogLevel level;
  // 鏃ュ織娑堟伅
  final String message;
  // 鏃ュ織璇︽儏
  final String? details;

  ExecutionLog({
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });

  // 浠嶫SON鍒涘缓ExecutionLog瀹炰緥
  factory ExecutionLog.fromJson(Map<String, dynamic> json) {
    return ExecutionLog(
      timestamp: DateTime.parse(json['timestamp'] as String),
      level: LogLevel.values.byName(json['level'] as String),
      message: json['message'] as String,
      details: json['details'] as String?,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'level': level.name,
      'message': message,
      'details': details,
    };
  }
}

// 浠诲姟绫诲瀷鏋氫妇
enum TaskType {
  // 绯荤粺娓呯悊浠诲姟
  systemCleanup,
  // 鍐呭瓨浼樺寲浠诲姟
  memoryOptimization,
  // 纾佺洏纰庣墖鏁寸悊浠诲姟
  diskDefragmentation,
  // 绯荤粺鏇存柊妫€鏌ヤ换鍔?
  systemUpdateCheck,
  // 鑷畾涔夎剼鏈墽琛屼换鍔?
  customScript,
}

// 浠诲姟浼樺厛绾ф灇涓?
enum TaskPriority {
  // 浣庝紭鍏堢骇
  low,
  // 鏅€氫紭鍏堢骇
  normal,
  // 楂樹紭鍏堢骇
  high,
  // 瀹炴椂浼樺厛绾?
  realtime,
}

// 浠诲姟鐘舵€佹灇涓?
enum TaskStatus {
  // 宸茬鐢?
  disabled,
  // 宸插惎鐢?
  enabled,
  // 宸插垹闄?
  deleted,
}

// 鎵ц鐘舵€佹灇涓?
enum ExecutionStatus {
  // 鎵ц涓?
  running,
  // 鎵ц鎴愬姛
  succeeded,
  // 鎵ц澶辫触
  failed,
  // 宸插彇娑?
  canceled,
  // 宸茶秴鏃?
  timedOut,
}

// 鏃ュ織绾у埆鏋氫妇
enum LogLevel {
  // 璋冭瘯淇℃伅
  debug,
  // 鏃ュ織淇℃伅
  info,
  // 璀﹀憡淇℃伅
  warning,
  // 閿欒淇℃伅
  error,
  // 鑷村懡閿欒
  critical,
}

// 浠诲姟璋冨害瑙勫垯鎶借薄绫?
abstract class TaskSchedule {
  // 璋冨害绫诲瀷
  final ScheduleType type;
  // 璋冨害鎻忚堪
  final String description;

  TaskSchedule({
    required this.type,
    required this.description,
  });
}

// 涓€娆℃€ф墽琛岃皟搴?
class OneTimeSchedule extends TaskSchedule {
  // 鎵ц鏃堕棿
  final DateTime executeAt;

  OneTimeSchedule({
    required this.executeAt,
  }) : super(
          type: ScheduleType.oneTime,
          description: '涓€娆℃€ф墽琛? $executeAt',
        );

  // 浠嶫SON鍒涘缓OneTimeSchedule瀹炰緥
  factory OneTimeSchedule.fromJson(Map<String, dynamic> json) {
    return OneTimeSchedule(
      executeAt: DateTime.parse(json['executeAt'] as String),
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'executeAt': executeAt.toIso8601String(),
    };
  }
}

// 姣忔棩鎵ц璋冨害
class DailySchedule extends TaskSchedule {
  // 鎵ц鏃堕棿锛堝皬鏃讹級
  final int hour;
  // 鎵ц鏃堕棿锛堝垎閽燂級
  final int minute;
  // 鎵ц鏃堕棿锛堢锛?
  final int second;

  DailySchedule({
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.daily,
          description: '姣忔棩鎵ц: $hour:$minute:$second',
        );

  // 浠嶫SON鍒涘缓DailySchedule瀹炰緥
  factory DailySchedule.fromJson(Map<String, dynamic> json) {
    return DailySchedule(
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      second: json['second'] as int? ?? 0,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'hour': hour,
      'minute': minute,
      'second': second,
    };
  }
}

// 姣忓懆鎵ц璋冨害
class WeeklySchedule extends TaskSchedule {
  // 鎵ц鏄熸湡鍑狅紙0-6锛岃〃绀烘槦鏈熸棩锛?
  final List<int> weekdays;
  // 鎵ц鏃堕棿锛堝皬鏃讹級
  final int hour;
  // 鎵ц鏃堕棿锛堝垎閽燂級
  final int minute;
  // 鎵ц鏃堕棿锛堢锛?
  final int second;

  WeeklySchedule({
    required this.weekdays,
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.weekly,
          description: '姣忓懆鎵ц: ${weekdays.join(', ')} $hour:$minute:$second',
        );

  // 浠嶫SON鍒涘缓WeeklySchedule瀹炰緥
  factory WeeklySchedule.fromJson(Map<String, dynamic> json) {
    return WeeklySchedule(
      weekdays: List<int>.from(json['weekdays'] as List),
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      second: json['second'] as int? ?? 0,
    );
  }

  // 杞崲涓篔SON鏍煎紡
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

// 姣忔湀鎵ц璋冨害
class MonthlySchedule extends TaskSchedule {
  // 鎵ц鏃ユ湡锛?-31锛?
  final List<int> days;
  // 鎵ц鏃堕棿锛堝皬鏃讹級
  final int hour;
  // 鎵ц鏃堕棿锛堝垎閽燂級
  final int minute;
  // 鎵ц鏃堕棿锛堢锛?
  final int second;

  MonthlySchedule({
    required this.days,
    required this.hour,
    required this.minute,
    this.second = 0,
  }) : super(
          type: ScheduleType.monthly,
          description: '姣忔湀鎵ц: ${days.join(', ')} $hour:$minute:$second',
        );

  // 浠嶫SON鍒涘缓MonthlySchedule瀹炰緥
  factory MonthlySchedule.fromJson(Map<String, dynamic> json) {
    return MonthlySchedule(
      days: List<int>.from(json['days'] as List),
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      second: json['second'] as int? ?? 0,
    );
  }

  // 杞崲涓篔SON鏍煎紡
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

// 鑷畾涔夐棿闅旀墽琛岃皟搴?
class IntervalSchedule extends TaskSchedule {
  // 鎵ц闂撮殧锛堟绉掞級
  final int intervalMs;
  // 寮€濮嬫墽琛屾椂闂?
  final DateTime? startTime;
  // 缁撴潫鎵ц鏃堕棿
  final DateTime? endTime;

  IntervalSchedule({
    required this.intervalMs,
    this.startTime,
    this.endTime,
  }) : super(
          type: ScheduleType.interval,
          description: '闂撮殧鎵ц: ${intervalMs}ms',
        );

  // 浠嶫SON鍒涘缓IntervalSchedule瀹炰緥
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

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'intervalMs': intervalMs,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
    };
  }
}

// 绯荤粺浜嬩欢瑙﹀彂璋冨害
class SystemEventSchedule extends TaskSchedule {
  // 瑙﹀彂浜嬩欢绫诲瀷
  final SystemEventType eventType;
  // 浜嬩欢瑙﹀彂鏉′欢
  final Map<String, dynamic>? conditions;

  SystemEventSchedule({
    required this.eventType,
    this.conditions,
  }) : super(
          type: ScheduleType.systemEvent,
          description: '绯荤粺浜嬩欢瑙﹀彂: $eventType',
        );

  // 浠嶫SON鍒涘缓SystemEventSchedule瀹炰緥
  factory SystemEventSchedule.fromJson(Map<String, dynamic> json) {
    return SystemEventSchedule(
      eventType: SystemEventType.values.byName(json['eventType'] as String),
      conditions: json['conditions'] as Map<String, dynamic>?,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'eventType': eventType.name,
      'conditions': conditions,
    };
  }
}

// 璋冨害绫诲瀷鏋氫妇
enum ScheduleType {
  // 涓€娆℃€ф墽琛?
  oneTime,
  // 姣忔棩鎵ц
  daily,
  // 姣忓懆鎵ц
  weekly,
  // 姣忔湀鎵ц
  monthly,
  // 闂撮殧鎵ц
  interval,
  // 绯荤粺浜嬩欢瑙﹀彂
  systemEvent,
}

// 绯荤粺浜嬩欢绫诲瀷鏋氫妇
enum SystemEventType {
  // 绯荤粺鍚姩鏃?
  systemStartup,
  // 绯荤粺绌洪棽鏃?
  systemIdle,
  // 纾佺洏绌洪棿涓嶈冻鏃?
  lowDiskSpace,
  // 鍐呭瓨浣跨敤鐜囪繃楂樻椂
  highMemoryUsage,
  // 绯荤粺鏇存柊瀹屾垚鏃?
  systemUpdateCompleted,
}

