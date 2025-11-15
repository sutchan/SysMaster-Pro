import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
import '../config/app_config.dart' show LogLevel;
import '../utils/config_manager.dart';
import 'log_manager.dart';

/// 任务类型枚举
enum TaskType {
  /// 系统维护任务
  systemMaintenance,
  /// 分析类型任务
  analysis,
  /// 自定义脚本任务
  customScript,
  /// 清理任务
  cleanup,
  /// 监控任务
  monitoring,
}

/// 任务执行频率枚举
enum TaskFrequency {
  /// 一次性执行任务
  once,
  /// 每天
  daily,
  /// 每周
  weekly,
  /// 每月
  monthly,
  /// 自定义间隔
  custom,
}

/// 任务状态枚举
enum TaskStatus {
  /// 未启动
  notStarted,
  /// 执行中
  running,
  /// 已完成
  completed,
  /// 错误
  failed,
  /// 已暂停
  paused,
  /// 已禁用
  disabled,
}

/// 定时任务类
class ScheduledTask {
  /// 任务唯一标识符
  final String id;
  
  /// 任务名称
  final String name;
  
  /// 任务描述
  final String description;
  
  /// 任务类型
  final TaskType type;
  
  /// 执行频率
  final TaskFrequency frequency;
  
  /// 下次执行时间
  final DateTime nextRunTime;
  
  /// 自定义间隔(分钟)
  final int customIntervalMinutes;
  
  /// 任务参数
  final Map<String, dynamic> parameters;
  
  /// 是否启用
  final bool isEnabled;
  
  /// 最后执行状态
  final TaskStatus lastStatus;
  
  /// 最后执行时间
  final DateTime? lastRunTime;
  
  /// 构造函数
  ScheduledTask({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.frequency,
    required this.nextRunTime,
    this.customIntervalMinutes = 60,
    this.parameters = const {},
    this.isEnabled = true,
    this.lastStatus = TaskStatus.notStarted,
    this.lastRunTime,
  });

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.index,
      'frequency': frequency.index,
      'nextRunTime': nextRunTime.toIso8601String(),
      'customIntervalMinutes': customIntervalMinutes,
      'parameters': parameters,
      'isEnabled': isEnabled,
      'lastStatus': lastStatus.index,
      'lastRunTime': lastRunTime?.toIso8601String(),
    };
  }

  /// 从Map创建实例
  factory ScheduledTask.fromMap(Map<String, dynamic> map) {
    return ScheduledTask(
      id: map['id'],
      name: map['name'],
      description: map['description'] ?? '',
      type: TaskType.values[map['type']],
      frequency: TaskFrequency.values[map['frequency']],
      nextRunTime: DateTime.parse(map['nextRunTime']),
      customIntervalMinutes: map['customIntervalMinutes'] ?? 60,
      parameters: Map<String, dynamic>.from(map['parameters'] ?? {}),
      isEnabled: map['isEnabled'] ?? true,
      lastStatus: TaskStatus.values[map['lastStatus'] ?? 0],
      lastRunTime: map['lastRunTime'] != null ? DateTime.parse(map['lastRunTime']) : null,
    );
  }

  /// 创建副本
  ScheduledTask copyWith({
    String? id,
    String? name,
    String? description,
    TaskType? type,
    TaskFrequency? frequency,
    DateTime? nextRunTime,
    int? customIntervalMinutes,
    Map<String, dynamic>? parameters,
    bool? isEnabled,
    TaskStatus? lastStatus,
    DateTime? lastRunTime,
  }) {
    return ScheduledTask(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      frequency: frequency ?? this.frequency,
      nextRunTime: nextRunTime ?? this.nextRunTime,
      customIntervalMinutes: customIntervalMinutes ?? this.customIntervalMinutes,
      parameters: parameters ?? this.parameters,
      isEnabled: isEnabled ?? this.isEnabled,
      lastStatus: lastStatus ?? this.lastStatus,
      lastRunTime: lastRunTime ?? this.lastRunTime,
    );
  }

  /// 计算下次执行时间
  DateTime calculateNextRunTime() {
    final now = DateTime.now();
    
    switch (frequency) {
      case TaskFrequency.once:
        if (nextRunTime.isBefore(now)) {
          // 一次性执行任务已过期，不再执行
          return DateTime.fromMillisecondsSinceEpoch(0);
        }
        return nextRunTime;
        
      case TaskFrequency.daily:
        var next = DateTime(now.year, now.month, now.day, 
            nextRunTime.hour, nextRunTime.minute, nextRunTime.second);
        if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
          next = next.add(const Duration(days: 1));
        }
        return next;

      case TaskFrequency.monthly:
        var next = DateTime(now.year, now.month, nextRunTime.day,
            nextRunTime.hour, nextRunTime.minute, nextRunTime.second);
        if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
          next = DateTime(now.year, now.month + 1, nextRunTime.day,
              nextRunTime.hour, nextRunTime.minute, nextRunTime.second);
        }
        return next;

      case TaskFrequency.custom:
        var next = lastRunTime ?? nextRunTime;
        while (next.isBefore(now) || next.isAtSameMomentAs(now)) {
          next = next.add(Duration(minutes: customIntervalMinutes));
        }
        return next;
    }
  }
}

/// 任务执行历史记录类
class TaskExecutionHistory {
  final String taskId;
  final DateTime executionTime;
  final TaskStatus status;
  final String? message;

  TaskExecutionHistory({
    required this.taskId,
    required this.executionTime,
    required this.status,
    this.message,
  });

  Map<String, dynamic> toMap() {
    return {
      'taskId': taskId,
      'executionTime': executionTime.toIso8601String(),
      'status': status.index,
      'message': message,
    };
  }

  factory TaskExecutionHistory.fromMap(Map<String, dynamic> map) {
    return TaskExecutionHistory(
      taskId: map['taskId'],
      executionTime: DateTime.parse(map['executionTime']),
      status: TaskStatus.values[map['status']],
      message: map['message'],
    );
  }
}

/// 任务调度器类
/// 负责管理定时任务的创建、读取、更新、删除和执行
class TaskScheduler {
  final ConfigManager _configManager = ConfigManager();
  final LogManager _logManager = LogManager();
  final String _tasksConfigKey = 'scheduledTasks';
  final String _historyConfigKey = 'taskExecutionHistory';

  List<ScheduledTask> _tasks = [];
  Map<String, List<TaskExecutionHistory>> _history = {};

  TaskScheduler() {
    _loadTasksFromConfig();
    _loadHistoryFromConfig();
  }

  /// 从配置中加载任务
  void _loadTasksFromConfig() {
    try {
      final tasksJson = _configManager.getString(_tasksConfigKey, defaultValue: '[]');
      final List<dynamic> taskList = json.decode(tasksJson);
      _tasks = taskList.map((e) => ScheduledTask.fromMap(e)).toList();
    } catch (e, stackTrace) {
      _logManager.log(
        'Error loading tasks from config: $e',
        level: LogLevel.error,
        stackTrace: stackTrace,
      );
      _tasks = [];
    }
  }

  /// 从配置中加载历史记录
  void _loadHistoryFromConfig() {
    try {
      final historyJson = _configManager.getString(_historyConfigKey, defaultValue: '{}');
      final Map<String, dynamic> historyMap = json.decode(historyJson);
      _history = historyMap.map((key, value) => MapEntry(
        key,
        (value as List<dynamic>).map((e) => TaskExecutionHistory.fromMap(e)).toList(),
      ));
    } catch (e, stackTrace) {
      _logManager.log(
        'Error loading task history from config: $e',
        level: LogLevel.error,
        stackTrace: stackTrace,
      );
      _history = {};
    }
  }

  /// 将任务保存到配置
  void _saveTasksToConfig() {
    try {
      final tasksJson = json.encode(_tasks.map((e) => e.toMap()).toList());
      _configManager.setString(_tasksConfigKey, tasksJson);
    } catch (e, stackTrace) {
      _logManager.log(
        'Error saving tasks to config: $e',
        level: LogLevel.error,
        stackTrace: stackTrace,
      );
    }
  }

  /// 将历史记录保存到配置
  void _saveHistoryToConfig() {
    try {
      final historyJson = json.encode(_history.map((key, value) => MapEntry(
        key,
        value.map((e) => e.toMap()).toList(),
      )));
      _configManager.setString(_historyConfigKey, historyJson);
    } catch (e, stackTrace) {
      _logManager.log(
        'Error saving task history to config: $e',
        level: LogLevel.error,
        stackTrace: stackTrace,
      );
    }
  }

  /// 获取所有任务
  List<ScheduledTask> getAllTasks() {
    return List.unmodifiable(_tasks);
  }

  /// 获取指定任务的历史记录
  List<TaskExecutionHistory> getTaskHistory(String taskId) {
    return List.unmodifiable(_history[taskId] ?? []);
  }

  /// 添加新任务
  void addTask(ScheduledTask task) {
    _tasks.add(task);
    _saveTasksToConfig();
  }

  /// 更新任务
  void updateTask(ScheduledTask updatedTask) {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      _saveTasksToConfig();
    }
  }

  /// 切换任务启用状态
  void toggleTaskEnabled(String taskId, bool enabled) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isEnabled: enabled);
      _saveTasksToConfig();
    }
  }

  /// 手动执行任务
  Future<void> executeTaskManually(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    if (task != null) {
      _logManager.log('Manually executing task: ${task.name}', level: LogLevel.info);
      // 模拟任务执行
      await Future.delayed(const Duration(seconds: 2));
      final newHistory = TaskExecutionHistory(
        taskId: taskId,
        executionTime: DateTime.now(),
        status: TaskStatus.completed, // 假设成功
        message: '手动执行成功',
      );
      _history.update(taskId, (value) => [...value, newHistory],
          ifAbsent: () => [newHistory]);
      _saveHistoryToConfig();
      _logManager.log('Task ${task.name} executed manually.', level: LogLevel.info);
    }
  }

  /// 删除任务
  void deleteTask(String taskId) {
    _tasks.removeWhere((task) => task.id == taskId);
    _history.remove(taskId); // 同时删除历史记录
    _saveTasksToConfig();
    _saveHistoryToConfig();
  }
}
        
      case TaskFrequency.weekly:
        // 计算与下次相同星期几的时间差
        int daysUntilNext = nextRunTime.weekday - now.weekday;
        if (daysUntilNext <= 0) {
          daysUntilNext += 7;
        }
        
        var next = DateTime(now.year, now.month, now.day + daysUntilNext,
            nextRunTime.hour, nextRunTime.minute, nextRunTime.second);
            
        // 如果时间还是小于等于现在，则再加一周
        if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
          next = next.add(const Duration(days: 7));
        }
        return next;
        
      case TaskFrequency.monthly:
        // 绠€鍗曞鐞嗭細涓嬩釜鏈堢殑鍚屼竴澶╋紝濡傛灉涓嶅瓨鍦ㄥ垯使用鏈堟湯
        int year = now.year;
        int month = now.month + 1;
        
        if (month > 12) {
          month = 1;
          year++;
        }
        
        int day = nextRunTime.day;
        int daysInMonth = DateTime(year, month + 1, 0).day;
        
        if (day > daysInMonth) {
          day = daysInMonth;
        }
        
        var next = DateTime(year, month, day,
            nextRunTime.hour, nextRunTime.minute, nextRunTime.second);
            
        // 濡傛灉鏃堕棿杩樻槸灏忎簬绛変簬鐜板湪锛屽垯鍐嶅姞涓€涓湀
        if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
          month++;
          if (month > 12) {
            month = 1;
            year++;
          }
          
          daysInMonth = DateTime(year, month + 1, 0).day;
          day = nextRunTime.day;
          if (day > daysInMonth) {
            day = daysInMonth;
          }
          
          next = DateTime(year, month, day,
              nextRunTime.hour, nextRunTime.minute, nextRunTime.second);
        }
        return next;
        
      case TaskFrequency.custom:
        return now.add(Duration(minutes: customIntervalMinutes));
        
      default:
        return now.add(const Duration(minutes: 60));
    }
  }
}

/// 浠诲姟鎵ц缁撴灉绫?class TaskExecutionResult {
  /// 是否成功
  final bool success;
  
  /// 閿欒娑堟伅
  final String errorMessage;
  
  /// 鎵ц鏃堕棿锛堟绉掞級
  final int executionTimeMs;
  
  /// 棰濆缁撴灉数据
  final Map<String, dynamic> resultData;
  
  /// 鏋勯€犲嚱鏁?  TaskExecutionResult({
    required this.success,
    this.errorMessage = '',
    this.executionTimeMs = 0,
    this.resultData = const {},
  });

  /// 杞崲涓篗ap
  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'errorMessage': errorMessage,
      'executionTimeMs': executionTimeMs,
      'resultData': resultData,
    };
  }
}

/// 浠诲姟鎵ц鍘嗗彶璁板綍绫?class TaskExecutionHistory {
  /// 鎵цID
  final String executionId;
  
  /// 浠诲姟ID
  final String taskId;
  
  /// 寮€濮嬫椂闂?  final DateTime startTime;
  
  /// 缁撴潫鏃堕棿
  final DateTime endTime;
  
  /// 鎵ц缁撴灉
  final TaskExecutionResult result;
  
  /// 鏋勯€犲嚱鏁?  TaskExecutionHistory({
    required this.executionId,
    required this.taskId,
    required this.startTime,
    required this.endTime,
    required this.result,
  });

  /// 杞崲涓篗ap
  Map<String, dynamic> toMap() {
    return {
      'executionId': executionId,
      'taskId': taskId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'result': result.toMap(),
    };
  }

  /// 浠嶮ap鍒涘缓瀹炰緥
  factory TaskExecutionHistory.fromMap(Map<String, dynamic> map) {
    return TaskExecutionHistory(
      executionId: map['executionId'],
      taskId: map['taskId'],
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      result: TaskExecutionResult(
        success: map['result']['success'],
        errorMessage: map['result']['errorMessage'] ?? '',
        executionTimeMs: map['result']['executionTimeMs'] ?? 0,
        resultData: Map<String, dynamic>.from(map['result']['resultData'] ?? {}),
      ),
    );
  }
}

/// 浠诲姟璋冨害鍣ㄧ被
class TaskScheduler {
  // 鍗曚緥妯″紡
  static final TaskScheduler _instance = TaskScheduler._internal();
  factory TaskScheduler() => _instance;

  // 绉佹湁鏋勯€犲嚱鏁?  TaskScheduler._internal() {
    _loadTasks();
    _initializeScheduler();
    LogManager.logInfo('瀹氭椂浠诲姟璋冨害鍣ㄥ垵濮嬪寲瀹屾垚', 'TaskScheduler');
  }

  // 浠诲姟鍒楄〃
  final List<ScheduledTask> _tasks = [];
  
  // 鎵ц鍘嗗彶璁板綍
  final List<TaskExecutionHistory> _executionHistory = [];
  
  // 瀹氭椂鍣?  Timer? _schedulerTimer;
  
  // 浠诲姟鎵ц鎺у埗鍣?  final StreamController<TaskExecutionHistory> _executionController = 
      StreamController<TaskExecutionHistory>.broadcast();

  /// 鑾峰彇浠诲姟鎵ц娴?  Stream<TaskExecutionHistory> get executionStream => _executionController.stream;

  /// 鍒濆鍖栬皟搴﹀櫒
  void _initializeScheduler() {
    // 姣忓垎閽熸鏌ヤ竴娆′换鍔?    _schedulerTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkAndExecuteTasks();
    });
    
    // 绔嬪嵆鎵ц涓€娆℃鏌?    _checkAndExecuteTasks();
  }

  /// 检测ュ苟鎵ц鍒版湡浠诲姟
  void _checkAndExecuteTasks() {
    final now = DateTime.now();
    
    for (var task in List.from(_tasks)) {
      if (!task.isEnabled) continue;
      
      if (task.nextRunTime.isBefore(now) || task.nextRunTime.isAtSameMomentAs(now)) {
        _executeTask(task);
      }
    }
  }

  /// 鎵ц浠诲姟
  Future<void> _executeTask(ScheduledTask task) async {
    LogManager.logInfo('寮€濮嬫墽琛屼换鍔? ${task.name} (ID: ${task.id})', 'TaskScheduler');
    
    final executionId = 'exec_${DateTime.now().millisecondsSinceEpoch}_${task.id}';
    final startTime = DateTime.now();
    TaskExecutionResult? result;
    
    try {
      // 鏍规嵁浠诲姟绫诲瀷鎵ц涓嶅悓鐨勬搷浣?      switch (task.type) {
        case TaskType.systemMaintenance:
          result = await _executeSystemMaintenanceTask(task);
          break;
        case TaskType.analysis:
          result = await _executeAnalysisTask(task);
          break;
        case TaskType.customScript:
          result = await _executeCustomScriptTask(task);
          break;
        case TaskType.cleanup:
          result = await _executeCleanupTask(task);
          break;
        case TaskType.monitoring:
          result = await _executeMonitoringTask(task);
          break;
        default:
          throw Exception('鏈煡鐨勪换鍔＄被鍨? ${task.type}');
      }
    } catch (e) {
      LogManager.logError('浠诲姟鎵ц错误: $e', 'TaskScheduler');
      result = TaskExecutionResult(
        success: false,
        errorMessage: e.toString(),
      );
    } finally {
      if (result != null) {
        final endTime = DateTime.now();
        final executionTimeMs = endTime.difference(startTime).inMilliseconds;
        
        final history = TaskExecutionHistory(
          executionId: executionId,
          taskId: task.id,
          startTime: startTime,
          endTime: endTime,
          result: result.copyWith(executionTimeMs: executionTimeMs),
        );
        
        // 鏇存柊浠诲姟鐘舵€?        final updatedTask = task.copyWith(
          lastRunTime: startTime,
          lastStatus: result.success ? TaskStatus.completed : TaskStatus.failed,
          nextRunTime: task.frequency == TaskFrequency.once 
              ? DateTime.fromMillisecondsSinceEpoch(0) // 涓€娆℃€т换鍔℃爣璁颁负宸插畬鎴?              : task.calculateNextRunTime(),
        );
        
        _updateTask(updatedTask);
        _addExecutionHistory(history);
        _executionController.add(history);
        
        LogManager.logInfo(
          '浠诲姟鎵ц瀹屾垚: ${task.name}, 鐘舵€? ${result.success ? '成功' : '错误'}, 鑰楁椂: ${executionTimeMs}ms', 
          'TaskScheduler'
        );
      }
    }
  }

  /// 鎵ц绯荤粺缁存姢浠诲姟
  Future<TaskExecutionResult> _executeSystemMaintenanceTask(ScheduledTask task) async {
    // 杩欓噷闇€瑕侀泦鎴愮郴缁熺淮鎶ゆā鍧?    // 鏆傛椂杩斿洖妯℃嫙缁撴灉
    return TaskExecutionResult(
      success: true,
      resultData: {'maintenanceType': task.parameters['maintenanceType'] ?? 'general'},
    );
  }

  /// 鎵ц鍒嗘瀽浠诲姟
  Future<TaskExecutionResult> _executeAnalysisTask(ScheduledTask task) async {
    // 鏆傛椂杩斿洖妯℃嫙缁撴灉
    return TaskExecutionResult(
      success: true,
      resultData: {'analysisResult': '绯荤粺鐘舵€佹甯?},
    );
  }

  /// 鎵ц鑷畾涔夎剼鏈换鍔?  Future<TaskExecutionResult> _executeCustomScriptTask(ScheduledTask task) async {
    // 瀹夊叏检测ュ拰鎵ц鑷畾涔夎剼鏈?    // 鏆傛椂杩斿洖妯℃嫙缁撴灉
    return TaskExecutionResult(
      success: true,
      resultData: {'scriptOutput': '鑴氭湰鎵ц成功'},
    );
  }

  /// 鎵ц清理浠诲姟
  Future<TaskExecutionResult> _executeCleanupTask(ScheduledTask task) async {
    // 鏆傛椂杩斿洖妯℃嫙缁撴灉
    return TaskExecutionResult(
      success: true,
      resultData: {'cleanedSpaceMB': 1024, 'filesCleaned': 156},
    );
  }

  /// 鎵ц鐩戞帶浠诲姟
  Future<TaskExecutionResult> _executeMonitoringTask(ScheduledTask task) async {
    // 鏆傛椂杩斿洖妯℃嫙缁撴灉
    return TaskExecutionResult(
      success: true,
      resultData: {'monitoringData': '绯荤粺鐩戞帶数据宸叉敹闆?},
    );
  }

  /// 娣诲姞浠诲姟
  String addTask(ScheduledTask task) {
    _tasks.add(task);
    _saveTasks();
    LogManager.logInfo('娣诲姞浠诲姟: ${task.name} (ID: ${task.id})', 'TaskScheduler');
    return task.id;
  }

  /// 鏇存柊浠诲姟
  void updateTask(ScheduledTask task) {
    _updateTask(task);
    _saveTasks();
    LogManager.logInfo('鏇存柊浠诲姟: ${task.name} (ID: ${task.id})', 'TaskScheduler');
  }

  /// 鍐呴儴鏇存柊浠诲姟鏂规硶
  void _updateTask(ScheduledTask task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
  }

  /// 鍒犻櫎浠诲姟
  void deleteTask(String taskId) {
    _tasks.removeWhere((task) => task.id == taskId);
    _saveTasks();
    LogManager.logInfo('鍒犻櫎浠诲姟: $taskId', 'TaskScheduler');
  }

  /// 启用/绂佺敤浠诲姟
  void toggleTaskEnabled(String taskId, bool enabled) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isEnabled: enabled);
      _saveTasks();
      LogManager.logInfo(
        '${enabled ? '启用' : '绂佺敤'}浠诲姟: ${_tasks[index].name} (ID: $taskId)', 
        'TaskScheduler'
      );
    }
  }

  /// 鎵嬪姩鎵ц浠诲姟
  Future<void> executeTaskManually(String taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('浠诲姟涓嶅瓨鍦?));
    await _executeTask(task);
  }

  /// 鑾峰彇鎵€鏈変换鍔?
  List<ScheduledTask> getAllTasks() {
    return List.from(_tasks);
  }

  /// 鑾峰彇浠诲姟
  ScheduledTask? getTask(String taskId) {
    return _tasks.firstWhere((task) => task.id == taskId, orElse: () => null);
  }

  /// 鑾峰彇浠诲姟鎵ц鍘嗗彶
  List<TaskExecutionHistory> getTaskHistory(String taskId, {int limit = 10}) {
    return _executionHistory
        .where((history) => history.taskId == taskId)
        .toList()
        .reversed
        .take(limit)
        .toList();
  }

  /// 娣诲姞鎵ц鍘嗗彶
  void _addExecutionHistory(TaskExecutionHistory history) {
    _executionHistory.add(history);
    
    // 鍙繚鐣欐渶杩?000鏉″巻鍙茶褰?    if (_executionHistory.length > 1000) {
      _executionHistory.removeRange(0, _executionHistory.length - 1000);
    }
    
    _saveExecutionHistory();
  }

  /// 淇濆瓨浠诲姟鍒板瓨鍌?  void _saveTasks() {
    try {
      final tasksData = json.encode(_tasks.map((task) => task.toMap()).toList());
      ConfigManager.saveValue('scheduledTasks', tasksData);
    } catch (e) {
      LogManager.logError('淇濆瓨浠诲姟错误: $e', 'TaskScheduler');
    }
  }

  /// 鍔犺浇浠诲姟
  void _loadTasks() {
    try {
      final tasksData = ConfigManager.getValue('scheduledTasks');
      if (tasksData != null) {
        final List<dynamic> tasksJson = json.decode(tasksData);
        _tasks.addAll(tasksJson.map((json) => ScheduledTask.fromMap(json)));
        LogManager.logInfo('鍔犺浇浜?${_tasks.length} 涓换鍔?, 'TaskScheduler');
      }
    } catch (e) {
      LogManager.logError('鍔犺浇浠诲姟错误: $e', 'TaskScheduler');
      _tasks.clear();
    }
  }

  /// 淇濆瓨鎵ц鍘嗗彶
  void _saveExecutionHistory() {
    try {
      // 鍙繚瀛樻渶杩?00鏉″巻鍙茶褰?      final historyToSave = _executionHistory
          .reversed
          .take(100)
          .map((history) => history.toMap())
          .toList();
      
      final historyData = json.encode(historyToSave);
      ConfigManager.saveValue('taskExecutionHistory', historyData);
    } catch (e) {
      LogManager.logError('淇濆瓨鎵ц鍘嗗彶错误: $e', 'TaskScheduler');
    }
  }

  /// 鍔犺浇鎵ц鍘嗗彶
  void _loadExecutionHistory() {
    try {
      final historyData = ConfigManager.getValue('taskExecutionHistory');
      if (historyData != null) {
        final List<dynamic> historyJson = json.decode(historyData);
        _executionHistory.addAll(historyJson.map((json) => TaskExecutionHistory.fromMap(json)));
      }
    } catch (e) {
      LogManager.logError('鍔犺浇鎵ц鍘嗗彶错误: $e', 'TaskScheduler');
      _executionHistory.clear();
    }
  }

  /// 鍋滄璋冨害鍣?  void stop() {
    _schedulerTimer?.cancel();
    _executionController.close();
    LogManager.logInfo('瀹氭椂浠诲姟璋冨害鍣ㄥ凡鍋滄', 'TaskScheduler');
  }
}

