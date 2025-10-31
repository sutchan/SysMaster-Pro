import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../modules/log_manager.dart';
import '../modules/system_cleanup.dart';
import '../utils/date_time_util.dart';
import '../models/app_config.dart';

// 注意：使用来自AppConfig的CleanupTaskFrequency枚举

/// 清理任务类型枚举
enum CleanupTaskType {
  systemTrash,       // 系统垃圾清理
  browserData,       // 浏览器数据清理
  tempFiles,         // 临时文件清理
  windowsUpdateCache, // Windows更新缓存清理
  customDirectory,   // 自定义目录清理
}

/// 清理任务类
class CleanupTask {
  final String id;                     // 任务ID
  final String name;                   // 任务名称
  final String description;            // 任务描述
  final CleanupTaskType type;          // 任务类型
  final CleanupTaskFrequency frequency;    // 执行频率
  final DateTime scheduledTime;        // 计划执行时间
  final DateTime? lastRunTime;         // 上次执行时间
  final bool isEnabled;                // 是否启用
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
      default:
        return CleanupTaskType.systemTrash;
    }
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
      default:
        return CleanupTaskFrequency.weekly;
    }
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
  int get executionTime => endTime.millisecondsSinceEpoch - startTime.millisecondsSinceEpoch;
}

/// 清理选项类
class CleanupOptions {
  final bool secureDeletionEnabled;     // 是否启用安全删除
  final int secureDeletionPasses;       // 安全删除覆盖次数
  final List<String> browserTargets;    // 浏览器目标
  final List<String>? directories;      // 要清理的目录
  final bool includeSubdirectories;     // 是否包含子目录
  final List<String>? fileExtensions;   // 文件扩展名
  final int? fileAgeDays;               // 文件年龄（天）

  CleanupOptions({
    this.secureDeletionEnabled = false,
    this.secureDeletionPasses = 1,
    this.browserTargets = const [],
    this.directories,
    this.includeSubdirectories = true,
    this.fileExtensions,
    this.fileAgeDays,
  });
}

/// 清理任务调度器类
class CleanupTaskScheduler {
  static final CleanupTaskScheduler _instance = CleanupTaskScheduler._internal();
  factory CleanupTaskScheduler() => _instance;

  final List<CleanupTask> _tasks = [];
  Timer? _schedulerTimer;
  bool _isRunning = false;
  final Duration _checkInterval = const Duration(minutes: 5); // 每5分钟检查一次任务
  
  // 配置参数
  CleanupOptions? _options;
  TimeOfDay? _scheduledTime;
  CleanupTaskFrequency? _frequency;

  /// 创建清理任务调度器（带配置）
  factory CleanupTaskScheduler.withConfig({
    required CleanupOptions options,
    required CleanupTaskFrequency frequency,
    required TimeOfDay scheduledTime,
  }) {
    final instance = CleanupTaskScheduler();
    instance._options = options;
    instance._frequency = frequency;
    instance._scheduledTime = scheduledTime;
    
    // 初始化时创建或更新任务
    instance._updateTasksFromConfig();
    return instance;
  }

  CleanupTaskScheduler._internal() {
    LogManager.logInfo('清理任务调度器初始化', 'CleanupTaskScheduler');
    // 这里应该加载保存的任务
    _loadTasks();
  }

  /// 更新任务配置
  void _updateTasksFromConfig() {
    if (_options == null || _frequency == null || _scheduledTime == null) {
      LogManager.logWarning('无法更新任务配置，缺少必要的参数', 'CleanupTaskScheduler');
      return;
    }

    // 获取当前日期
    final now = DateTime.now();
    final scheduledDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      _scheduledTime!.hour,
      _scheduledTime!.minute,
    );

    // 创建或更新系统垃圾清理任务
    String taskId = 'configured_system_cleanup';
    CleanupTask? existingTask = _tasks.firstWhereOrNull((task) => task.id == taskId);

    if (existingTask != null) {
      // 更新现有任务
      final updatedTask = CleanupTask(
        id: existingTask.id,
        name: existingTask.name,
        description: existingTask.description,
        type: existingTask.type,
        frequency: _frequency!,
        scheduledTime: scheduledDateTime,
        lastRunTime: existingTask.lastRunTime,
        isEnabled: existingTask.isEnabled,
        settings: existingTask.settings,
      );
      
      // 移除旧任务并添加更新后的任务
      _tasks.remove(existingTask);
      _tasks.add(updatedTask);
      LogManager.logInfo('更新现有清理任务配置', 'CleanupTaskScheduler');
    } else {
      // 创建新任务
      final newTask = CleanupTask(
        id: taskId,
        name: '系统清理任务',
        description: '根据用户配置的频率自动执行系统清理',
        type: CleanupTaskType.systemTrash,
        frequency: _frequency!,
        scheduledTime: scheduledDateTime,
        lastRunTime: null,
        isEnabled: true,
        settings: {
          'secureDeletionEnabled': _options!.secureDeletionEnabled,
          'secureDeletionPasses': _options!.secureDeletionPasses,
        },
      );
      
      _tasks.add(newTask);
      LogManager.logInfo('创建新的清理任务配置', 'CleanupTaskScheduler');
    }

    // 保存更新后的任务
    _saveTasks();
    
    // 确保调度器正在运行
    if (!_isRunning) {
      start();
    }
  }

  /// 更新配置
  void updateConfig({
    required CleanupOptions options,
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
      LogManager.logWarning('无法更新任务：缺少配置参数', 'CleanupTaskScheduler');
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
      settings: {
        'secureDeletionEnabled': _options!.secureDeletionEnabled,
        'secureDeletionPasses': _options!.secureDeletionPasses,
        'browserTargets': _options!.browserTargets,
      },
    );

    // 更新或添加任务
    addTask(mainTask);

    // 如果有浏览器清理目标，创建浏览器清理任务
    if (_options!.browserTargets.isNotEmpty) {
      final browserTask = CleanupTask(
        id: 'browser_cleanup_task',
        name: '浏览器数据清理任务',
        description: '清理指定浏览器的缓存和数据',
        type: CleanupTaskType.browserData,
        frequency: _convertToCleanupFrequency(_frequency!),
        scheduledTime: scheduledDateTime,
        lastRunTime: null,
        isEnabled: true,
        settings: {
          'browsers': _options!.browserTargets,
          'dataTypes': ['cache', 'cookies', 'history'],
        },
      );

      addTask(browserTask);
    }
  }

  // 不再需要转换频率枚举，直接使用CleanupTaskFrequency枚举

  /// 启动调度器
  void start() {
    if (_isRunning) return;

    _isRunning = true;
    LogManager.logInfo('清理任务调度器启动', 'CleanupTaskScheduler');

    // 立即检查一次任务
    _checkTasks();

    // 设置定期检查
    _schedulerTimer = Timer.periodic(_checkInterval, (_) => _checkTasks());
  }

  /// 停止调度器
  void stop() {
    if (!_isRunning) return;

    _schedulerTimer?.cancel();
    _isRunning = false;
    LogManager.logInfo('清理任务调度器停止', 'CleanupTaskScheduler');
  }

  /// 添加任务
  void addTask(CleanupTask task) {
    _tasks.removeWhere((t) => t.id == task.id);
    _tasks.add(task);
    _saveTasks();
    LogManager.logInfo('添加清理任务: ${task.name}', 'CleanupTaskScheduler');
  }

  /// 更新任务
  void updateTask(CleanupTask task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      _saveTasks();
      LogManager.logInfo('更新清理任务: ${task.name}', 'CleanupTaskScheduler');
    }
  }

  /// 删除任务
  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    _saveTasks();
    LogManager.logInfo('删除清理任务: $taskId', 'CleanupTaskScheduler');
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

  /// 手动执行任务
  Future<CleanupTaskResult> executeTask(CleanupTask task) async {
    final startTime = DateTime.now();
    LogManager.logInfo('手动执行任务: ${task.name}', 'CleanupTaskScheduler');

    try {
      final result = await _executeTaskInternal(task);
      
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

      return result;
    } catch (e) {
      LogManager.logError('执行任务失败: ${task.name}, 错误: $e', 'CleanupTaskScheduler');
      return CleanupTaskResult(
        taskId: task.id,
        startTime: startTime,
        endTime: DateTime.now(),
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// 检查任务并执行到期的任务
  void _checkTasks() {
    if (!_isRunning) return;

    final now = DateTime.now();
    LogManager.logDebug('检查到期任务', 'CleanupTaskScheduler');

    for (final task in _tasks) {
      if (!task.isEnabled) continue;

      // 检查任务是否应该执行
      if (_shouldExecuteTask(task, now)) {
        // 异步执行任务，避免阻塞定时器
        _executeTask(task);
      }
    }
  }

  /// 执行任务
  Future<void> _executeTask(CleanupTask task) async {
    try {
      final result = await _executeTaskInternal(task);
      
      if (result.success) {
        LogManager.logInfo(
          '任务执行成功: ${task.name}, 清理了 ${result.cleanedFiles} 个文件，释放 ${_formatBytes(result.freedSpaceBytes)}',
          'CleanupTaskScheduler',
        );
      } else {
        LogManager.logError(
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
      LogManager.logError('执行任务时发生异常: ${task.name}, 错误: $e', 'CleanupTaskScheduler');
    }
  }

  /// 内部执行任务的逻辑
  Future<CleanupTaskResult> _executeTaskInternal(CleanupTask task) async {
    final startTime = DateTime.now();
    final systemCleanup = SystemCleanup();
    
    try {
      // 创建清理选项，从任务设置中读取配置
      final secureDeletionEnabled = task.settings['secureDeletionEnabled'] as bool? ?? false;
      final secureDeletionPasses = task.settings['secureDeletionPasses'] as int? ?? 1;
      
      final options = CleanupOptions(
        secureDeletionEnabled: secureDeletionEnabled,
        secureDeletionPasses: secureDeletionPasses,
        directories: task.settings['directories'] as List<String>?,
        includeSubdirectories: task.settings['includeSubdirectories'] as bool? ?? true,
        fileExtensions: task.settings['fileExtensions'] as List<String>?,
        fileAgeDays: task.settings['fileAgeDays'] as int?,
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
          // 清理浏览器数据
          final browsers = task.settings['browsers'] as List<String>? ?? [];
          final dataTypes = task.settings['dataTypes'] as List<String>? ?? ['cache'];
          
          int totalCleaned = 0;
          int totalFreed = 0;
          
          for (final browserStr in browsers) {
            final browserType = _parseBrowserType(browserStr);
            final dataTypeList = dataTypes.map(_parseBrowserDataType).toList();
            
            final result = await systemCleanup.cleanupBrowserData(browserType, dataTypeList, options);
            totalCleaned += result.cleanedFiles;
            totalFreed += result.freedSpaceBytes;
          }
          
          return CleanupTaskResult(
            taskId: task.id,
            startTime: startTime,
            endTime: DateTime.now(),
            success: true,
            cleanedFiles: totalCleaned,
            freedSpaceBytes: totalFreed,
          );
          
        case CleanupTaskType.tempFiles:
          final result = await systemCleanup.cleanupSystemTrash(CleanupOptions(
            directories: [
              Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp',
              'C:\\Windows\\Temp',
            ],
            secureDeletionEnabled: secureDeletionEnabled,
            secureDeletionPasses: secureDeletionPasses,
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
          final result = await systemCleanup.cleanupSystemTrash(CleanupOptions(
            directories: ['C:\\Windows\\SoftwareDistribution\\Download'],
            secureDeletionEnabled: secureDeletionEnabled,
            secureDeletionPasses: secureDeletionPasses,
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
          final directories = task.settings['directories'] as List<String>? ?? [];
          final result = await systemCleanup.cleanupSystemTrash(CleanupOptions(
            directories: directories,
            includeSubdirectories: task.settings['includeSubdirectories'] ?? true,
            fileExtensions: task.settings['fileExtensions'] as List<String>? ?? [],
            fileAgeDays: task.settings['fileAgeDays'] ?? 30,
            secureDeletionEnabled: secureDeletionEnabled,
            secureDeletionPasses: secureDeletionPasses,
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
          
        default:
          throw Exception('未知的任务类型: ${task.type}');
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
  bool _shouldExecuteTask(CleanupTask task, DateTime now) {
    // 如果任务从未执行过，检查是否到达了计划时间
    if (task.lastRunTime == null) {
      return now.isAfter(task.scheduledTime) || now.isAtSameMomentAs(task.scheduledTime);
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
        break;
    }

    // 检查是否到达了下一次执行时间
    return now.isAfter(nextRunTime) || now.isAtSameMomentAs(nextRunTime);
  }

  /// 加载任务（从存储中）
  void _loadTasks() {
    try {
      final tasksFile = _getTasksFilePath();
      
      // 检查文件是否存在
      if (tasksFile.existsSync()) {
        LogManager.logInfo('从文件加载清理任务', 'CleanupTaskScheduler');
        
        // 读取文件内容
        final jsonContent = tasksFile.readAsStringSync();
        if (jsonContent.isNotEmpty) {
          try {
            final List<dynamic> jsonList = jsonDecode(jsonContent);
            final loadedTasks = jsonList
                .map((json) => CleanupTask.fromMap(json as Map<String, dynamic>))
                .toList();
            
            _tasks.clear();
            _tasks.addAll(loadedTasks);
            LogManager.logInfo('成功加载 ${_tasks.length} 个清理任务', 'CleanupTaskScheduler');
            return;
          } catch (jsonError) {
            LogManager.logError('解析任务数据失败: $jsonError', 'CleanupTaskScheduler');
          }
        }
      } else {
        LogManager.logInfo('任务文件不存在，将使用默认配置', 'CleanupTaskScheduler');
      }
      
      // 如果没有配置，则使用默认任务
      if (_options == null || _frequency == null || _scheduledTime == null) {
        LogManager.logInfo('使用默认清理任务配置', 'CleanupTaskScheduler');
        
        // 每天清理系统垃圾
        final dailyTrashTask = CleanupTask(
          id: 'daily_trash',
          name: '每日系统垃圾清理',
          description: '每天自动清理系统临时文件和缓存',
          type: CleanupTaskType.systemTrash,
          frequency: CleanupTaskFrequency.daily,
          scheduledTime: DateTime.now().subtract(const Duration(days: 1)), // 设置为昨天，以便立即执行
          lastRunTime: null,
          isEnabled: true,
        );
        _tasks.add(dailyTrashTask);

        // 每周清理浏览器缓存
        final weeklyBrowserTask = CleanupTask(
          id: 'weekly_browser',
          name: '每周浏览器缓存清理',
          description: '每周自动清理Chrome和Edge浏览器缓存',
          type: CleanupTaskType.browserData,
          frequency: CleanupTaskFrequency.weekly,
          scheduledTime: DateTime.now().subtract(const Duration(days: 7)), // 设置为上周，以便立即执行
          lastRunTime: null,
          isEnabled: true,
          settings: {
            'browsers': ['chrome', 'edge'],
            'dataTypes': ['cache'],
          },
        );
        _tasks.add(weeklyBrowserTask);
        
        // 保存默认任务
        _saveTasks();
      }
    } catch (e) {
      LogManager.logError('加载清理任务失败: $e', 'CleanupTaskScheduler');
    }
  }

  /// 保存任务（到存储中）
  void _saveTasks() {
    try {
      final tasksFile = _getTasksFilePath();
      
      // 确保目录存在
      tasksFile.parent.createSync(recursive: true);
      
      // 将任务列表转换为JSON
      final jsonList = _tasks.map((task) => task.toMap()).toList();
      final jsonContent = jsonEncode(jsonList, indent: '  ');
      
      // 写入文件
      tasksFile.writeAsStringSync(jsonContent);
      LogManager.logInfo('成功保存 ${_tasks.length} 个清理任务', 'CleanupTaskScheduler');
    } catch (e) {
      LogManager.logError('保存清理任务失败: $e', 'CleanupTaskScheduler');
    }
  }
  
  /// 获取任务文件路径
  File _getTasksFilePath() {
    String appDataPath;
    
    if (Platform.isWindows) {
      appDataPath = '${Platform.environment['LOCALAPPDATA']}\SysMaster\data';
    } else if (Platform.isMacOS) {
      appDataPath = '${Platform.environment['HOME']}/Library/Application Support/SysMaster/data';
    } else if (Platform.isLinux) {
      appDataPath = '${Platform.environment['HOME']}/.local/share/SysMaster/data';
    } else {
      // 对于其他平台，使用当前目录
      appDataPath = 'data';
    }
    
    return File('$appDataPath/cleanup_tasks.json');
  }

  /// 解析浏览器类型
  BrowserType _parseBrowserType(String browserStr) {
    switch (browserStr.toLowerCase()) {
      case 'chrome':
        return BrowserType.chrome;
      case 'edge':
        return BrowserType.edge;
      case 'firefox':
        return BrowserType.firefox;
      case 'opera':
        return BrowserType.opera;
      case 'ie':
      case 'internetexplorer':
        return BrowserType.internetExplorer;
      default:
        return BrowserType.chrome;
    }
  }

  /// 解析浏览器数据类型
  BrowserDataType _parseBrowserDataType(String dataTypeStr) {
    switch (dataTypeStr.toLowerCase()) {
      case 'cache':
        return BrowserDataType.cache;
      case 'cookies':
        return BrowserDataType.cookies;
      case 'history':
        return BrowserDataType.history;
      case 'downloads':
        return BrowserDataType.downloads;
      case 'formdata':
        return BrowserDataType.formData;
      case 'passwords':
        return BrowserDataType.passwords;
      default:
        return BrowserDataType.cache;
    }
  }

  /// 格式化字节数
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    else if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    else if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    else return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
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