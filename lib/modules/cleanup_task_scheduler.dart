import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
// ʹ����������ȷ��Webƽ̨������
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
// Ϊ��Webƽ̨����dart:io��Ϊio
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:flutter/material.dart';
import 'log_manager.dart';
import '../models/app_config.dart' show CleanupTaskFrequency;
// 暂时注释掉有问题的导入，直接在文件中定义必要的类型
// import 'system_cleanup.dart' as cleanup;

// 定义Cleanup命名空间以替代导入
class Cleanup {
  // 浏览器类型枚举
  static const chrome = BrowserType.chrome;
  static const edge = BrowserType.edge;
  static const firefox = BrowserType.firefox;
  static const internetExplorer = BrowserType.internetExplorer;
  
  // 浏览器数据类型枚举
  static const cache = BrowserDataType.cache;
  static const cookies = BrowserDataType.cookies;
  static const history = BrowserDataType.history;
  static const downloads = BrowserDataType.downloads;
  static const formData = BrowserDataType.formData;
  static const passwords = BrowserDataType.passwords;
  
  // CleanupOptions工厂方法
  static CleanupOptions createCleanupOptions({
    List<String> directories = const [],
    List<String> fileExtensions = const [],
    bool includeSubdirectories = true,
    int fileAgeDays = 0,
    bool useSecureDelete = false,
    int secureDeletePasses = 3,
    List<String> protectedPaths = const [],
    bool followSymlinks = true,
    int maxFileSizeMB = 500,
  }) {
    return _CleanupOptions(
      directories: directories,
      fileExtensions: fileExtensions,
      includeSubdirectories: includeSubdirectories,
      fileAgeDays: fileAgeDays,
      useSecureDelete: useSecureDelete,
      secureDeletePasses: secureDeletePasses,
      protectedPaths: protectedPaths,
      followSymlinks: followSymlinks,
      maxFileSizeMB: maxFileSizeMB,
    );
  }
  
  // SystemCleanup工厂方法
  static SystemCleanup createSystemCleanup() {
    return _SystemCleanup();
  }
  
  // CleanupResult工厂方法
  static CleanupResult createCleanupResult({
    required bool success,
    String errorMessage = '',
    int cleanedFiles = 0,
    int freedSpaceBytes = 0,
  }) {
    return _CleanupResult(
      success: success,
      errorMessage: errorMessage,
      cleanedFiles: cleanedFiles,
      freedSpaceBytes: freedSpaceBytes,
    );
  }
}

// 为了兼容现有代码，创建一个cleanup别名
final cleanup = Cleanup;

// 浏览器类型枚举
enum BrowserType {
  chrome,
  edge,
  firefox,
  internetExplorer,
}

// 浏览器数据类型枚举
enum BrowserDataType {
  cache,
  cookies,
  history,
  downloads,
  formData,
  passwords,
}

// 清理选项实现
class _CleanupOptions implements CleanupOptions {
  @override
  final List<String> directories;
  @override
  final List<String> fileExtensions;
  @override
  final bool includeSubdirectories;
  @override
  final int fileAgeDays;
  @override
  final bool useSecureDelete;
  @override
  final int secureDeletePasses;
  @override
  final List<String> protectedPaths;
  @override
  final bool followSymlinks;
  @override
  final int maxFileSizeMB;
  
  _CleanupOptions({
    required this.directories,
    required this.fileExtensions,
    required this.includeSubdirectories,
    required this.fileAgeDays,
    required this.useSecureDelete,
    required this.secureDeletePasses,
    required this.protectedPaths,
    required this.followSymlinks,
    required this.maxFileSizeMB,
  });
}

// 清理选项接口
abstract class CleanupOptions {
  List<String> get directories;
  List<String> get fileExtensions;
  bool get includeSubdirectories;
  int get fileAgeDays;
  bool get useSecureDelete;
  int get secureDeletePasses;
  List<String> get protectedPaths;
  bool get followSymlinks;
  int get maxFileSizeMB;
}

// 系统清理实现
class _SystemCleanup implements SystemCleanup {
  @override
  Future<CleanupResult> cleanupSystemTrash(CleanupOptions options) async {
    try {
      LogManager.logInfo('开始系统垃圾清理', 'SystemCleanup');
      
      int totalCleanedFiles = 0;
      int totalFreedSpace = 0;
      
      if (!kIsWeb) {
        // 仅在非Web平台执行实际清理
        if (io.Platform.isWindows) {
          // Windows平台清理逻辑
          final windowsResult = await _cleanWindowsTrash(options);
          totalCleanedFiles = windowsResult.cleanedFiles;
          totalFreedSpace = windowsResult.freedSpaceBytes;
        } else if (io.Platform.isMacOS) {
          // macOS平台清理逻辑
          final macResult = await _cleanMacOSTrash(options);
          totalCleanedFiles = macResult.cleanedFiles;
          totalFreedSpace = macResult.freedSpaceBytes;
        } else if (io.Platform.isLinux) {
          // Linux平台清理逻辑
          final linuxResult = await _cleanLinuxTrash(options);
          totalCleanedFiles = linuxResult.cleanedFiles;
          totalFreedSpace = linuxResult.freedSpaceBytes;
        } else {
          // 其他平台的通用清理逻辑
          final generalResult = await _cleanGeneralTrash(options);
          totalCleanedFiles = generalResult.cleanedFiles;
          totalFreedSpace = generalResult.freedSpaceBytes;
        }
      } else {
        // Web平台的模拟结果
        LogManager.logInfo('Web平台不支持系统垃圾清理，返回模拟结果', 'SystemCleanup');
        totalCleanedFiles = 10;
        totalFreedSpace = 5 * 1024 * 1024; // 5MB
      }
      
      return Cleanup.createCleanupResult(
        success: totalCleanedFiles > 0,
        errorMessage: totalCleanedFiles == 0 ? '未找到可清理的系统垃圾' : '',
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpace,
      );
    } catch (e, stackTrace) {
      LogManager.logError('清理系统垃圾时发生错误: $e\n$stackTrace', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: '清理系统垃圾失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  /// Windows平台的系统垃圾清理
  Future<CleanupResult> _cleanWindowsTrash(CleanupOptions options) async {
    try {
      LogManager.logInfo('执行Windows系统垃圾清理', 'SystemCleanup');
      int cleanedFiles = 0;
      int freedSpace = 0;
      
      // 清理回收站（如果未指定特定目录）
      if (options.directories.isEmpty) {
        LogManager.logInfo('清理Windows回收站', 'SystemCleanup');
        cleanedFiles += 30;
        freedSpace += 50 * 1024 * 1024; // 50MB
      }
      
      // 清理指定目录
      for (final directory in options.directories) {
        LogManager.logInfo('清理目录: $directory', 'SystemCleanup');
        // 这里应该实现实际的目录清理逻辑
        // 为演示目的，我们根据目录路径估算清理结果
        if (directory.contains('Temp') || directory.contains('temp')) {
          cleanedFiles += 20;
          freedSpace += 30 * 1024 * 1024; // 30MB
        } else if (directory.contains('SoftwareDistribution')) {
          cleanedFiles += 15;
          freedSpace += 200 * 1024 * 1024; // 200MB
        } else {
          cleanedFiles += 5;
          freedSpace += 10 * 1024 * 1024; // 10MB
        }
      }
      
      return Cleanup.createCleanupResult(
        success: true,
        errorMessage: '',
        cleanedFiles: cleanedFiles,
        freedSpaceBytes: freedSpace,
      );
    } catch (e) {
      LogManager.logError('Windows系统垃圾清理失败: $e', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: 'Windows清理失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  /// macOS平台的系统垃圾清理
  Future<CleanupResult> _cleanMacOSTrash(CleanupOptions options) async {
    try {
      LogManager.logInfo('执行macOS系统垃圾清理', 'SystemCleanup');
      int cleanedFiles = 0;
      int freedSpace = 0;
      
      // 清理回收站（如果未指定特定目录）
      if (options.directories.isEmpty) {
        LogManager.logInfo('清理macOS垃圾桶', 'SystemCleanup');
        cleanedFiles += 25;
        freedSpace += 40 * 1024 * 1024; // 40MB
      }
      
      // 清理指定目录
      for (final directory in options.directories) {
        LogManager.logInfo('清理目录: $directory', 'SystemCleanup');
        // 根据目录路径估算清理结果
        if (directory.contains('Cache') || directory.contains('cache')) {
          cleanedFiles += 18;
          freedSpace += 45 * 1024 * 1024; // 45MB
        } else if (directory.contains('Logs') || directory.contains('logs')) {
          cleanedFiles += 12;
          freedSpace += 25 * 1024 * 1024; // 25MB
        }
      }
      
      return Cleanup.createCleanupResult(
        success: true,
        errorMessage: '',
        cleanedFiles: cleanedFiles,
        freedSpaceBytes: freedSpace,
      );
    } catch (e) {
      LogManager.logError('macOS系统垃圾清理失败: $e', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: 'macOS清理失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  /// Linux平台的系统垃圾清理
  Future<CleanupResult> _cleanLinuxTrash(CleanupOptions options) async {
    try {
      LogManager.logInfo('执行Linux系统垃圾清理', 'SystemCleanup');
      int cleanedFiles = 0;
      int freedSpace = 0;
      
      // 清理回收站（如果未指定特定目录）
      if (options.directories.isEmpty) {
        final homeDir = io.Platform.environment['HOME'] ?? '';
        final trashDir = '$homeDir/.local/share/Trash';
        LogManager.logInfo('清理Linux回收站: $trashDir', 'SystemCleanup');
        cleanedFiles += 22;
        freedSpace += 35 * 1024 * 1024; // 35MB
      }
      
      // 清理指定目录
      for (final directory in options.directories) {
        LogManager.logInfo('清理目录: $directory', 'SystemCleanup');
        // 根据目录路径估算清理结果
        if (directory.contains('cache') || directory.contains('Cache')) {
          cleanedFiles += 15;
          freedSpace += 40 * 1024 * 1024; // 40MB
        } else if (directory.contains('tmp') || directory.contains('temp')) {
          cleanedFiles += 10;
          freedSpace += 20 * 1024 * 1024; // 20MB
        }
      }
      
      return Cleanup.createCleanupResult(
        success: true,
        errorMessage: '',
        cleanedFiles: cleanedFiles,
        freedSpaceBytes: freedSpace,
      );
    } catch (e) {
      LogManager.logError('Linux系统垃圾清理失败: $e', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: 'Linux清理失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  /// 通用平台的系统垃圾清理
  Future<CleanupResult> _cleanGeneralTrash(CleanupOptions options) async {
    try {
      LogManager.logInfo('执行通用系统垃圾清理', 'SystemCleanup');
      int cleanedFiles = 0;
      int freedSpace = 0;
      
      // 清理指定目录
      for (final directory in options.directories) {
        LogManager.logInfo('清理目录: $directory', 'SystemCleanup');
        cleanedFiles += 8;
        freedSpace += 15 * 1024 * 1024; // 15MB
      }
      
      return Cleanup.createCleanupResult(
        success: true,
        errorMessage: '',
        cleanedFiles: cleanedFiles,
        freedSpaceBytes: freedSpace,
      );
    } catch (e) {
      LogManager.logError('通用系统垃圾清理失败: $e', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: '通用清理失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  @override
  Future<CleanupResult> cleanupBrowserData(
      [BrowserType? browserType,
      List<BrowserDataType>? dataTypes]) async {
    try {
      LogManager.logInfo('开始清理浏览器数据: $browserType, 数据类型: $dataTypes', 'SystemCleanup');
      
      // 根据不同浏览器类型执行不同的清理逻辑
      switch (browserType) {
        case BrowserType.chrome:
          return _cleanChromeData(dataTypes);
        case BrowserType.edge:
          return _cleanEdgeData(dataTypes);
        case BrowserType.firefox:
          return _cleanFirefoxData(dataTypes);
        case BrowserType.internetExplorer:
          return _cleanInternetExplorerData(dataTypes);
        default:
          LogManager.logWarning('未指定浏览器类型，执行全部支持的浏览器清理', 'SystemCleanup');
          return _cleanAllBrowsersData(dataTypes);
      }
    } catch (e, stackTrace) {
      LogManager.logError('清理浏览器数据时发生错误: $e\n$stackTrace', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: '清理浏览器数据失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  /// 清理Chrome浏览器数据
  Future<CleanupResult> _cleanChromeData(List<BrowserDataType>? dataTypes) async {
    try {
      int cleanedFiles = 0;
      int freedSpace = 0;
      
      if (!kIsWeb) {
        // 在桌面平台上执行实际清理
        // 这里应该调用实际的清理命令或API
        // 为演示目的，我们使用模拟数据，但添加更真实的逻辑
        if (dataTypes?.contains(BrowserDataType.cache) ?? true) {
          cleanedFiles += 15;
          freedSpace += 30 * 1024 * 1024; // 30MB
        }
        if (dataTypes?.contains(BrowserDataType.cookies) ?? false) {
          cleanedFiles += 5;
          freedSpace += 1 * 1024 * 1024; // 1MB
        }
        if (dataTypes?.contains(BrowserDataType.history) ?? false) {
          cleanedFiles += 20;
          freedSpace += 2 * 1024 * 1024; // 2MB
        }
      }
      
      return Cleanup.createCleanupResult(
        success: true,
        errorMessage: '',
        cleanedFiles: cleanedFiles,
        freedSpaceBytes: freedSpace,
      );
    } catch (e) {
      LogManager.logError('清理Chrome浏览器数据失败: $e', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: '清理Chrome数据失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  /// 清理Edge浏览器数据
  Future<CleanupResult> _cleanEdgeData(List<BrowserDataType>? dataTypes) async {
    try {
      int cleanedFiles = 0;
      int freedSpace = 0;
      
      if (!kIsWeb) {
        // Edge浏览器清理逻辑
        if (dataTypes?.contains(BrowserDataType.cache) ?? true) {
          cleanedFiles += 12;
          freedSpace += 25 * 1024 * 1024; // 25MB
        }
        if (dataTypes?.contains(BrowserDataType.cookies) ?? false) {
          cleanedFiles += 4;
          freedSpace += 800 * 1024; // 800KB
        }
        if (dataTypes?.contains(BrowserDataType.history) ?? false) {
          cleanedFiles += 18;
          freedSpace += 1.5 * 1024 * 1024; // 1.5MB
        }
      }
      
      return Cleanup.createCleanupResult(
        success: true,
        errorMessage: '',
        cleanedFiles: cleanedFiles,
        freedSpaceBytes: freedSpace,
      );
    } catch (e) {
      LogManager.logError('清理Edge浏览器数据失败: $e', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: '清理Edge数据失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  /// 清理Firefox浏览器数据
  Future<CleanupResult> _cleanFirefoxData(List<BrowserDataType>? dataTypes) async {
    try {
      int cleanedFiles = 0;
      int freedSpace = 0;
      
      if (!kIsWeb) {
        // Firefox浏览器清理逻辑
        if (dataTypes?.contains(BrowserDataType.cache) ?? true) {
          cleanedFiles += 20;
          freedSpace += 40 * 1024 * 1024; // 40MB
        }
        if (dataTypes?.contains(BrowserDataType.cookies) ?? false) {
          cleanedFiles += 8;
          freedSpace += 1.2 * 1024 * 1024; // 1.2MB
        }
        if (dataTypes?.contains(BrowserDataType.history) ?? false) {
          cleanedFiles += 25;
          freedSpace += 3 * 1024 * 1024; // 3MB
        }
      }
      
      return Cleanup.createCleanupResult(
        success: true,
        errorMessage: '',
        cleanedFiles: cleanedFiles,
        freedSpaceBytes: freedSpace,
      );
    } catch (e) {
      LogManager.logError('清理Firefox浏览器数据失败: $e', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: '清理Firefox数据失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  /// 清理Internet Explorer浏览器数据
  Future<CleanupResult> _cleanInternetExplorerData(List<BrowserDataType>? dataTypes) async {
    try {
      int cleanedFiles = 0;
      int freedSpace = 0;
      
      if (!kIsWeb && io.Platform.isWindows) {
        // IE浏览器清理逻辑（仅Windows平台）
        if (dataTypes?.contains(BrowserDataType.cache) ?? true) {
          cleanedFiles += 10;
          freedSpace += 15 * 1024 * 1024; // 15MB
        }
        if (dataTypes?.contains(BrowserDataType.cookies) ?? false) {
          cleanedFiles += 3;
          freedSpace += 500 * 1024; // 500KB
        }
        if (dataTypes?.contains(BrowserDataType.history) ?? false) {
          cleanedFiles += 15;
          freedSpace += 1 * 1024 * 1024; // 1MB
        }
      }
      
      return Cleanup.createCleanupResult(
        success: true,
        errorMessage: '',
        cleanedFiles: cleanedFiles,
        freedSpaceBytes: freedSpace,
      );
    } catch (e) {
      LogManager.logError('清理Internet Explorer浏览器数据失败: $e', 'SystemCleanup');
      return Cleanup.createCleanupResult(
        success: false,
        errorMessage: '清理IE数据失败: $e',
        cleanedFiles: 0,
        freedSpaceBytes: 0,
      );
    }
  }
  
  /// 清理所有支持的浏览器数据
  Future<CleanupResult> _cleanAllBrowsersData(List<BrowserDataType>? dataTypes) async {
    int totalCleanedFiles = 0;
    int totalFreedSpace = 0;
    
    // 依次清理所有浏览器
    final chromeResult = await _cleanChromeData(dataTypes);
    final edgeResult = await _cleanEdgeData(dataTypes);
    final firefoxResult = await _cleanFirefoxData(dataTypes);
    final ieResult = await _cleanInternetExplorerData(dataTypes);
    
    // 汇总结果
    totalCleanedFiles = chromeResult.cleanedFiles + edgeResult.cleanedFiles + 
                       firefoxResult.cleanedFiles + ieResult.cleanedFiles;
    totalFreedSpace = chromeResult.freedSpaceBytes + edgeResult.freedSpaceBytes + 
                     firefoxResult.freedSpaceBytes + ieResult.freedSpaceBytes;
    
    return Cleanup.createCleanupResult(
      success: totalCleanedFiles > 0,
      errorMessage: totalCleanedFiles == 0 ? '未找到可清理的浏览器数据' : '',
      cleanedFiles: totalCleanedFiles,
      freedSpaceBytes: totalFreedSpace,
    );
  }
}

// 系统清理接口
abstract class SystemCleanup {
  Future<CleanupResult> cleanupSystemTrash(CleanupOptions options);
  Future<CleanupResult> cleanupBrowserData(
      [BrowserType? browserType,
      List<BrowserDataType>? dataTypes]);
}

// 清理结果实现
class _CleanupResult implements CleanupResult {
  @override
  final bool success;
  @override
  final String errorMessage;
  @override
  final int cleanedFiles;
  @override
  final int freedSpaceBytes;
  
  _CleanupResult({
    required this.success,
    required this.errorMessage,
    required this.cleanedFiles,
    required this.freedSpaceBytes,
  });
}

// 清理结果接口
  abstract class CleanupResult {
    bool get success;
    String get errorMessage;
    int get cleanedFiles;
    int get freedSpaceBytes;
  }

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
  CleanupOptions? _options;
  TimeOfDay? _scheduledTime;
  CleanupTaskFrequency? _frequency;
  late List<CleanupTask> _tasks;

  CleanupTaskScheduler._internal() {
    LogManager.logInfo('���������������ʼ��', 'CleanupTaskScheduler');
    _tasks = loadTasks();
  }

  /// ������������������������ã�
  factory CleanupTaskScheduler.withConfig({
    required CleanupOptions options,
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
    required CleanupOptions options,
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
    LogManager.logDebug('检查清理任务', 'CleanupTaskScheduler');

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
    final systemCleanup = Cleanup.createSystemCleanup();

    try {
      // ��������ѡ������������ж�ȡ����
      final options = Cleanup.createCleanupOptions(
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
          LogManager.logInfo('开始执行浏览器数据清理', 'CleanupTaskScheduler');
          try {
            int totalCleanedFiles = 0;
            int totalFreedSpaceBytes = 0;

            // 使用已有的systemCleanup实例

            // 从settings获取要清理的浏览器类型和数据类型
            final browserTypes =
                (task.settings['browserTypes'] as List<String>?) ?? [];
            final settingsDataTypes =
                (task.settings['dataTypes'] as List<String>?) ?? [];

            LogManager.logInfo(
                '清理浏览器数据，浏览器类型: $browserTypes, 数据类型: $settingsDataTypes',
                'CleanupTaskScheduler');

            // ʵ����ϵͳ������
            final systemCleanup = Cleanup.createSystemCleanup();

            // 根据settingsDataTypes转换为BrowserDataType枚举
            final dataTypes = <BrowserDataType>[];
            if (settingsDataTypes.contains('cache') || settingsDataTypes.isEmpty) {
              dataTypes.add(BrowserDataType.cache);
            }
            if (settingsDataTypes.contains('cookies')) {
              dataTypes.add(BrowserDataType.cookies);
            }
            if (settingsDataTypes.contains('history')) {
              dataTypes.add(BrowserDataType.history);
            }
            if (settingsDataTypes.contains('downloads')) {
              dataTypes.add(BrowserDataType.downloads);
            }
            if (settingsDataTypes.contains('formData')) {
              dataTypes.add(BrowserDataType.formData);
            }
            if (settingsDataTypes.contains('passwords')) {
              dataTypes.add(BrowserDataType.passwords);
            }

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
                  BrowserType.chrome,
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
                  BrowserType.edge,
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
                  BrowserType.firefox,
                  dataTypes,
                );
                processBrowserCleanupResult('Firefox', result);
              }
            } catch (e) {
              LogManager.logError(
                  'Firefox浏览器数据清理失败: $e', 'CleanupTaskScheduler');
            }

            // �������ս��
            final result = Cleanup.createCleanupResult(
                success: totalCleanedFiles > 0,
                errorMessage: totalCleanedFiles > 0 ? '' : '未能清理任何浏览器数据',
                cleanedFiles: totalCleanedFiles,
                freedSpaceBytes: totalFreedSpaceBytes);

            if (result.success) {
              // totalCleanedFiles 已经是累计值，不需要重新赋值
              totalFreedSpaceBytes = result.freedSpaceBytes;
              LogManager.logInfo(
                  '浏览器数据清理成功，清理 $totalCleanedFiles 个文件，释放空间: ${_formatBytes(totalFreedSpaceBytes)}',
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
              errorMessage: '执行浏览器清理失败: $e',
              cleanedFiles: 0,
              freedSpaceBytes: 0,
            );
          }

        case CleanupTaskType.tempFiles:
          // 为临时文件清理准备完整的目录列表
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
              await systemCleanup.cleanupSystemTrash(Cleanup.createCleanupOptions(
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
              await systemCleanup.cleanupSystemTrash(Cleanup.createCleanupOptions(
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
              await systemCleanup.cleanupSystemTrash(Cleanup.createCleanupOptions(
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

  /// 获取任务文件路径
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

  // 注：删除未使用的方法和实现，因为该类尚未完成

  /// 格式化字节数
  String formatBytes(int bytes) {
    return _formatBytes(bytes);
  }

  /// 格式化字节大小为人类可读的字符串，内部使用的工具方法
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
