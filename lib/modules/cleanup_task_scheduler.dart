import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
// 使用条件导入确保Web平台兼容性
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
// 为非Web平台导入dart:io作为io
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:flutter/material.dart';
import '../modules/log_manager.dart' as log;
import '../modules/system_cleanup.dart' as cleanup;
import '../models/app_config.dart';
// 导入CleanupTaskFrequency枚举
import '../models/app_config.dart' show CleanupTaskFrequency;

// 注意：使用来自AppConfig的CleanupTaskFrequency枚举

/// 清理任务类型枚举
enum CleanupTaskType {
  systemTrash, // 系统垃圾清理
  browserData, // 浏览器数据清理
  tempFiles, // 临时文件清理
  windowsUpdateCache, // Windows更新缓存清理
  customDirectory, // 自定义目录清理
}

/// 清理任务类
class CleanupTask {
  final String id; // 任务ID
  final String name; // 任务名称
  final String description; // 任务描述
  final CleanupTaskType type; // 任务类型
  final CleanupTaskFrequency frequency; // 执行频率
  final DateTime scheduledTime; // 计划执行时间
  final DateTime? lastRunTime; // 上次执行时间
  final bool isEnabled; // 是否启用
  final Map<String, dynamic> settings; // 任务设置（取决于任务类型）

  CleanupTask({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.frequency,
    required this.scheduledTime,
    this.lastRunTime,
    required this.isEnabled,
    this.settings = const {},
  });

  /// 转换为映射
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.toString().split('.').last,
      'frequency': frequency.toString().split('.').last,
      'scheduledTime': scheduledTime.millisecondsSinceEpoch,
      'lastRunTime': lastRunTime?.millisecondsSinceEpoch,
      'isEnabled': isEnabled,
      'settings': settings,
    };
  }

  /// 从映射创建
  factory CleanupTask.fromMap(Map<String, dynamic> map) {
    return CleanupTask(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      type: _parseTaskType(map['type']),
      frequency: _parseFrequency(map['frequency']),
      scheduledTime: DateTime.fromMillisecondsSinceEpoch(map['scheduledTime']),
      lastRunTime: map['lastRunTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastRunTime'])
          : null,
      isEnabled: map['isEnabled'],
      settings: Map<String, dynamic>.from(map['settings'] ?? {}),
    );
  }

  /// 解析任务类型
  static CleanupTaskType _parseTaskType(String typeStr) {
    switch (typeStr) {
      case 'systemTrash':
        return CleanupTaskType.systemTrash;
      case 'browserData':
        return CleanupTaskType.browserData;
      case 'tempFiles':
        return CleanupTaskType.tempFiles;
      case 'windowsUpdateCache':
        return CleanupTaskType.windowsUpdateCache;
      case 'customDirectory':
        return CleanupTaskType.customDirectory;
    }
    return CleanupTaskType.systemTrash;
  }

  /// 解析频率
  static CleanupTaskFrequency _parseFrequency(String frequencyStr) {
    switch (frequencyStr) {
      case 'daily':
        return CleanupTaskFrequency.daily;
      case 'weekly':
        return CleanupTaskFrequency.weekly;
      case 'monthly':
        return CleanupTaskFrequency.monthly;
      case 'never':
        return CleanupTaskFrequency.never;
    }
    // 默认返回weekly
    return CleanupTaskFrequency.weekly;
  }
}

/// 清理任务执行结果类
class CleanupTaskResult {
  final String taskId;
  final DateTime startTime;
  final DateTime endTime;
  final bool success;
  final String errorMessage;
  final int cleanedFiles;
  final int freedSpaceBytes;

  CleanupTaskResult({
    required this.taskId,
    required this.startTime,
    required this.endTime,
    required this.success,
    this.errorMessage = '',
    this.cleanedFiles = 0,
    this.freedSpaceBytes = 0,
  });

  /// 执行时间（毫秒）
  int get executionTime =>
      endTime.millisecondsSinceEpoch - startTime.millisecondsSinceEpoch;
}

/// 清理任务调度器类
class CleanupTaskScheduler {
  // 单例实现
  static final CleanupTaskScheduler _instance =
      CleanupTaskScheduler._internal();
  factory CleanupTaskScheduler() => _instance;

  // 类成员变量
  Timer? _schedulerTimer;
  bool _isRunning = false;
  final Duration _checkInterval = const Duration(minutes: 5); // 每5分钟检查一次任务

  // 配置参数
  cleanup.CleanupOptions? _options;
  TimeOfDay? _scheduledTime;
  CleanupTaskFrequency? _frequency;
  late List<CleanupTask> _tasks;

  CleanupTaskScheduler._internal() {
    log.LogManager.logInfo('清理任务调度器初始化', 'CleanupTaskScheduler');
    _tasks = loadTasks();
  }

  /// 创建清理任务调度器（带配置）
  factory CleanupTaskScheduler.withConfig({
    required cleanup.CleanupOptions options,
    required CleanupTaskFrequency frequency,
    required TimeOfDay scheduledTime,
  }) {
    final instance = CleanupTaskScheduler();
    instance._options = options;
    instance._frequency = frequency;
    instance._scheduledTime = scheduledTime;

    instance._updateTasksFromConfig();
    return instance;
  }

  /// 更新任务配置
  /// 更新配置
  void updateConfig({
    required cleanup.CleanupOptions options,
    required CleanupTaskFrequency frequency,
    required TimeOfDay scheduledTime,
  }) {
    _options = options;
    _frequency = frequency;
    _scheduledTime = scheduledTime;
    _updateTasksFromConfig();
  }

  /// 根据配置更新任务
  void _updateTasksFromConfig() {
    if (_options == null || _frequency == null || _scheduledTime == null) {
      log.LogManager.logWarning('无法更新任务：缺少配置参数', 'CleanupTaskScheduler');
      return;
    }

    final now = DateTime.now();
    final scheduledDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      _scheduledTime!.hour,
      _scheduledTime!.minute,
    );

    // 创建主清理任务
    final mainTask = CleanupTask(
      id: 'main_cleanup_task',
      name: '自动清理任务',
      description: '根据用户配置执行系统清理',
      type: CleanupTaskType.systemTrash,
      frequency: _convertToCleanupFrequency(_frequency!),
      scheduledTime: scheduledDateTime,
      lastRunTime: null,
      isEnabled: true,
      settings: {},
    );

    // 更新或添加任务
    addTask(mainTask);
  }

  /// 转换频率类型
  CleanupTaskFrequency _convertToCleanupFrequency(
      CleanupTaskFrequency frequency) {
    return frequency;
  }

  /// 启动调度器
  void start() {
    if (_isRunning) return;

    _isRunning = true;
    log.LogManager.logInfo('清理任务调度器启动', 'CleanupTaskScheduler');

    // 立即检查一次任务
    checkTasks();

    // 设置定期检查
    _schedulerTimer = Timer.periodic(_checkInterval, (_) => checkTasks());
  }

  /// 停止调度器
  void stop() {
    if (!_isRunning) return;

    _schedulerTimer?.cancel();
    _isRunning = false;
    log.LogManager.logInfo('清理任务调度器停止', 'CleanupTaskScheduler');
  }

  /// 添加任务
  void addTask(CleanupTask task) {
    _tasks.removeWhere((t) => t.id == task.id);
    _tasks.add(task);
    saveTasks(_tasks);
    log.LogManager.logInfo('添加清理任务: ${task.name}', 'CleanupTaskScheduler');
  }

  /// 更新任务
  void updateTask(CleanupTask task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      saveTasks(_tasks);
      log.LogManager.logInfo('更新清理任务: ${task.name}', 'CleanupTaskScheduler');
    }
  }

  /// 删除任务
  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    saveTasks(_tasks);
    log.LogManager.logInfo('删除清理任务: $taskId', 'CleanupTaskScheduler');
  }

  /// 获取所有任务
  List<CleanupTask> getAllTasks() {
    return List.from(_tasks);
  }

  /// 获取启用的任务
  List<CleanupTask> getEnabledTasks() {
    return _tasks.where((task) => task.isEnabled).toList();
  }

  /// 获取指定ID的任务
  CleanupTask? getTaskById(String taskId) {
    return _tasks.firstWhereOrNull((task) => task.id == taskId);
  }

  /// 检查任务并执行到期的任务
  void checkTasks() {
    if (!_isRunning) return;

    final now = DateTime.now();
    log.LogManager.logDebug('检查到期任务', 'CleanupTaskScheduler');

    for (final task in _tasks) {
      if (!task.isEnabled) continue;

      // 检查任务是否应该执行
      if (shouldExecuteTask(task, now)) {
        // 异步执行任务，避免阻塞定时器
        executeTask(task);
      }
    }
  }

  /// 执行任务
  Future<void> executeTask(CleanupTask task) async {
    try {
      final result = await executeTaskInternal(task);

      if (result.success) {
        log.LogManager.logInfo(
      '任务执行成功: ${task.name}, 清理了 ${result.cleanedFiles} 个文件，释放 ${formatBytes(result.freedSpaceBytes)}',
      'CleanupTaskScheduler',
    );
      } else {
        log.LogManager.logError(
      '任务执行失败: ${task.name}, 错误: ${result.errorMessage}',
      'CleanupTaskScheduler',
    );
      }

      // 更新任务的上次执行时间
      final updatedTask = CleanupTask(
        id: task.id,
        name: task.name,
        description: task.description,
        type: task.type,
        frequency: task.frequency,
        scheduledTime: task.scheduledTime,
        lastRunTime: DateTime.now(),
        isEnabled: task.isEnabled,
        settings: task.settings,
      );
      updateTask(updatedTask);
    } catch (e) {
      log.LogManager.logError(
        '执行任务时发生异常: ${task.name}, 错误: $e', 'CleanupTaskScheduler');
    }
  }

  /// 内部执行任务的逻辑
  Future<CleanupTaskResult> executeTaskInternal(CleanupTask task) async {
    final startTime = DateTime.now();
    final systemCleanup = cleanup.SystemCleanup();

    try {
      // 创建清理选项，从任务设置中读取配置
      final options = cleanup.CleanupOptions(
        directories: (task.settings['directories'] as List<String>?) ?? [],
        includeSubdirectories:
            task.settings['includeSubdirectories'] as bool? ?? true,
        fileExtensions:
            (task.settings['fileExtensions'] as List<String>?) ?? [],
        fileAgeDays: task.settings['fileAgeDays'] as int? ?? 30,
      );

      switch (task.type) {
        case CleanupTaskType.systemTrash:
          final result = await systemCleanup.cleanupSystemTrash(options);
          return CleanupTaskResult(
            taskId: task.id,
            startTime: startTime,
            endTime: DateTime.now(),
            success: result.success,
            errorMessage: result.errorMessage,
            cleanedFiles: result.cleanedFiles,
            freedSpaceBytes: result.freedSpaceBytes,
          );

        case CleanupTaskType.browserData:
          log.LogManager.logInfo('开始执行浏览器数据清理任务', 'CleanupTaskScheduler');
          try {
            int totalCleanedFiles = 0;
            int totalFreedSpaceBytes = 0;
            
            // 使用已导入的systemCleanup实例
            
            // 从settings获取要清理的浏览器类型和数据类型
            final browserTypes = (task.settings['browserTypes'] as List<String>?) ?? [];
            final settingsDataTypes = (task.settings['dataTypes'] as List<String>?) ?? [];
            
            log.LogManager.logInfo('清理浏览器数据，浏览器类型: $browserTypes, 数据类型: $settingsDataTypes', 'CleanupTaskScheduler');
            
            // 实例化系统清理类
              final systemCleanup = cleanup.SystemCleanup();
              
              // 定义要清理的数据类型
              final dataTypes = [
                cleanup.BrowserDataType.cache,
                cleanup.BrowserDataType.cookies,
                cleanup.BrowserDataType.history
              ];
              
              // 安全地清理Chrome浏览器数据
               try {
                 log.LogManager.logInfo('清理Chrome浏览器数据', 'CleanupTaskScheduler');
                 // 使用try-catch避免systemCleanup可能为null的情况
                 final result = await (systemCleanup?.cleanupBrowserData(
                   cleanup.BrowserType.chrome,
                   dataTypes
                 ) ?? Future.value(null));
                 
                 if (result != null) {
                   totalCleanedFiles += result.cleanedFiles ?? 0;
                   totalFreedSpaceBytes += (result.freedSpaceBytes is int ? result.freedSpaceBytes : (result.freedSpaceBytes as double?)?.toInt() ?? 0);
                   log.LogManager.logInfo(
                     'Chrome浏览器数据清理${result.success ? '成功' : '失败'}，清理了 ${result.cleanedFiles} 个文件，释放空间: ${_formatBytes((result.freedSpaceBytes is int ? result.freedSpaceBytes : (result.freedSpaceBytes as double?)?.toInt() ?? 0))}',
                     'CleanupTaskScheduler'
                   );
                 }
               } catch (e) {
                 log.LogManager.logError('Chrome浏览器数据清理异常: $e', 'CleanupTaskScheduler');
               }
               
               // 安全地清理Edge浏览器数据
               try {
                 log.LogManager.logInfo('清理Edge浏览器数据', 'CleanupTaskScheduler');
                 // 使用try-catch避免systemCleanup可能为null的情况
                 final result = await (systemCleanup?.cleanupBrowserData(
                   cleanup.BrowserType.edge,
                   dataTypes
                 ) ?? Future.value(null));
                 
                 if (result != null) {
                   totalCleanedFiles += result.cleanedFiles ?? 0;
                   totalFreedSpaceBytes += (result.freedSpaceBytes is int ? result.freedSpaceBytes : (result.freedSpaceBytes as double?)?.toInt() ?? 0);
                   log.LogManager.logInfo(
                     'Edge浏览器数据清理${result.success ? '成功' : '失败'}，清理了 ${result.cleanedFiles} 个文件，释放空间: ${_formatBytes((result.freedSpaceBytes is int ? result.freedSpaceBytes : (result.freedSpaceBytes as double?)?.toInt() ?? 0))}',
                     'CleanupTaskScheduler'
                   );
                 }
               } catch (e) {
                 log.LogManager.logError('Edge浏览器数据清理异常: $e', 'CleanupTaskScheduler');
               }
               
               // 安全地清理Firefox浏览器数据
               try {
                 log.LogManager.logInfo('清理Firefox浏览器数据', 'CleanupTaskScheduler');
                 // 使用try-catch避免systemCleanup可能为null的情况
                 final result = await (systemCleanup?.cleanupBrowserData(
                   cleanup.BrowserType.firefox,
                   dataTypes
                 ) ?? Future.value(null));
                 
                 if (result != null) {
                   totalCleanedFiles += result.cleanedFiles ?? 0;
                   totalFreedSpaceBytes += (result.freedSpaceBytes is int ? result.freedSpaceBytes : (result.freedSpaceBytes as double?)?.toInt() ?? 0);
                   log.LogManager.logInfo(
                     'Firefox浏览器数据清理${result.success ? '成功' : '失败'}，清理了 ${result.cleanedFiles} 个文件，释放空间: ${_formatBytes((result.freedSpaceBytes is int ? result.freedSpaceBytes : (result.freedSpaceBytes as double?)?.toInt() ?? 0))}',
                     'CleanupTaskScheduler'
                   );
                 }
               } catch (e) {
                 log.LogManager.logError('Firefox浏览器数据清理异常: $e', 'CleanupTaskScheduler');
               }
              
              // 创建最终结果
               final result = cleanup.CleanupResult(
                 success: totalCleanedFiles > 0,
                 errorMessage: totalCleanedFiles > 0 ? '' : '未能清理任何浏览器数据',
                 cleanedFiles: totalCleanedFiles,
                 freedSpaceBytes: totalFreedSpaceBytes
               );
            
            if (result.success) {
              totalCleanedFiles = result.cleanedFiles;
              totalFreedSpaceBytes = result.freedSpaceBytes;
              log.LogManager.logInfo(
                '浏览器数据清理成功，清理了 ${result.cleanedFiles} 个文件，释放空间: ${_formatBytes(result.freedSpaceBytes)}',
                'CleanupTaskScheduler'
              );
            } else {
              log.LogManager.logError(
                '浏览器数据清理失败: ${result.errorMessage}',
                'CleanupTaskScheduler'
              );
            }
            
            return CleanupTaskResult(
              taskId: task.id,
              startTime: startTime,
              endTime: DateTime.now(),
              success: result.success,
              errorMessage: result.errorMessage,
              cleanedFiles: totalCleanedFiles,
              freedSpaceBytes: totalFreedSpaceBytes,
            );
          } catch (e) {
            log.LogManager.logError('执行浏览器数据清理任务失败: $e', 'CleanupTaskScheduler');
            return CleanupTaskResult(
              taskId: task.id,
              startTime: startTime,
              endTime: DateTime.now(),
              success: false,
              errorMessage: '浏览器数据清理失败: $e',
              cleanedFiles: 0,
              freedSpaceBytes: 0,
            );
          }

        case CleanupTaskType.tempFiles:
          // 为临时文件清理创建安全的目录列表
          final directories = <String>[];
          if (!kIsWeb && platform.Platform != null && platform.Platform.environment != null) {
            try {
              directories.add(platform.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp');
            } catch (e) {
              log.LogManager.logError('无法访问TEMP环境变量: $e', 'CleanupTaskScheduler');
            }
          }
          directories.add('C:\\Windows\\Temp');
          
          final result =
              await systemCleanup.cleanupSystemTrash(cleanup.CleanupOptions(
            directories: directories,
          ));
          return CleanupTaskResult(
            taskId: task.id,
            startTime: startTime,
            endTime: DateTime.now(),
            success: result.success,
            errorMessage: result.errorMessage,
            cleanedFiles: result.cleanedFiles,
            freedSpaceBytes: result.freedSpaceBytes,
          );

        case CleanupTaskType.windowsUpdateCache:
          // 清理Windows更新缓存
          final result =
              await systemCleanup.cleanupSystemTrash(cleanup.CleanupOptions(
            directories: ['C:\\Windows\\SoftwareDistribution\\Download'],
          ));
          return CleanupTaskResult(
            taskId: task.id,
            startTime: startTime,
            endTime: DateTime.now(),
            success: result.success,
            errorMessage: result.errorMessage,
            cleanedFiles: result.cleanedFiles,
            freedSpaceBytes: result.freedSpaceBytes,
          );

        case CleanupTaskType.customDirectory:
          final directories =
              task.settings['directories'] as List<String>? ?? [];
          final result =
              await systemCleanup.cleanupSystemTrash(cleanup.CleanupOptions(
            directories: directories,
            includeSubdirectories:
                task.settings['includeSubdirectories'] ?? true,
            fileExtensions:
                task.settings['fileExtensions'] as List<String>? ?? [],
            fileAgeDays: task.settings['fileAgeDays'] ?? 30,
          ));
          return CleanupTaskResult(
            taskId: task.id,
            startTime: startTime,
            endTime: DateTime.now(),
            success: result.success,
            errorMessage: result.errorMessage,
            cleanedFiles: result.cleanedFiles,
            freedSpaceBytes: result.freedSpaceBytes,
          );
      }
    } catch (e) {
      return CleanupTaskResult(
        taskId: task.id,
        startTime: startTime,
        endTime: DateTime.now(),
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// 检查任务是否应该执行
  bool shouldExecuteTask(CleanupTask task, DateTime now) {
    // 如果任务从未执行过，检查是否到达了计划时间
    if (task.lastRunTime == null) {
      return now.isAfter(task.scheduledTime) ||
          now.isAtSameMomentAs(task.scheduledTime);
    }

    // 根据频率计算下一次执行时间
    DateTime nextRunTime = task.lastRunTime!;

    switch (task.frequency) {
      case CleanupTaskFrequency.daily:
        nextRunTime = nextRunTime.add(const Duration(days: 1));
        break;
      case CleanupTaskFrequency.weekly:
        nextRunTime = nextRunTime.add(const Duration(days: 7));
        break;
      case CleanupTaskFrequency.monthly:
        nextRunTime = DateTime(
            nextRunTime.year,
            nextRunTime.month + 1,
            nextRunTime.day,
            nextRunTime.hour,
            nextRunTime.minute,
            nextRunTime.second,
          );
        break;
      case CleanupTaskFrequency.never:
        // 永不执行
        return false;
    }

    // 检查是否到达了下一次执行时间
    return now.isAfter(nextRunTime) || now.isAtSameMomentAs(nextRunTime);
  }

  /// 加载任务（从存储中）
  /// 加载任务（从存储中）
  List<CleanupTask> loadTasks() {
    try {
      final tasksFilePath = getTasksFilePath();

      if (tasksFilePath != null && tasksFilePath.existsSync()) {
        try {
          final jsonContent = tasksFilePath!.readAsStringSync();
          if (jsonContent.isNotEmpty) {
            final List<dynamic> jsonList = jsonDecode(jsonContent);

            try {
              final List<CleanupTask> loadedTasks = jsonList
                  .map((json) =>
                      CleanupTask.fromMap(json as Map<String, dynamic>))
                  .toList();

              log.LogManager.logInfo(
                  '成功加载 ${loadedTasks.length} 个清理任务', 'CleanupTaskScheduler');
              return loadedTasks;
            } catch (jsonError) {
              log.LogManager.logError(
                '解析任务JSON失败: $jsonError', 'CleanupTaskScheduler');
            }
          }
        } catch (readError) {
          log.LogManager.logError('读取任务文件失败: $readError', 'CleanupTaskScheduler');
        }
      }

      // 创建默认任务列表
      final List<CleanupTask> defaultTasks = [];

      // 每日清理回收站
      final dailyTrashTask = CleanupTask(
        id: 'daily_trash',
        name: '每日回收站清理',
        description: '每日自动清理回收站',
        type: CleanupTaskType.systemTrash,
        frequency: CleanupTaskFrequency.daily,
        scheduledTime: DateTime.now().add(const Duration(minutes: 1)),
        lastRunTime: null,
        isEnabled: true,
        settings: {},
      );
      defaultTasks.add(dailyTrashTask);

      // 每周清理临时文件
      final weeklyTempTask = CleanupTask(
        id: 'weekly_temp',
        name: '每周临时文件清理',
        description: '每周自动清理系统临时文件',
        type: CleanupTaskType.tempFiles,
        frequency: CleanupTaskFrequency.weekly,
        scheduledTime: DateTime.now().subtract(const Duration(days: 7)),
        lastRunTime: null,
        isEnabled: true,
        settings: {},
      );
      defaultTasks.add(weeklyTempTask);

      // 手动保存默认任务
      try {
        tasksFilePath!.parent.createSync(recursive: true);
        final List<Map<String, dynamic>> jsonList =
            defaultTasks.map((task) => task.toMap()).toList();
        final String jsonContent = jsonEncode(jsonList);
        tasksFilePath!.writeAsStringSync(jsonContent);
        log.LogManager.logInfo('已添加并保存默认清理任务', 'CleanupTaskScheduler');
      } catch (saveError) {
        log.LogManager.logError('保存默认任务失败: $saveError', 'CleanupTaskScheduler');
      }

      return defaultTasks;
    } catch (e) {
      log.LogManager.logError('加载清理任务失败: $e', 'CleanupTaskScheduler');
      return [];
    }
  }

  /// 保存任务（到存储中）
  void saveTasks(List<CleanupTask> tasksToSave) {
    try {
      final tasksFilePath = getTasksFilePath();
      tasksFilePath!.parent.createSync(recursive: true);

      // 将任务列表转换为JSON
      final List<Map<String, dynamic>> jsonList =
          tasksToSave.map((task) => task.toMap()).toList();
      final String jsonContent = jsonEncode(jsonList);
      tasksFilePath!.writeAsStringSync(jsonContent);
      log.LogManager.logInfo(
          '成功保存 ${tasksToSave.length} 个清理任务', 'CleanupTaskScheduler');
    } catch (e) {
      log.LogManager.logError('保存清理任务失败: $e', 'CleanupTaskScheduler');
    }
  }

  /// 获取任务文件路径
  platform.File? getTasksFilePath() {
    if (kIsWeb) {
      // Web平台返回null
      return null;
    }
    
    String appDataPath;

    try {
      if (io.Platform.isWindows) {
        appDataPath = '${io.Platform.environment['LOCALAPPDATA'] ?? ''}\\SysMaster\\data';
      } else if (io.Platform.isMacOS) {
        appDataPath = 
          '${io.Platform.environment['HOME'] ?? ''}/Library/Application Support/SysMaster/data';
      } else if (io.Platform.isLinux) {
        appDataPath = '${io.Platform.environment['HOME'] ?? ''}/.local/share/SysMaster/data';
      } else {
        // 对于其他平台，使用当前目录
        appDataPath = 'data';
      }
    } catch (e) {
      // 发生错误时使用默认路径
      appDataPath = 'data';
      log.LogManager.logError('获取应用数据路径失败: $e', 'CleanupTaskScheduler');
    }

    return platform.File('$appDataPath/cleanup_tasks.json');
  }

  // 注意：删除了未使用的浏览器类型解析方法，因为相关枚举类型未定义

  /// 格式化字节数
  String formatBytes(int bytes) {
    return _formatBytes(bytes);
  }
  
  /// 格式化字节大小为人类可读的字符串（内部辅助方法）
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    var i = 0;
    var size = bytes.toDouble();
    
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    
    return '${size.toStringAsFixed(2)} ${suffixes[i]}';
  }
}

// 扩展方法，用于List.firstWhereOrNull
extension ListExtensions<T> on List<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
