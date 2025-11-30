/// 文件名: task_scheduler.dart
/// 版本号: 1.0.5
/// 更新日期: 2025-06-17
/// 作者: Sut
/// 描述: 任务调度器模块，提供定时任务的创建、管理和执行功能

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:sysmaster_pro/modules/log_manager.dart' as log;

/// 任务状态枚举
enum TaskStatus {
  /// 等待执行
  pending,

  /// 正在执行
  running,

  /// 执行完成
  completed,

  /// 执行失败
  failed,

  /// 已取消
  cancelled,

  /// 已暂停
  paused,

  /// 已跳过
  skipped
}

/// 任务执行结果
class TaskExecutionResult {
  /// 执行结果
  final bool success;

  /// 执行时间（毫秒）
  final int executionTimeMs;

  /// 错误信息
  final String errorMessage;

  /// 执行结果数据
  final Map<String, dynamic> data;

  /// 构造函数
  TaskExecutionResult({
    required this.success,
    required this.executionTimeMs,
    this.errorMessage = '',
    this.data = const {},
  });

  /// 从JSON创建执行结果
  factory TaskExecutionResult.fromJson(Map<String, dynamic> json) {
    return TaskExecutionResult(
      success: json['success'] as bool? ?? false,
      executionTimeMs: json['executionTimeMs'] as int? ?? 0,
      errorMessage: json['errorMessage'] as String? ?? '',
      data: json['data'] as Map<String, dynamic>? ?? {},
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'executionTimeMs': executionTimeMs,
      'errorMessage': errorMessage,
      'data': data,
    };
  }
}

/// 任务类型枚举
enum TaskType {
  /// 系统清理
  cleanup,

  /// 磁盘优化
  diskOptimization,

  /// 内存优化
  memoryOptimization,

  /// 注册表清理
  registryCleanup,

  /// 启动项管理
  startupManagement,

  /// 自定义脚本
  customScript,

  /// 系统更新检查
  updateCheck,

  /// 备份
  backup,

  /// 其他
  other,
}

/// 调度任务
class ScheduledTask {
  /// 任务ID
  final String id;

  /// 任务名称
  String name;

  /// 任务描述
  String description;

  /// 任务类型
  TaskType type;

  /// 任务状态
  TaskStatus lastStatus;

  /// 是否启用
  bool isEnabled;

  /// 创建时间
  DateTime createdAt;

  /// 下次运行时间
  DateTime nextRunTime;

  /// 上次运行时间
  DateTime? lastRunTime;

  /// 任务参数
  Map<String, dynamic> parameters;

  /// 执行历史
  List<TaskExecutionHistory> executionHistory;

  /// 构造函数
  ScheduledTask({
    required this.id,
    required this.name,
    this.description = '',
    required this.type,
    this.lastStatus = TaskStatus.pending,
    this.isEnabled = true,
    required this.createdAt,
    required this.nextRunTime,
    this.lastRunTime,
    Map<String, dynamic>? parameters,
    List<TaskExecutionHistory>? executionHistory,
  })  : parameters = parameters ?? {},
        executionHistory = executionHistory ?? [];

  /// 从JSON创建调度任务
  factory ScheduledTask.fromJson(Map<String, dynamic> json) {
    return ScheduledTask(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description'] as String? ?? '',
      type: TaskType.values.firstWhere(
        (e) => e.toString() == 'TaskType.${json['type']?.toString() ?? ''}',
        orElse: () => TaskType.cleanup,
      ),
      lastStatus: TaskStatus.values.firstWhere(
        (e) => e.toString() == 'TaskStatus.${json['lastStatus']?.toString() ?? ''}',
        orElse: () => TaskStatus.pending,
      ),
      isEnabled: json['isEnabled'] as bool? ?? true,
      createdAt: json['createdAt'] != null 
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      nextRunTime: json['nextRunTime'] != null 
          ? DateTime.tryParse(json['nextRunTime'].toString()) ?? DateTime.now().add(const Duration(hours: 24))
          : DateTime.now().add(const Duration(hours: 24)),
      lastRunTime: json['lastRunTime'] != null
          ? DateTime.tryParse(json['lastRunTime'].toString())
          : null,
      parameters: json['parameters'] as Map<String, dynamic>? ?? {},
      executionHistory: (json['executionHistory'] as List<dynamic>?)
              ?.map((e) =>
                  TaskExecutionHistory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.toString().split('.').last,
      'lastStatus': lastStatus.toString().split('.').last,
      'isEnabled': isEnabled,
      'createdAt': createdAt.toIso8601String(),
      'nextRunTime': nextRunTime.toIso8601String(),
      'lastRunTime': lastRunTime?.toIso8601String(),
      'parameters': parameters,
      'executionHistory': executionHistory.map((e) => e.toJson()).toList(),
    };
  }

  /// 创建任务副本
  ScheduledTask copyWith({
    String? id,
    String? name,
    String? description,
    TaskType? type,
    TaskStatus? lastStatus,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? nextRunTime,
    DateTime? lastRunTime,
    Map<String, dynamic>? parameters,
    List<TaskExecutionHistory>? executionHistory,
  }) {
    return ScheduledTask(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      lastStatus: lastStatus ?? this.lastStatus,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      nextRunTime: nextRunTime ?? this.nextRunTime,
      lastRunTime: lastRunTime ?? this.lastRunTime,
      parameters: parameters ?? this.parameters,
      executionHistory: executionHistory ?? this.executionHistory,
    );
  }
}

/// 任务执行历史记录
class TaskExecutionHistory {
  /// 执行时间
  final DateTime startTime;

  /// 执行状态
  final TaskStatus status;

  /// 执行时长（毫秒）
  final int durationMs;

  /// 错误信息
  final String? errorMessage;

  /// 执行结果
  final TaskExecutionResult result;

  /// 构造函数
  TaskExecutionHistory({
    required this.startTime,
    required this.status,
    required this.durationMs,
    this.errorMessage,
    required this.result,
  });

  /// 从JSON创建执行历史
  factory TaskExecutionHistory.fromJson(Map<String, dynamic> json) {
    return TaskExecutionHistory(
      startTime: json['startTime'] != null 
          ? DateTime.tryParse(json['startTime'].toString()) ?? DateTime.now()
          : DateTime.now(),
      status: TaskStatus.values.firstWhere(
        (e) => e.toString() == 'TaskStatus.${json['status']?.toString() ?? ''}',
        orElse: () => TaskStatus.failed,
      ),
      durationMs: json['durationMs'] as int? ?? 0,
      errorMessage: json['errorMessage'] as String?,
      result: TaskExecutionResult.fromJson(json['result'] as Map<String, dynamic>? ?? {}),
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'startTime': startTime.toIso8601String(),
      'status': status.toString().split('.').last,
      'durationMs': durationMs,
      'errorMessage': errorMessage,
      'result': result.toJson(),
    };
  }
}

/// 任务调度器
class TaskScheduler {
  /// 单例实例
  static final TaskScheduler _instance = TaskScheduler._internal();

  /// 获取单例实例
  static TaskScheduler get instance => _instance;

  /// 工厂构造函数
  factory TaskScheduler() => _instance;

  /// 私有构造函数
  TaskScheduler._internal({String? configPath})
      : _configPath = configPath ?? '${Directory.systemTemp.path}/sysmaster_tasks.json' {
    _loadTasks();
    _startScheduler();
  }

  /// 任务列表
  final List<ScheduledTask> _tasks = [];

  /// 定时器
  Timer? _timer;

  /// 配置文件路径
  final String _configPath;

  /// 获取所有任务
  List<ScheduledTask> getAllTasks() {
    return List.unmodifiable(_tasks);
  }

  /// 静态方法：获取所有任务
  static Future<List<ScheduledTask>> getTasks() async {
    return instance.getAllTasks();
  }

  /// 获取任务执行历史
  List<TaskExecutionHistory>? getTaskHistory(String taskId) {
    try {
      final task = _tasks.firstWhere((task) => task.id == taskId);
      return List.from(task.executionHistory.reversed); // 倒序排列，最新的在前
    } catch (e) {
      return null;
    }
  }

  /// 切换任务启用状态
  void toggleTaskEnabled(String taskId, bool enabled) {
    try {
      final index = _tasks.indexWhere((task) => task.id == taskId);
      if (index != -1) {
        _tasks[index] = _tasks[index].copyWith(isEnabled: enabled);
        _saveTasks();
      }
    } catch (e) {
      log.LogManager.logError('切换任务状态失败: $e', 'TaskScheduler');
    }
  }

  /// 静态方法：切换任务启用状态
  static Future<void> updateTaskStatus(String taskId, bool enabled) async {
    instance.toggleTaskEnabled(taskId, enabled);
  }

  /// 手动执行任务
  Future<void> executeTaskManually(String taskId) async {
    try {
      final task = _tasks.firstWhere((task) => task.id == taskId);
      await _executeTask(task);
    } catch (e) {
      log.LogManager.logError('手动执行任务失败: $e', 'TaskScheduler');
      rethrow;
    }
  }

  /// 删除任务
  void deleteTask(String taskId) {
    try {
      _tasks.removeWhere((task) => task.id == taskId);
      _saveTasks();
    } catch (e) {
      log.LogManager.logError('删除任务失败: $e', 'TaskScheduler');
    }
  }

  /// 静态方法：删除任务
  static Future<void> deleteTaskById(String taskId) async {
    instance.deleteTask(taskId);
  }

  /// 添加任务
  void addTask(ScheduledTask task) {
    _tasks.add(task);
    _saveTasks();
  }

  /// 静态方法：保存任务
  static Future<void> saveTask(ScheduledTask task) async {
    instance.addTask(task);
  }

  /// 更新任务
  void updateTask(ScheduledTask task) {
    try {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task;
        _saveTasks();
      }
    } catch (e) {
      log.LogManager.logError('更新任务失败: $e', 'TaskScheduler');
    }
  }

  /// 启动调度器
  void _startScheduler() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkAndExecuteTasks();
    });
    log.LogManager.logInfo('任务调度器已启动', 'TaskScheduler');
  }

  /// 停止调度器
  void stopScheduler() {
    _timer?.cancel();
    _timer = null;
    log.LogManager.logInfo('任务调度器已停止', 'TaskScheduler');
  }

  /// 检查并执行到期任务
  void _checkAndExecuteTasks() {
    final now = DateTime.now();

    for (final task in _tasks) {
      if (task.isEnabled && now.isAfter(task.nextRunTime)) {
        // 异步执行任务，避免阻塞定时器
        _executeTask(task).catchError((e) {
          log.LogManager.logError(
              '执行任务失败: ${task.name}, 错误: $e', 'TaskScheduler');
        });
      }
    }
  }

  /// 执行任务
  Future<void> _executeTask(ScheduledTask task) async {
    final startTime = DateTime.now();
    log.LogManager.logInfo('开始执行任务: ${task.name}', 'TaskScheduler');

    try {
      // 更新任务状态为执行中
      final updatedTask = task.copyWith(
        lastRunTime: startTime,
        lastStatus: TaskStatus.running,
      );
      _updateTask(updatedTask);

      // 根据任务类型执行相应操作
      final result = await _performTaskAction(task);

      // 计算执行时间
      final endTime = DateTime.now();
      final duration = endTime.difference(startTime).inMilliseconds;

      // 构建执行结果
      final executionResult = TaskExecutionResult(
        success: result.success,
        executionTimeMs: duration,
        data: result.data,
        errorMessage: result.errorMessage,
      );

      // 构建执行历史记录
      final history = TaskExecutionHistory(
        startTime: startTime,
        status: TaskStatus.completed,
        durationMs: duration,
        result: executionResult,
      );

      // 更新任务状态和历史记录
      final completedTask = updatedTask.copyWith(
        lastStatus: TaskStatus.completed,
        nextRunTime: _calculateNextRunTime(task),
      );

      completedTask.executionHistory.add(history);
      _updateTask(completedTask);

      log.LogManager.logInfo(
          '任务执行完成: ${task.name}, 耗时: ${duration}ms', 'TaskScheduler');
    } catch (e) {
      // 计算执行时间
      final endTime = DateTime.now();
      final duration = endTime.difference(startTime).inMilliseconds;

      // 构建执行结果
      final executionResult = TaskExecutionResult(
        success: false,
        executionTimeMs: duration,
        errorMessage: e.toString(),
      );

      // 构建失败历史记录
      final history = TaskExecutionHistory(
        startTime: startTime,
        status: TaskStatus.failed,
        durationMs: duration,
        errorMessage: e.toString(),
        result: executionResult,
      );

      // 更新任务状态和历史记录
      final failedTask = task.copyWith(
        lastRunTime: startTime,
        lastStatus: TaskStatus.failed,
        nextRunTime: _calculateNextRunTime(task),
      );

      failedTask.executionHistory.add(history);
      _updateTask(failedTask);

      log.LogManager.logError('任务执行失败: ${task.name}, 错误: $e', 'TaskScheduler');
    }
  }

  /// 根据任务类型执行相应操作
  Future<TaskExecutionResult> _performTaskAction(ScheduledTask task) async {
    switch (task.type) {
      case TaskType.cleanup:
        return await _performCleanupTask(task);
      case TaskType.diskOptimization:
        return await _performDiskOptimizationTask(task);
      case TaskType.memoryOptimization:
        return await _performMemoryOptimizationTask(task);
      case TaskType.registryCleanup:
        return await _performRegistryCleanupTask(task);
      case TaskType.startupManagement:
        return await _performStartupManagementTask(task);
      case TaskType.customScript:
        return await _performCustomScriptTask(task);
      case TaskType.updateCheck:
        return await _performUpdateCheckTask(task);
      case TaskType.backup:
        return await _performBackupTask(task);
      case TaskType.other:
        return await _performOtherTask(task);
    }
  }

  /// 执行系统清理任务
  Future<TaskExecutionResult> _performCleanupTask(ScheduledTask task) async {
    // 实现系统清理逻辑
    log.LogManager.logInfo('执行系统清理任务', 'TaskScheduler');

    // 模拟清理过程
    await Future.delayed(const Duration(seconds: 2));

    return TaskExecutionResult(
      success: true,
      executionTimeMs: 2000,
      data: {
        'cleanedFiles': 42,
        'freedSpace': '1024MB',
      },
    );
  }

  /// 执行磁盘优化任务
  Future<TaskExecutionResult> _performDiskOptimizationTask(
      ScheduledTask task) async {
    // 实现磁盘优化逻辑
    log.LogManager.logInfo('执行磁盘优化任务', 'TaskScheduler');

    // 模拟优化过程
    await Future.delayed(const Duration(seconds: 5));

    return TaskExecutionResult(
      success: true,
      executionTimeMs: 5000,
      data: {
        'optimizedDrives': ['C:', 'D:'],
        'fragmentationReduction': '15%',
      },
    );
  }

  /// 执行内存优化任务
  Future<TaskExecutionResult> _performMemoryOptimizationTask(
      ScheduledTask task) async {
    // 实现内存优化逻辑
    log.LogManager.logInfo('执行内存优化任务', 'TaskScheduler');

    // 模拟优化过程
    await Future.delayed(const Duration(seconds: 1));

    return TaskExecutionResult(
      success: true,
      executionTimeMs: 1000,
      data: {
        'freedMemory': '512MB',
        'processesOptimized': 8,
      },
    );
  }

  /// 执行注册表清理任务
  Future<TaskExecutionResult> _performRegistryCleanupTask(
      ScheduledTask task) async {
    // 实现注册表清理逻辑
    log.LogManager.logInfo('执行注册表清理任务', 'TaskScheduler');

    // 模拟清理过程
    await Future.delayed(const Duration(seconds: 3));

    return TaskExecutionResult(
      success: true,
      executionTimeMs: 3000,
      data: {
        'cleanedEntries': 128,
        'registrySizeReduced': '2MB',
      },
    );
  }

  /// 执行启动项管理任务
  Future<TaskExecutionResult> _performStartupManagementTask(
      ScheduledTask task) async {
    // 实现启动项管理逻辑
    log.LogManager.logInfo('执行启动项管理任务', 'TaskScheduler');

    // 模拟管理过程
    await Future.delayed(const Duration(seconds: 2));

    return TaskExecutionResult(
      success: true,
      executionTimeMs: 2000,
      data: {
        'disabledItems': 5,
        'bootTimeImprovement': '3s',
      },
    );
  }

  /// 执行自定义脚本任务
  Future<TaskExecutionResult> _performCustomScriptTask(
      ScheduledTask task) async {
    // 实现自定义脚本执行逻辑
    final scriptPath = task.parameters['scriptPath'] as String?;
    if (scriptPath == null) {
      throw Exception('未指定脚本路径');
    }

    log.LogManager.logInfo('执行自定义脚本: $scriptPath', 'TaskScheduler');

    // 模拟脚本执行
    await Future.delayed(const Duration(seconds: 2));

    return TaskExecutionResult(
      success: true,
      executionTimeMs: 2000,
      data: {
        'scriptPath': scriptPath,
        'exitCode': 0,
      },
    );
  }

  /// 执行系统更新检查任务
  Future<TaskExecutionResult> _performUpdateCheckTask(
      ScheduledTask task) async {
    // 实现系统更新检查逻辑
    log.LogManager.logInfo('执行系统更新检查任务', 'TaskScheduler');

    // 模拟检查过程
    await Future.delayed(const Duration(seconds: 3));

    return TaskExecutionResult(
      success: true,
      executionTimeMs: 3000,
      data: {
        'updatesAvailable': false,
        'lastChecked': DateTime.now().toIso8601String(),
      },
    );
  }

  /// 执行备份任务
  Future<TaskExecutionResult> _performBackupTask(ScheduledTask task) async {
    // 实现备份逻辑
    final backupPath = task.parameters['backupPath'] as String?;
    if (backupPath == null) {
      throw Exception('未指定备份路径');
    }

    log.LogManager.logInfo('执行备份任务: $backupPath', 'TaskScheduler');

    // 模拟备份过程
    await Future.delayed(const Duration(seconds: 10));

    return TaskExecutionResult(
      success: true,
      executionTimeMs: 10000,
      data: {
        'backupPath': backupPath,
        'backupSize': '2.5GB',
        'filesBackedUp': 1024,
      },
    );
  }

  /// 执行其他类型任务
  Future<TaskExecutionResult> _performOtherTask(ScheduledTask task) async {
    // 实现其他类型任务逻辑
    log.LogManager.logInfo('执行其他类型任务: ${task.name}', 'TaskScheduler');

    // 模拟执行过程
    await Future.delayed(const Duration(seconds: 2));

    return TaskExecutionResult(
      success: true,
      executionTimeMs: 2000,
      data: {
        'taskName': task.name,
        'parameters': task.parameters,
      },
    );
  }

  /// 计算下次运行时间
  DateTime _calculateNextRunTime(ScheduledTask task) {
    // 根据任务配置计算下次运行时间
    // 目前简单实现为24小时后
    return DateTime.now().add(const Duration(hours: 24));
  }

  /// 更新任务
  void _updateTask(ScheduledTask task) {
    try {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task;
        _saveTasks();
      }
    } catch (e) {
      log.LogManager.logError('更新任务失败: $e', 'TaskScheduler');
    }
  }

  /// 保存任务到配置文件
  void _saveTasks() {
    try {
      final file = File(_configPath);
      final data = {
        'tasks': _tasks.map((task) => task.toJson()).toList(),
        'lastUpdated': DateTime.now().toIso8601String(),
      };

      file.writeAsStringSync(jsonEncode(data));
      log.LogManager.logInfo('任务配置已保存', 'TaskScheduler');
    } catch (e) {
      log.LogManager.logError('保存任务配置失败: $e', 'TaskScheduler');
    }
  }

  /// 从配置文件加载任务
  void _loadTasks() {
    try {
      final file = File(_configPath);
      if (!file.existsSync()) {
        log.LogManager.logInfo('任务配置文件不存在，创建默认配置', 'TaskScheduler');
        return;
      }

      final content = file.readAsStringSync();
      final data = jsonDecode(content) as Map<String, dynamic>;
      final tasksData = data['tasks'] as List<dynamic>? ?? [];

      _tasks.clear();
      for (final taskData in tasksData) {
        final task = ScheduledTask.fromJson(taskData as Map<String, dynamic>);
        _tasks.add(task);
      }

      log.LogManager.logInfo('加载了 ${_tasks.length} 个任务', 'TaskScheduler');
    } catch (e) {
      log.LogManager.logError('加载任务配置失败: $e', 'TaskScheduler');
    }
  }

  /// 释放资源
  void dispose() {
    stopScheduler();
  }
}