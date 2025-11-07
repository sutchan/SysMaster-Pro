import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
// ʹ����������ȷ��Webƽ̨������
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
// Ϊ��Webƽ̨����dart:io��Ϊio
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:flutter/material.dart';
import 'log_manager.dart';
import './system_cleanup.dart' as cleanup;
import '../models/app_config.dart' show CleanupTaskFrequency;

// ע�⣺ʹ������AppConfig��CleanupTaskFrequencyö��

/// ������������ö��
enum CleanupTaskType {
  systemTrash, // ϵͳ��������
  browserData, // �������������
  tempFiles, // ��ʱ�ļ�����
  windowsUpdateCache, // Windows���»�������
  customDirectory, // �Զ���Ŀ¼����
}

/// ����������
class CleanupTask {
  final String id; // ����ID
  final String name; // ��������
  final String description; // ��������
  final CleanupTaskType type; // ��������
  final CleanupTaskFrequency frequency; // ִ��Ƶ��
  final DateTime scheduledTime; // �ƻ�ִ��ʱ��
  final DateTime? lastRunTime; // �ϴ�ִ��ʱ��
  final bool isEnabled; // �Ƿ�����
  final Map<String, dynamic> settings; // �������ã�ȡ�����������ͣ�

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

  /// ת��Ϊӳ��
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

  /// ��ӳ�䴴��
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

  /// ������������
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

  /// ����Ƶ��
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
    // Ĭ�Ϸ���weekly
    return CleanupTaskFrequency.weekly;
  }
}

/// ��������ִ�н����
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

  /// ִ��ʱ�䣨���룩
  int get executionTime =>
      endTime.millisecondsSinceEpoch - startTime.millisecondsSinceEpoch;
}

/// ���������������
class CleanupTaskScheduler {
  // ����ʵ��
  static final CleanupTaskScheduler _instance =
      CleanupTaskScheduler._internal();
  factory CleanupTaskScheduler() => _instance;

  // ���Ա����
  Timer? _schedulerTimer;
  bool _isRunning = false;
  final Duration _checkInterval = const Duration(minutes: 5); // ÿ5���Ӽ��һ������

  // ���ò���
  cleanup.CleanupOptions? _options;
  TimeOfDay? _scheduledTime;
  CleanupTaskFrequency? _frequency;
  late List<CleanupTask> _tasks;

  CleanupTaskScheduler._internal() {
    LogManager.logInfo('���������������ʼ��', 'CleanupTaskScheduler');
    _tasks = loadTasks();
  }

  /// ������������������������ã�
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

  /// ������������
  /// ��������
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

  /// �������ø�������
  void _updateTasksFromConfig() {
    if (_options == null || _frequency == null || _scheduledTime == null) {
      LogManager.logWarning('�޷���������ȱ�����ò���', 'CleanupTaskScheduler');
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

    // ��������������
    final mainTask = CleanupTask(
      id: 'main_cleanup_task',
      name: '�Զ���������',
      description: '�����û�����ִ��ϵͳ����',
      type: CleanupTaskType.systemTrash,
      frequency: _convertToCleanupFrequency(_frequency!),
      scheduledTime: scheduledDateTime,
      lastRunTime: null,
      isEnabled: true,
      settings: {},
    );

    // ���»���������
    addTask(mainTask);
  }

  /// ת��Ƶ������
  CleanupTaskFrequency _convertToCleanupFrequency(
      CleanupTaskFrequency frequency) {
    return frequency;
  }

  /// ����������
  void start() {
    if (_isRunning) return;

    _isRunning = true;
    LogManager.logInfo('�����������������', 'CleanupTaskScheduler');

    // �������һ������
    checkTasks();

    // ���ö��ڼ��
    _schedulerTimer = Timer.periodic(_checkInterval, (_) => checkTasks());
  }

  /// ֹͣ������
  void stop() {
    if (!_isRunning) return;

    _schedulerTimer?.cancel();
    _isRunning = false;
    LogManager.logInfo('�������������ֹͣ', 'CleanupTaskScheduler');
  }

  /// ��������
  /// 添加任务
  void addTask(CleanupTask task) {
    // 检查任务是否存在并更新其下次运行时间
    CleanupTask? existingTask = _tasks.firstWhereOrNull(
      (t) => t.id == task.id,
    );

    if (existingTask != null) {
      // 更新现有任务
      int index = _tasks.indexOf(existingTask);
      _tasks[index] = task;
    } else {
      // 添加新任务
      _tasks.add(task);
    }
    saveTasks(_tasks);
    LogManager.logInfo('添加清理任务: ${task.name}', 'CleanupTaskScheduler');
  }

  /// ��������
  void updateTask(CleanupTask task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      saveTasks(_tasks);
      LogManager.logInfo('������������: ${task.name}', 'CleanupTaskScheduler');
    }
  }

  /// ɾ������
  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    saveTasks(_tasks);
    LogManager.logInfo('ɾ����������: $taskId', 'CleanupTaskScheduler');
  }

  /// ��ȡ��������
  List<CleanupTask> getAllTasks() {
    return List.from(_tasks);
  }

  /// ��ȡ���õ�����
  List<CleanupTask> getEnabledTasks() {
    return _tasks.where((task) => task.isEnabled).toList();
  }

  /// ��ȡָ��ID������
  CleanupTask? getTaskById(String taskId) {
    // 直接返回结果，不需要额外的null检查
    return _tasks.firstWhereOrNull((task) => task.id == taskId);
  }

  /// �������ִ�е��ڵ�����
  void checkTasks() {
    if (!_isRunning) return;

    final now = DateTime.now();
    LogManager.logDebug('��鵽������', 'CleanupTaskScheduler');

    for (final task in _tasks) {
      if (!task.isEnabled) continue;

      // ��������Ƿ�Ӧ��ִ��
      if (shouldExecuteTask(task, now)) {
        // �첽ִ�����񣬱���������ʱ��
        executeTask(task);
      }
    }
  }

  /// ִ������
  Future<void> executeTask(CleanupTask task) async {
    try {
      final result = await executeTaskInternal(task);

      if (result.success) {
        LogManager.logInfo(
          '����ִ�гɹ�: ${task.name}, ������ ${result.cleanedFiles} ���ļ����ͷ� ${formatBytes(result.freedSpaceBytes)}',
          'CleanupTaskScheduler',
        );
      } else {
        LogManager.logError(
          '����ִ��ʧ��: ${task.name}, ����: ${result.errorMessage}',
          'CleanupTaskScheduler',
        );
      }

      // ����������ϴ�ִ��ʱ��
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
      LogManager.logError(
          'ִ������ʱ�����쳣: ${task.name}, ����: $e', 'CleanupTaskScheduler');
    }
  }

  /// �ڲ�ִ��������߼�
  Future<CleanupTaskResult> executeTaskInternal(CleanupTask task) async {
    final startTime = DateTime.now();
    final systemCleanup = cleanup.SystemCleanup();

    try {
      // ��������ѡ������������ж�ȡ����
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
          LogManager.logInfo('��ʼִ�������������������', 'CleanupTaskScheduler');
          try {
            int totalCleanedFiles = 0;
            int totalFreedSpaceBytes = 0;

            // ʹ���ѵ����systemCleanupʵ��

            // ��settings��ȡҪ��������������ͺ���������
            final browserTypes =
                (task.settings['browserTypes'] as List<String>?) ?? [];
            final settingsDataTypes =
                (task.settings['dataTypes'] as List<String>?) ?? [];

            LogManager.logInfo(
                '������������ݣ����������: $browserTypes, ��������: $settingsDataTypes',
                'CleanupTaskScheduler');

            // ʵ����ϵͳ������
            final systemCleanup = cleanup.SystemCleanup();

            // ����Ҫ��������������
            final dataTypes = [
              cleanup.BrowserDataType.cache,
              cleanup.BrowserDataType.cookies,
              cleanup.BrowserDataType.history
            ];

            /// 处理浏览器清理结果
            void processBrowserCleanupResult(
                String browserName, dynamic result) {
              if (result != null) {
                final cleanedFiles =
                    (result.cleanedFiles as num?)?.toInt() ?? 0;
                totalCleanedFiles += cleanedFiles;
                final freedSpace =
                    (result.freedSpaceBytes as num?)?.toInt() ?? 0;
                totalFreedSpaceBytes += freedSpace;
                final isSuccess = result.success == true;
                LogManager.logInfo(
                    '$browserName清理${isSuccess ? '成功' : '失败'}，清理 $cleanedFiles 个文件，释放空间: ${_formatBytes(freedSpace)}',
                    'CleanupTaskScheduler');
              }
            }

            // 处理Chrome浏览器数据清理
            try {
              if (browserTypes.contains('chrome')) {
                LogManager.logInfo('开始清理Chrome浏览器数据', 'CleanupTaskScheduler');
                final result = await systemCleanup.cleanupBrowserData(
                  cleanup.BrowserType.chrome,
                  dataTypes,
                );
                processBrowserCleanupResult('Chrome', result);
              }
            } catch (e) {
              LogManager.logError(
                  'Chrome浏览器数据清理失败: $e', 'CleanupTaskScheduler');
            }

            // 处理Edge浏览器数据清理
            try {
              if (browserTypes.contains('edge')) {
                LogManager.logInfo('开始清理Edge浏览器数据', 'CleanupTaskScheduler');
                final result = await systemCleanup.cleanupBrowserData(
                  cleanup.BrowserType.edge,
                  dataTypes,
                );
                processBrowserCleanupResult('Edge', result);
              }
            } catch (e) {
              LogManager.logError('Edge浏览器数据清理失败: $e', 'CleanupTaskScheduler');
            }

            // 处理Firefox浏览器数据清理
            try {
              if (browserTypes.contains('firefox')) {
                LogManager.logInfo('开始清理Firefox浏览器数据', 'CleanupTaskScheduler');
                final result = await systemCleanup.cleanupBrowserData(
                  cleanup.BrowserType.firefox,
                  dataTypes,
                );
                processBrowserCleanupResult('Firefox', result);
              }
            } catch (e) {
              LogManager.logError(
                  'Firefox浏览器数据清理失败: $e', 'CleanupTaskScheduler');
            }

            // �������ս��
            final result = cleanup.CleanupResult(
                success: totalCleanedFiles > 0,
                errorMessage: totalCleanedFiles > 0 ? '' : '未能清理任何浏览器数据',
                cleanedFiles: totalCleanedFiles,
                freedSpaceBytes: totalFreedSpaceBytes);

            if (result.success) {
              totalCleanedFiles = result.cleanedFiles;
              totalFreedSpaceBytes = result.freedSpaceBytes;
              LogManager.logInfo(
                  '浏览器数据清理成功，清理 ${result.cleanedFiles} 个文件，释放空间: ${_formatBytes(result.freedSpaceBytes)}',
                  'CleanupTaskScheduler');
            } else {
              LogManager.logError(
                  '浏览器数据清理失败: ${result.errorMessage}', 'CleanupTaskScheduler');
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
            LogManager.logError('执行清理任务时发生错误: $e', 'CleanupTaskScheduler');
            return CleanupTaskResult(
              taskId: task.id,
              startTime: startTime,
              endTime: DateTime.now(),
              success: false,
              errorMessage: '�������������ʧ��: $e',
              cleanedFiles: 0,
              freedSpaceBytes: 0,
            );
          }

        case CleanupTaskType.tempFiles:
          // Ϊ��ʱ�ļ�����������ȫ��Ŀ¼�б�
          final directories = <String>[];
          if (!kIsWeb) {
            try {
              directories.add(
                  platform.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp');
            } catch (e) {
              LogManager.logError('无法获取TEMP环境变量: $e', 'CleanupTaskScheduler');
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

  /// ��������Ƿ�Ӧ��ִ��
  bool shouldExecuteTask(CleanupTask task, DateTime now) {
    // ��������δִ�й�������Ƿ񵽴��˼ƻ�ʱ��
    if (task.lastRunTime == null) {
      return now.isAfter(task.scheduledTime) ||
          now.isAtSameMomentAs(task.scheduledTime);
    }

    // ����Ƶ�ʼ�����һ��ִ��ʱ��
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
        // ����ִ��
        return false;
    }

    // ����Ƿ񵽴�����һ��ִ��ʱ��
    return now.isAfter(nextRunTime) || now.isAtSameMomentAs(nextRunTime);
  }

  /// 加载任务（从存储中）
  List<CleanupTask> loadTasks() {
    try {
      final tasksFilePath = getTasksFilePath();

      if (tasksFilePath != null && tasksFilePath.existsSync()) {
        try {
          final jsonContent = tasksFilePath.readAsStringSync();
          if (jsonContent.isNotEmpty) {
            final List<dynamic> jsonList = jsonDecode(jsonContent);

            try {
              final List<CleanupTask> loadedTasks = jsonList
                  .map((json) =>
                      CleanupTask.fromMap(json as Map<String, dynamic>))
                  .toList();

              LogManager.logInfo(
                  '成功加载 ${loadedTasks.length} 个清理任务', 'CleanupTaskScheduler');
              return loadedTasks;
            } catch (jsonError) {
              LogManager.logError(
                  '解析任务JSON失败: $jsonError', 'CleanupTaskScheduler');
            }
          }
        } catch (readError) {
          LogManager.logError('读取任务文件失败: $readError', 'CleanupTaskScheduler');
        }
      }

      // ����Ĭ�������б�
      final List<CleanupTask> defaultTasks = [];

      // 每日清理回收站
      final dailyTrashTask = CleanupTask(
        id: 'daily_trash',
        name: '每日清理回收站',
        description: '每天自动清理系统回收站',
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

      // 尝试保存默认任务
      try {
        if (tasksFilePath != null) {
          tasksFilePath.parent.createSync(recursive: true);
          final List<Map<String, dynamic>> jsonList =
              defaultTasks.map((task) => task.toMap()).toList();
          final String jsonContent = jsonEncode(jsonList);
          tasksFilePath.writeAsStringSync(jsonContent);
          LogManager.logInfo('成功保存默认清理任务', 'CleanupTaskScheduler');
        }
      } catch (saveError) {
        LogManager.logError('保存默认任务失败: $saveError', 'CleanupTaskScheduler');
      }

      return defaultTasks;
    } catch (e) {
      LogManager.logError('加载任务失败: $e', 'CleanupTaskScheduler');
      return [];
    }
  }

  /// 保存任务（到存储中）
  void saveTasks(List<CleanupTask> tasksToSave) {
    try {
      final tasksFilePath = getTasksFilePath();
      if (tasksFilePath != null) {
        tasksFilePath.parent.createSync(recursive: true);

        // 将任务列表转换为JSON
        final List<Map<String, dynamic>> jsonList =
            tasksToSave.map((task) => task.toMap()).toList();
        final String jsonContent = jsonEncode(jsonList);
        tasksFilePath.writeAsStringSync(jsonContent);
        LogManager.logInfo(
            '成功保存 ${tasksToSave.length} 个清理任务', 'CleanupTaskScheduler');
      }
    } catch (e) {
      LogManager.logError('保存任务失败: $e', 'CleanupTaskScheduler');
    }
  }

  /// ��ȡ�����ļ�·��
  platform.File? getTasksFilePath() {
    if (kIsWeb) {
      // Webƽ̨����null
      return null;
    }

    String appDataPath;

    try {
      if (io.Platform.isWindows) {
        appDataPath =
            '${io.Platform.environment['LOCALAPPDATA'] ?? ''}\\SysMaster\\data';
      } else if (io.Platform.isMacOS) {
        appDataPath =
            '${io.Platform.environment['HOME'] ?? ''}/Library/Application Support/SysMaster/data';
      } else if (io.Platform.isLinux) {
        appDataPath =
            '${io.Platform.environment['HOME'] ?? ''}/.local/share/SysMaster/data';
      } else {
        // ��������ƽ̨��ʹ�õ�ǰĿ¼
        appDataPath = 'data';
      }
    } catch (e) {
      // ��������ʱʹ��Ĭ��·��
      appDataPath = 'data';
      LogManager.logError('获取应用数据路径失败: $e', 'CleanupTaskScheduler');
    }

    return platform.File('$appDataPath/cleanup_tasks.json');
  }

  // ע�⣺ɾ����δʹ�õ���������ͽ�����������Ϊ���ö������δ����

  /// ��ʽ���ֽ���
  String formatBytes(int bytes) {
    return _formatBytes(bytes);
  }

  /// ��ʽ���ֽڴ�СΪ����ɶ����ַ������ڲ�����������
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

/// 为List扩展firstWhereOrNull方法
extension ListExtensions<T> on List<T> {
  /// 查找列表中第一个满足条件的元素，如果没有找到则返回null
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
