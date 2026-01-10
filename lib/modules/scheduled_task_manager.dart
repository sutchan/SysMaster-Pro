// 瀹氭椂浠诲姟妯″潡
// 鏂囦欢鐗堟湰: 1.0.14
// 鏇存柊鏃ユ湡: 2025-12-26
// 浣滆€? Sut
// 鍔熻兘: 绠＄悊鍜屾墽琛岀郴缁熷畾鏃朵换鍔?
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import '../utils/custom_error.dart';

// 浠诲姟鐘舵€佹灇涓?
enum TaskStatus {
  enabled,
  disabled,
  running,
  completed,
  failed,
  paused,
}

// 浠诲姟绫诲瀷鏋氫妇
enum TaskType {
  systemMaintenance,
  applicationLaunch,
  scriptExecution,
  fileOperation,
  networkOperation,
}

// 瑙﹀彂绫诲瀷鏋氫妇
enum TriggerType {
  oneTime,
  daily,
  weekly,
  monthly,
  interval,
  systemStartup,
  userLogin,
  fileChange,
  cpuUsage,
  memoryUsage,
  diskSpace,
}

// 瑙﹀彂閰嶇疆妯″瀷
class TriggerConfig {
  final TriggerType type;
  final Map<String, dynamic> parameters;
  TriggerConfig({
    required this.type,
    required this.parameters,
  });
  factory TriggerConfig.fromMap(Map<String, dynamic> map) {
    return TriggerConfig(
      type: TriggerType.values[map['type'] as int],
      parameters: Map<String, dynamic>.from(map['parameters'] as Map),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'type': type.index,
      'parameters': parameters,
    };
  }
}

// 浠诲姟鎵ц缁撴灉妯″瀷
class TaskExecutionResult {
  final bool success;
  final String message;
  final int exitCode;
  final String output;
  final DateTime startTime;
  final DateTime endTime;
  TaskExecutionResult({
    required this.success,
    required this.message,
    required this.exitCode,
    required this.output,
    required this.startTime,
    required this.endTime,
  });
  factory TaskExecutionResult.fromMap(Map<String, dynamic> map) {
    return TaskExecutionResult(
      success: map['success'] as bool,
      message: map['message'] as String,
      exitCode: map['exitCode'] as int,
      output: map['output'] as String,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'message': message,
      'exitCode': exitCode,
      'output': output,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
    };
  }
}

// 浠诲姟鎵ц鍘嗗彶妯″瀷
class TaskExecutionHistory {
  final String executionId;
  final String taskId;
  final TaskExecutionResult result;
  final DateTime timestamp;
  TaskExecutionHistory({
    required this.executionId,
    required this.taskId,
    required this.result,
    required this.timestamp,
  });
  factory TaskExecutionHistory.fromMap(Map<String, dynamic> map) {
    return TaskExecutionHistory(
      executionId: map['executionId'] as String,
      taskId: map['taskId'] as String,
      result:
          TaskExecutionResult.fromMap(map['result'] as Map<String, dynamic>),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'executionId': executionId,
      'taskId': taskId,
      'result': result.toMap(),
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }
}

// 瀹氭椂浠诲姟妯″瀷
class ScheduledTask {
  final String id;
  final String name;
  final String description;
  final TaskType type;
  final TaskStatus status;
  final List<TriggerConfig> triggers;
  final Map<String, dynamic> actionParameters;
  final int priority;
  final bool isSystemTask;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? nextRunTime;
  ScheduledTask({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.status,
    required this.triggers,
    required this.actionParameters,
    required this.priority,
    required this.isSystemTask,
    required this.createdAt,
    required this.updatedAt,
    this.nextRunTime,
  });
  factory ScheduledTask.fromMap(Map<String, dynamic> map) {
    return ScheduledTask(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      type: TaskType.values[map['type'] as int],
      status: TaskStatus.values[map['status'] as int],
      triggers: (map['triggers'] as List)
          .map((e) => TriggerConfig.fromMap(e as Map<String, dynamic>))
          .toList(),
      actionParameters:
          Map<String, dynamic>.from(map['actionParameters'] as Map),
      priority: map['priority'] as int,
      isSystemTask: map['isSystemTask'] as bool,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
      nextRunTime: map['nextRunTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['nextRunTime'] as int)
          : null,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.index,
      'status': status.index,
      'triggers': triggers.map((e) => e.toMap()).toList(),
      'actionParameters': actionParameters,
      'priority': priority,
      'isSystemTask': isSystemTask,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'nextRunTime': nextRunTime?.millisecondsSinceEpoch,
    };
  }
}

// 瀹氭椂浠诲姟璇︾粏淇℃伅妯″瀷
class ScheduledTaskDetail extends ScheduledTask {
  final List<TaskExecutionHistory> recentHistory;
  final int totalRuns;
  final int successfulRuns;
  final int failedRuns;
  final String securityLevel;
  final List<String> requiredPermissions;
  ScheduledTaskDetail({
    required super.id,
    required super.name,
    required super.description,
    required super.type,
    required super.status,
    required super.triggers,
    required super.actionParameters,
    required super.priority,
    required super.isSystemTask,
    required super.createdAt,
    required super.updatedAt,
    required super.nextRunTime,
    required this.recentHistory,
    required this.totalRuns,
    required this.successfulRuns,
    required this.failedRuns,
    required this.securityLevel,
    required this.requiredPermissions,
  });
  factory ScheduledTaskDetail.fromMap(Map<String, dynamic> map) {
    return ScheduledTaskDetail(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      type: TaskType.values[map['type'] as int],
      status: TaskStatus.values[map['status'] as int],
      triggers: (map['triggers'] as List)
          .map((e) => TriggerConfig.fromMap(e as Map<String, dynamic>))
          .toList(),
      actionParameters:
          Map<String, dynamic>.from(map['actionParameters'] as Map),
      priority: map['priority'] as int,
      isSystemTask: map['isSystemTask'] as bool,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
      nextRunTime: map['nextRunTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['nextRunTime'] as int)
          : null,
      recentHistory: (map['recentHistory'] as List)
          .map((e) => TaskExecutionHistory.fromMap(e as Map<String, dynamic>))
          .toList(),
      totalRuns: map['totalRuns'] as int,
      successfulRuns: map['successfulRuns'] as int,
      failedRuns: map['failedRuns'] as int,
      securityLevel: map['securityLevel'] as String,
      requiredPermissions:
          List<String>.from(map['requiredPermissions'] as List),
    );
  }
  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      'recentHistory': recentHistory.map((e) => e.toMap()).toList(),
      'totalRuns': totalRuns,
      'successfulRuns': successfulRuns,
      'failedRuns': failedRuns,
      'securityLevel': securityLevel,
      'requiredPermissions': requiredPermissions,
    };
  }
}

// 浠诲姟鍒涘缓璇锋眰妯″瀷
class ScheduledTaskCreateRequest {
  final String name;
  final String description;
  final TaskType type;
  final List<TriggerConfig> triggers;
  final Map<String, dynamic> actionParameters;
  final int priority;
  ScheduledTaskCreateRequest({
    required this.name,
    required this.description,
    required this.type,
    required this.triggers,
    required this.actionParameters,
    required this.priority,
  });
  factory ScheduledTaskCreateRequest.fromMap(Map<String, dynamic> map) {
    return ScheduledTaskCreateRequest(
      name: map['name'] as String,
      description: map['description'] as String,
      type: TaskType.values[map['type'] as int],
      triggers: (map['triggers'] as List)
          .map((e) => TriggerConfig.fromMap(e as Map<String, dynamic>))
          .toList(),
      actionParameters:
          Map<String, dynamic>.from(map['actionParameters'] as Map),
      priority: map['priority'] as int,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'type': type.index,
      'triggers': triggers.map((e) => e.toMap()).toList(),
      'actionParameters': actionParameters,
      'priority': priority,
    };
  }
}

// 浠诲姟鏇存柊璇锋眰妯″瀷
class ScheduledTaskUpdateRequest {
  final String? name;
  final String? description;
  final List<TriggerConfig>? triggers;
  final Map<String, dynamic>? actionParameters;
  final int? priority;
  final TaskStatus? status;
  ScheduledTaskUpdateRequest({
    this.name,
    this.description,
    this.triggers,
    this.actionParameters,
    this.priority,
    this.status,
  });
  factory ScheduledTaskUpdateRequest.fromMap(Map<String, dynamic> map) {
    return ScheduledTaskUpdateRequest(
      name: map['name'] as String?,
      description: map['description'] as String?,
      triggers: map['triggers'] != null
          ? (map['triggers'] as List)
              .map((e) => TriggerConfig.fromMap(e as Map<String, dynamic>))
              .toList()
          : null,
      actionParameters: map['actionParameters'] != null
          ? Map<String, dynamic>.from(map['actionParameters'] as Map)
          : null,
      priority: map['priority'] as int?,
      status: map['status'] != null
          ? TaskStatus.values[map['status'] as int]
          : null,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (triggers != null)
        'triggers': triggers!.map((e) => e.toMap()).toList(),
      if (actionParameters != null) 'actionParameters': actionParameters,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status!.index,
    };
  }
}

// 瀹氭椂浠诲姟绠＄悊鏈嶅姟
class ScheduledTaskService {
  final List<ScheduledTask> _tasks = [];
  final Map<String, List<TaskExecutionHistory>> _executionHistory = {};
  static const String _storageFile = 'scheduled_tasks.json';
  static const String _historyFile = 'task_execution_history.json';

  Future<List<ScheduledTask>> getTasks() async {
    await _loadTasksFromStorage();
    return List<ScheduledTask>.from(_tasks);
  }

  Future<ScheduledTaskDetail> getTaskDetail(String taskId) async {
    final tasks = await getTasks();
    final task = tasks.firstWhere((t) => t.id == taskId,
        orElse: () => throw CustomError(
              type: ErrorType.dataParsing,
              message: '浠诲姟鏈壘鍒?,',
              location: 'ScheduledTaskManager.getTaskById',
              solution: '璇锋鏌ヤ换鍔D鏄惁姝ｇ‘',
            ));

    await _loadExecutionHistory(taskId);
    final history = _executionHistory[taskId] ?? [];

    final successfulRuns = history.where((h) => h.result.success).length;
    final failedRuns = history.length - successfulRuns;

    return ScheduledTaskDetail(
      id: task.id,
      name: task.name,
      description: task.description,
      type: task.type,
      status: task.status,
      triggers: task.triggers,
      actionParameters: task.actionParameters,
      priority: task.priority,
      isSystemTask: task.isSystemTask,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
      nextRunTime: task.nextRunTime,
      recentHistory: history.take(10).toList(),
      totalRuns: history.length,
      successfulRuns: successfulRuns,
      failedRuns: failedRuns,
      securityLevel: 'Medium',
      requiredPermissions: ['Task Read', 'Task Execute'],
    );
  }

  Future<bool> createTask(ScheduledTaskCreateRequest request) async {
    try {
      final task = ScheduledTask(
        id: 'task_${DateTime.now().millisecondsSinceEpoch}',
        name: request.name,
        description: request.description,
        type: request.type,
        status: TaskStatus.disabled,
        triggers: request.triggers,
        actionParameters: request.actionParameters,
        priority: request.priority,
        isSystemTask: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        nextRunTime: null,
      );

      await _loadTasksFromStorage();
      _tasks.add(task);
      await _saveTasksToStorage();
      return true;
    } catch (e) {
      print('鍒涘缓浠诲姟澶辫触: $e');
      return false;
    }
  }

  Future<bool> updateTask(
      String taskId, ScheduledTaskUpdateRequest request) async {
    try {
      await _loadTasksFromStorage();
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;

      final oldTask = _tasks[index];
      final updatedTask = ScheduledTask(
        id: oldTask.id,
        name: request.name ?? oldTask.name,
        description: request.description ?? oldTask.description,
        type: oldTask.type,
        status: oldTask.status,
        triggers: request.triggers ?? oldTask.triggers,
        actionParameters: request.actionParameters ?? oldTask.actionParameters,
        priority: request.priority ?? oldTask.priority,
        isSystemTask: oldTask.isSystemTask,
        createdAt: oldTask.createdAt,
        updatedAt: DateTime.now(),
        nextRunTime: oldTask.nextRunTime,
      );

      _tasks[index] = updatedTask;
      await _saveTasksToStorage();
      return true;
    } catch (e) {
      print('鏇存柊浠诲姟澶辫触: $e');
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      await _loadTasksFromStorage();
      _tasks.removeWhere((task) => task.id == taskId);
      _executionHistory.remove(taskId);
      await _saveTasksToStorage();
      await _saveExecutionHistory();
      return true;
    } catch (e) {
      print('鍒犻櫎浠诲姟澶辫触: $e');
      return false;
    }
  }

  Future<bool> executeTask(String taskId) async {
    try {
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;

      // final task = _tasks[index];
      final startTime = DateTime.now();

      await Future.delayed(const Duration(milliseconds: 500));

      final success = math.Random().nextBool();
      final result = TaskExecutionResult(
        success: success,
        message: success ? '浠诲姟鎵ц鎴愬姛' : '浠诲姟鎵ц澶辫触',
        exitCode: success ? 0 : 1,
        output: success ? '浠诲姟宸插畬鎴?' : '鎵ц杩囩▼涓彂鐢熼敊璇?',
        startTime: startTime,
        endTime: DateTime.now(),
      );

      final history = TaskExecutionHistory(
        executionId: 'exec_${DateTime.now().millisecondsSinceEpoch}',
        taskId: taskId,
        result: result,
        timestamp: DateTime.now(),
      );

      await _loadExecutionHistory(taskId);
      _executionHistory[taskId] ??= [];
      _executionHistory[taskId]!.insert(0, history);
      if (_executionHistory[taskId]!.length > 100) {
        _executionHistory[taskId] =
            _executionHistory[taskId]!.take(100).toList();
      }
      await _saveExecutionHistory();

      return success;
    } catch (e) {
      print('鎵ц浠诲姟澶辫触: $e');
      return false;
    }
  }

  Future<bool> pauseTask(String taskId) async {
    try {
      await _loadTasksFromStorage();
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;

      final task = _tasks[index];
      _tasks[index] = ScheduledTask(
        id: task.id,
        name: task.name,
        description: task.description,
        type: task.type,
        status: TaskStatus.paused,
        triggers: task.triggers,
        actionParameters: task.actionParameters,
        priority: task.priority,
        isSystemTask: task.isSystemTask,
        createdAt: task.createdAt,
        updatedAt: DateTime.now(),
        nextRunTime: task.nextRunTime,
      );
      await _saveTasksToStorage();
      return true;
    } catch (e) {
      print('鏆傚仠浠诲姟澶辫触: $e');
      return false;
    }
  }

  Future<bool> resumeTask(String taskId) async {
    try {
      await _loadTasksFromStorage();
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index < 0) return false;

      final task = _tasks[index];
      if (task.status != TaskStatus.paused) return false;

      _tasks[index] = ScheduledTask(
        id: task.id,
        name: task.name,
        description: task.description,
        type: task.type,
        status: TaskStatus.enabled,
        triggers: task.triggers,
        actionParameters: task.actionParameters,
        priority: task.priority,
        isSystemTask: task.isSystemTask,
        createdAt: task.createdAt,
        updatedAt: DateTime.now(),
        nextRunTime: task.nextRunTime,
      );
      await _saveTasksToStorage();
      return true;
    } catch (e) {
      print('鎭㈠浠诲姟澶辫触: $e');
      return false;
    }
  }

  Future<List<TaskExecutionHistory>> getTaskExecutionHistory(String taskId,
      {int limit = 10}) async {
    await _loadExecutionHistory(taskId);
    return (_executionHistory[taskId] ?? []).take(limit).toList();
  }

  Future<void> _loadTasksFromStorage() async {
    try {
      final file = File(_storageFile);
      if (await file.exists()) {
        final content = await file.readAsString();
        final List<dynamic> jsonList = json.decode(content);
        _tasks.clear();
        for (final jsonItem in jsonList) {
          _tasks.add(ScheduledTask.fromMap(jsonItem as Map<String, dynamic>));
        }
      }
    } catch (e) {
      print('鍔犺浇浠诲姟澶辫触: $e');
    }
  }

  Future<void> _saveTasksToStorage() async {
    try {
      final file = File(_storageFile);
      await file.create(recursive: true);
      final jsonList = _tasks.map((task) => task.toMap()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      print('淇濆瓨浠诲姟澶辫触: $e');
    }
  }

  Future<void> _loadExecutionHistory(String taskId) async {
    try {
      final file = File(_historyFile);
      if (await file.exists()) {
        final content = await file.readAsString();
        final Map<String, dynamic> historyMap = json.decode(content);
        if (historyMap.containsKey(taskId)) {
          final List<dynamic> historyList = historyMap[taskId] as List<dynamic>;
          _executionHistory[taskId] = historyList
              .map((e) =>
                  TaskExecutionHistory.fromMap(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      print('鍔犺浇鎵ц鍘嗗彶澶辫触: $e');
    }
  }

  Future<void> _saveExecutionHistory() async {
    try {
      final file = File(_historyFile);
      await file.create(recursive: true);
      await file.writeAsString(json.encode(_executionHistory));
    } catch (e) {
      print('淇濆瓨鎵ц鍘嗗彶澶辫触: $e');
    }
  }
}

// 浠诲姟璋冨害鏈嶅姟
class TaskSchedulerService {
  bool _isRunning = false;
  Timer? _schedulerTimer;

  Future<List<TriggerType>> getTriggerTypes() async {
    return TriggerType.values;
  }

  Future<bool> validateTrigger(TriggerConfig config) async {
    switch (config.type) {
      case TriggerType.oneTime:
        return config.parameters.containsKey('date') &&
            (config.parameters.containsKey('hour') &&
                    config.parameters.containsKey('minute') ||
                config.parameters.containsKey('timeOfDay'));
      case TriggerType.daily:
        return config.parameters.containsKey('hour') &&
                config.parameters.containsKey('minute') ||
            config.parameters.containsKey('timeOfDay');
      case TriggerType.weekly:
        return (config.parameters.containsKey('hour') &&
                    config.parameters.containsKey('minute') ||
                config.parameters.containsKey('timeOfWeek')) &&
            config.parameters.containsKey('dayOfWeek');
      case TriggerType.monthly:
        return config.parameters.containsKey('dayOfMonth') &&
            (config.parameters.containsKey('hour') &&
                    config.parameters.containsKey('minute') ||
                config.parameters.containsKey('timeOfDay'));
      case TriggerType.interval:
        return config.parameters.containsKey('intervalMinutes') &&
            (config.parameters['intervalMinutes'] as int) > 0;
      case TriggerType.systemStartup:
      case TriggerType.userLogin:
      case TriggerType.fileChange:
      case TriggerType.cpuUsage:
      case TriggerType.memoryUsage:
      case TriggerType.diskSpace:
        return true;
    }
  }

  Future<DateTime?> calculateNextRunTime(TriggerConfig config) async {
    final now = DateTime.now();
    switch (config.type) {
      case TriggerType.oneTime:
        final dateStr = config.parameters['date'] as String?;
        final hour = config.parameters['hour'] as int? ?? 9;
        final minute = config.parameters['minute'] as int? ?? 0;
        if (dateStr != null) {
          final date = DateTime.parse(dateStr);
          return DateTime(date.year, date.month, date.day, hour, minute);
        }
        return null;
      case TriggerType.daily:
        final hour = config.parameters['hour'] as int? ?? 9;
        final minute = config.parameters['minute'] as int? ?? 0;
        final interval = config.parameters['interval'] as int? ?? 1;
        var nextRun = DateTime(now.year, now.month, now.day, hour, minute);
        if (nextRun.isBefore(now) || nextRun.isAtSameMomentAs(now)) {
          nextRun = nextRun.add(Duration(days: interval));
        }
        return nextRun;
      case TriggerType.weekly:
        final hour = config.parameters['hour'] as int? ?? 9;
        final minute = config.parameters['minute'] as int? ?? 0;
        final dayOfWeek = config.parameters['dayOfWeek'] as int? ?? 1;
        var nextRun = _getNextWeeklyRun(now, dayOfWeek, hour, minute);
        if (nextRun.isBefore(now)) {
          nextRun = nextRun.add(const Duration(days: 7));
        }
        return nextRun;
      case TriggerType.monthly:
        final hour = config.parameters['hour'] as int? ?? 9;
        final minute = config.parameters['minute'] as int? ?? 0;
        final dayOfMonth = config.parameters['dayOfMonth'] as int? ?? 1;
        var nextRun = DateTime(now.year, now.month, dayOfMonth, hour, minute);
        if (nextRun.isBefore(now) || now.day >= dayOfMonth) {
          nextRun = DateTime(now.year, now.month + 1, dayOfMonth, hour, minute);
        }
        return nextRun;
      case TriggerType.interval:
        final minutes = config.parameters['intervalMinutes'] as int? ?? 60;
        return now.add(Duration(minutes: minutes));
      case TriggerType.systemStartup:
        return null;
      case TriggerType.userLogin:
        return null;
      case TriggerType.fileChange:
        return null;
      case TriggerType.cpuUsage:
        return null;
      case TriggerType.memoryUsage:
        return null;
      case TriggerType.diskSpace:
        return null;
    }
  }

  DateTime _getNextWeeklyRun(
      DateTime now, int targetDayOfWeek, int hour, int minute) {
    final currentDayOfWeek = now.weekday;
    var daysUntilTarget = targetDayOfWeek - currentDayOfWeek;
    if (daysUntilTarget < 0) {
      daysUntilTarget += 7;
    }
    return now
        .add(Duration(days: daysUntilTarget))
        .copyWith(hour: hour, minute: minute, second: 0);
  }

  Future<bool> startScheduler() async {
    if (_isRunning) return true;
    _isRunning = true;
    _schedulerTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkScheduledTasks();
    });
    return true;
  }

  Future<bool> stopScheduler() async {
    _isRunning = false;
    _schedulerTimer?.cancel();
    _schedulerTimer = null;
    return true;
  }

  // 涓撶敤鐨勮祫婧愰噴鏀炬柟娉?
  Future<void> dispose() async {
    await stopScheduler();
  }

  void _checkScheduledTasks() {
    if (!_isRunning) return;
  }
}

// 浠诲姟妯℃澘鏈嶅姟
class TaskTemplateService {
  static final TaskTemplateService _instance = TaskTemplateService._internal();
  final List<ScheduledTaskCreateRequest> _customTemplates = [];
  final String _storagePath = 'data/task_templates';

  factory TaskTemplateService() {
    return _instance;
  }

  TaskTemplateService._internal();

  Future<void> initialize() async {
    await _loadTemplatesFromStorage();
  }

  Future<void> _loadTemplatesFromStorage() async {
    try {
      final directory = Directory(_storagePath);
      if (!directory.existsSync()) {
        directory.createSync(recursive: true);
      }
      final templatesFile = File('$_storagePath/templates.json');
      if (templatesFile.existsSync()) {
        final content = await templatesFile.readAsString();
        final jsonList = json.decode(content) as List<dynamic>;
        _customTemplates.clear();
        for (final json in jsonList) {
          _customTemplates.add(
              ScheduledTaskCreateRequest.fromMap(json as Map<String, dynamic>));
        }
      }
    } catch (e) {}
  }

  Future<void> _saveTemplatesToStorage() async {
    final directory = Directory(_storagePath);
    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    final templatesFile = File('$_storagePath/templates.json');
    final jsonList = _customTemplates.map((t) => t.toMap()).toList();
    await templatesFile.writeAsString(json.encode(jsonList));
  }

  Future<List<ScheduledTaskCreateRequest>> getBuiltinTemplates() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return [
      ScheduledTaskCreateRequest(
        name: '姣忔棩绯荤粺娓呯悊',
        description: '姣忓ぉ鍑屾櫒2鐐硅嚜鍔ㄦ墽琛岀郴缁熸竻鐞嗕换鍔?,',
        type: TaskType.systemMaintenance,
        triggers: [
          TriggerConfig(
            type: TriggerType.daily,
            parameters: {'hour': 2, 'minute': 0, 'interval': 1},
          )
        ],
        actionParameters: {'task': 'cleanup'},
        priority: 4,
      ),
      ScheduledTaskCreateRequest(
        name: '姣忓懆鎬ц兘浼樺寲',
        description: '姣忓懆鏃ュ噷鏅?鐐规墽琛岀郴缁熸€ц兘浼樺寲',
        type: TaskType.systemMaintenance,
        triggers: [
          TriggerConfig(
            type: TriggerType.weekly,
            parameters: {'hour': 3, 'minute': 0, 'dayOfWeek': 0},
          )
        ],
        actionParameters: {'task': 'optimize'},
        priority: 3,
      ),
      ScheduledTaskCreateRequest(
        name: '姣忔棩鍋ュ悍妫€鏌?,',
        description: '姣忓ぉ鏃╀笂8鐐规墽琛岀郴缁熷仴搴锋鏌?,',
        type: TaskType.systemMaintenance,
        triggers: [
          TriggerConfig(
            type: TriggerType.daily,
            parameters: {'hour': 8, 'minute': 0, 'interval': 1},
          )
        ],
        actionParameters: {'task': 'health_check'},
        priority: 5,
      ),
    ];
  }

  Future<List<ScheduledTaskCreateRequest>> getCustomTemplates() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return List<ScheduledTaskCreateRequest>.from(_customTemplates);
  }

  Future<bool> createTemplate(
      String name, ScheduledTaskCreateRequest template) async {
    try {
      _customTemplates.add(template);
      await _saveTemplatesToStorage();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteTemplate(String templateId) async {
    try {
      _customTemplates.removeWhere((t) => t.name == templateId);
      await _saveTemplatesToStorage();
      return true;
    } catch (e) {
      return false;
    }
  }
}

