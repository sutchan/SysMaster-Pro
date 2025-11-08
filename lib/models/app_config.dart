import 'package:flutter/material.dart';

/// 内存清理级别枚举
enum MemoryCleanLevel {
  /// 轻度清理
  light,
  /// 正常清理
  normal,
  /// 激进清理
  aggressive
}

/// 清理类型枚举
enum CleanupType {
  /// 文件系统缓存
  fileSystemCache,
  /// 系统服务缓存
  systemServicesCache,
  /// 临时文件
  tempFiles,
  /// 进程工作集
  processWorkingSet
}

/// 磁盘清理选项枚举
enum DiskCleanupOption {
  /// 临时文件
  tempFiles,
  /// 浏览器缓存
  browserCache,
  /// Windows更新缓存
  windowsUpdateCache,
  /// 回收站
  recycleBin
}

/// 日志级别枚举
enum LogLevel {
  /// 详细日志
  verbose,
  /// 调试日志
  debug,
  /// 信息日志
  info,
  /// 警告日志
  warning,
  /// 错误日志
  error
}

/// 清理任务频率枚举
enum CleanupTaskFrequency {
  /// 每天
  daily,
  /// 每周
  weekly,
  /// 每月
  monthly,
  /// 从不
  never
}

/// 浏览器目标枚举
enum BrowserTarget {
  /// Chrome浏览器
  chrome,
  /// Firefox浏览器
  firefox,
  /// Edge浏览器
  edge,
  /// Opera浏览器
  opera,
  /// Safari浏览器
  safari,
  /// Internet Explorer浏览器
  internetExplorer
}

/// 性能配置类
class PerformanceConfig {
  /// CPU性能模式
  final String cpuMode;
  
  /// 内存优化策略
  final String memoryStrategy;
  
  /// 磁盘优化级别
  final int diskOptimizationLevel;
  
  /// 网络优化选项
  final Map<String, bool> networkOptions;
  
  /// 磁盘读取速度低阈值（KB/s）
  final int diskReadSpeedLowThreshold;
  
  /// 磁盘写入速度低阈值（KB/s）
  final int diskWriteSpeedLowThreshold;
  
  /// 内存警告阈值（MB）
  final int memoryWarningThreshold;
  
  /// 内存临界阈值（MB）
  final int memoryCriticalThreshold;
  
  /// CPU警告阈值（百分比）
  final int cpuWarningThreshold;
  
  /// CPU临界阈值（百分比）
  final int cpuCriticalThreshold;

  /// 构造函数
  PerformanceConfig({
    this.cpuMode = 'balanced',
    this.memoryStrategy = 'aggressive',
    this.diskOptimizationLevel = 2,
    this.networkOptions = const {
      'tcpOptimization': true,
      'dnsCacheFlush': true,
        'bandwidthOptimization': false,
     },
    this.diskReadSpeedLowThreshold = 1000,
    this.diskWriteSpeedLowThreshold = 500,
    this.memoryWarningThreshold = 1024,
    this.memoryCriticalThreshold = 512,
    this.cpuWarningThreshold = 80,
    this.cpuCriticalThreshold = 90,
  });

  /// 从JSON创建PerformanceConfig实例
  factory PerformanceConfig.fromJson(Map<String, dynamic> json) {
    return PerformanceConfig(
      cpuMode: json['cpuMode'] ?? 'balanced',
      memoryStrategy: json['memoryStrategy'] ?? 'aggressive',
      diskOptimizationLevel: json['diskOptimizationLevel'] ?? 2,
      networkOptions: json['networkOptions'] is Map
          ? Map<String, bool>.from(json['networkOptions'])
          : const {
              'tcpOptimization': true,
              'dnsCacheFlush': true,
              'bandwidthOptimization': false,
            },
      diskReadSpeedLowThreshold: json['diskReadSpeedLowThreshold'] ?? 1000,
      diskWriteSpeedLowThreshold: json['diskWriteSpeedLowThreshold'] ?? 500,
      memoryWarningThreshold: json['memoryWarningThreshold'] ?? 1024,
      memoryCriticalThreshold: json['memoryCriticalThreshold'] ?? 512,
      cpuWarningThreshold: json['cpuWarningThreshold'] ?? 80,
      cpuCriticalThreshold: json['cpuCriticalThreshold'] ?? 90,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'cpuMode': cpuMode,
      'memoryStrategy': memoryStrategy,
      'diskOptimizationLevel': diskOptimizationLevel,
      'networkOptions': networkOptions,
      'diskReadSpeedLowThreshold': diskReadSpeedLowThreshold,
      'diskWriteSpeedLowThreshold': diskWriteSpeedLowThreshold,
      'memoryWarningThreshold': memoryWarningThreshold,
      'memoryCriticalThreshold': memoryCriticalThreshold,
      'cpuWarningThreshold': cpuWarningThreshold,
      'cpuCriticalThreshold': cpuCriticalThreshold,
    };
  }

  /// 创建一个新的PerformanceConfig实例，复制现有实例的属性并更新指定的属性
  PerformanceConfig copyWith({
    String? cpuMode,
    String? memoryStrategy,
    int? diskOptimizationLevel,
    Map<String, bool>? networkOptions,
    int? diskReadSpeedLowThreshold,
    int? diskWriteSpeedLowThreshold,
    int? memoryWarningThreshold,
    int? memoryCriticalThreshold,
    int? cpuWarningThreshold,
    int? cpuCriticalThreshold,
  }) {
    return PerformanceConfig(
      cpuMode: cpuMode ?? this.cpuMode,
      memoryStrategy: memoryStrategy ?? this.memoryStrategy,
      diskOptimizationLevel: diskOptimizationLevel ?? this.diskOptimizationLevel,
      networkOptions: networkOptions ?? this.networkOptions,
      diskReadSpeedLowThreshold: diskReadSpeedLowThreshold ?? this.diskReadSpeedLowThreshold,
      diskWriteSpeedLowThreshold: diskWriteSpeedLowThreshold ?? this.diskWriteSpeedLowThreshold,
      memoryWarningThreshold: memoryWarningThreshold ?? this.memoryWarningThreshold,
      memoryCriticalThreshold: memoryCriticalThreshold ?? this.memoryCriticalThreshold,
      cpuWarningThreshold: cpuWarningThreshold ?? this.cpuWarningThreshold,
      cpuCriticalThreshold: cpuCriticalThreshold ?? this.cpuCriticalThreshold,
    );
  }
}

/// 应用配置类
class AppConfig {
  /// 主题模式
  final ThemeMode themeMode;

  /// 暗色主题
  final bool darkTheme;

  /// 开机自启动
  final bool autoStart;

  /// 显示通知
  final bool showNotifications;

  /// 最小化到托盘
  final bool minimizeToTray;

  /// 显示系统托盘
  final bool showSystemTray;

  /// 刷新频率（秒）
  final int refreshRate;

  /// 语言
  final String language;

  /// 检查更新
  final bool checkUpdates;

  /// 内存优化是否启用
  final bool memoryOptimizationEnabled;

  /// 启动优化是否启用
  final bool startupOptimizationEnabled;

  /// 服务优化是否启用
  final bool servicesOptimizationEnabled;

  /// 磁盘清理是否启用
  final bool diskCleanupEnabled;

  /// 网络优化是否启用
  final bool networkOptimizationEnabled;

  /// 内存清理级别
  final MemoryCleanLevel memoryCleanLevel;

  /// 内存清理类型列表
  final List<CleanupType> memoryCleanupTypes;

  /// 磁盘清理选项列表
  final List<DiskCleanupOption> diskCleanupOptions;

  /// 是否优化TCP设置
  final bool optimizeTcpSettings;

  /// 优化时是否刷新DNS
  final bool flushDnsOnOptimization;

  /// 启动项例外列表
  final List<String> startupExceptions;

  /// 服务例外列表
  final List<String> serviceExceptions;

  /// 日志级别
  final LogLevel logLevel;

  /// 最大日志大小（MB）
  final int maxLogSizeMB;

  /// 开发者模式
  final bool developerMode;

  /// 危险操作需要确认
  final bool requiresConfirmationForDangerousActions;

  /// 自动清理是否启用
  final bool autoCleanupEnabled;

  /// 清理任务频率
  final CleanupTaskFrequency cleanupFrequency;

  /// 清理小时
  final int cleanupHour;

  /// 清理分钟
  final int cleanupMinute;

  /// 浏览器清理目标列表
  final List<BrowserTarget> browserCleanupTargets;

  /// 安全删除是否启用
  final bool secureDeletionEnabled;

  /// 安全删除次数
  final int secureDeletionPasses;

  /// 性能配置
  final PerformanceConfig performanceConfig;

  /// 构造函数
  AppConfig({
    this.themeMode = ThemeMode.system,
    this.darkTheme = false,
    this.autoStart = false,
    this.showNotifications = true,
    this.minimizeToTray = true,
    this.showSystemTray = true,
    this.refreshRate = 5,
    this.language = 'zh_CN',
    this.checkUpdates = true,
    this.memoryOptimizationEnabled = true,
    this.startupOptimizationEnabled = true,
    this.servicesOptimizationEnabled = true,
    this.diskCleanupEnabled = true,
    this.networkOptimizationEnabled = true,
    this.memoryCleanLevel = MemoryCleanLevel.normal,
    this.memoryCleanupTypes = const [
      CleanupType.fileSystemCache,
      CleanupType.systemServicesCache,
      CleanupType.tempFiles,
      CleanupType.processWorkingSet
    ],
    this.diskCleanupOptions = const [
      DiskCleanupOption.tempFiles,
      DiskCleanupOption.browserCache
    ],
    this.optimizeTcpSettings = true,
    this.flushDnsOnOptimization = true,
    this.startupExceptions = const [],
    this.serviceExceptions = const [],
    this.logLevel = LogLevel.info,
    this.maxLogSizeMB = 10,
    this.developerMode = false,
    this.requiresConfirmationForDangerousActions = true,
    this.autoCleanupEnabled = false,
    this.cleanupFrequency = CleanupTaskFrequency.weekly,
    this.cleanupHour = 2,
    this.cleanupMinute = 0,
    this.browserCleanupTargets = const [],
    this.secureDeletionEnabled = false,
    this.secureDeletionPasses = 3,
    required this.performanceConfig,
  });

  /// 获取默认配置实例
  static AppConfig defaultConfig() {
    return AppConfig(
      themeMode: ThemeMode.system,
      darkTheme: false,
      autoStart: false,
      showNotifications: true,
      minimizeToTray: true,
      showSystemTray: true,
      refreshRate: 5,
      language: 'zh_CN',
      checkUpdates: true,
      memoryOptimizationEnabled: true,
      startupOptimizationEnabled: true,
      servicesOptimizationEnabled: true,
      diskCleanupEnabled: true,
      networkOptimizationEnabled: true,
      memoryCleanLevel: MemoryCleanLevel.normal,
      memoryCleanupTypes: const [
        CleanupType.fileSystemCache,
        CleanupType.systemServicesCache,
        CleanupType.tempFiles,
        CleanupType.processWorkingSet
      ],
      diskCleanupOptions: const [
        DiskCleanupOption.tempFiles,
        DiskCleanupOption.browserCache
      ],
      optimizeTcpSettings: true,
      flushDnsOnOptimization: true,
      startupExceptions: const [],
      serviceExceptions: const [],
      logLevel: LogLevel.info,
      maxLogSizeMB: 10,
      developerMode: false,
      requiresConfirmationForDangerousActions: true,
      autoCleanupEnabled: false,
      cleanupFrequency: CleanupTaskFrequency.weekly,
      cleanupHour: 2,
      cleanupMinute: 0,
      browserCleanupTargets: const [],
      secureDeletionEnabled: false,
      secureDeletionPasses: 3,
      performanceConfig: PerformanceConfig(),
    );
  }

  /// 从JSON创建AppConfig实例
  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      themeMode: json.containsKey('themeMode')
          ? _parseThemeMode(json['themeMode'])
          : ThemeMode.system,
      darkTheme: json['darkTheme'] ?? false,
      autoStart: json['autoStart'] ?? false,
      showNotifications: json['showNotifications'] ?? true,
      minimizeToTray: json['minimizeToTray'] ?? true,
      showSystemTray: json['showSystemTray'] ?? true,
      refreshRate: json['refreshRate'] ?? 5,
      language: json['language'] ?? 'zh_CN',
      checkUpdates: json['checkUpdates'] ?? true,
      memoryOptimizationEnabled: json['memoryOptimizationEnabled'] ?? true,
      startupOptimizationEnabled: json['startupOptimizationEnabled'] ?? true,
      servicesOptimizationEnabled: json['servicesOptimizationEnabled'] ?? true,
      diskCleanupEnabled: json['diskCleanupEnabled'] ?? true,
      networkOptimizationEnabled: json['networkOptimizationEnabled'] ?? true,
      memoryCleanLevel: json.containsKey('memoryCleanLevel')
          ? _parseMemoryCleanLevel(json['memoryCleanLevel'])
          : MemoryCleanLevel.normal,
      memoryCleanupTypes: json.containsKey('memoryCleanupTypes')
          ? _parseCleanupTypes(json['memoryCleanupTypes'])
          : const [
              CleanupType.fileSystemCache,
              CleanupType.systemServicesCache,
              CleanupType.tempFiles,
              CleanupType.processWorkingSet
            ],
      diskCleanupOptions: json.containsKey('diskCleanupOptions')
          ? _parseDiskCleanupOptions(json['diskCleanupOptions'])
          : const [DiskCleanupOption.tempFiles, DiskCleanupOption.browserCache],
      optimizeTcpSettings: json['optimizeTcpSettings'] ?? true,
      flushDnsOnOptimization: json['flushDnsOnOptimization'] ?? true,
      startupExceptions: json['startupExceptions'] is List
          ? List<String>.from(json['startupExceptions'])
          : const [],
      serviceExceptions: json['serviceExceptions'] is List
          ? List<String>.from(json['serviceExceptions'])
          : const [],
      logLevel: json.containsKey('logLevel')
          ? _parseLogLevel(json['logLevel'])
          : LogLevel.info,
      maxLogSizeMB: json['maxLogSizeMB'] ?? 10,
      developerMode: json['developerMode'] ?? false,
      requiresConfirmationForDangerousActions:
          json['requiresConfirmationForDangerousActions'] ?? true,
      autoCleanupEnabled: json['autoCleanupEnabled'] ?? false,
      cleanupFrequency: json.containsKey('cleanupFrequency')
          ? _parseCleanupTaskFrequency(json['cleanupFrequency'])
          : CleanupTaskFrequency.weekly,
      cleanupHour: json['cleanupHour'] ?? 2,
      cleanupMinute: json['cleanupMinute'] ?? 0,
      browserCleanupTargets: json['browserCleanupTargets'] is List
          ? List<BrowserTarget>.from(json['browserCleanupTargets'])
          : const [],
      secureDeletionEnabled: json['secureDeletionEnabled'] ?? false,
      secureDeletionPasses: json['secureDeletionPasses'] ?? 3,
      performanceConfig: json.containsKey('performanceConfig') &&
              json['performanceConfig'] is Map<String, dynamic>
          ? PerformanceConfig.fromJson(json['performanceConfig'])
          : PerformanceConfig(),
    );
  }

  /// 将ThemeMode转换为字符串
  static String themeModeToString(ThemeMode mode) {
    if (mode == ThemeMode.light) return 'light';
    if (mode == ThemeMode.dark) return 'dark';
    return 'system'; // 默认值，包括ThemeMode.system和其他所有情况
  }

  /// 解析ThemeMode
  static ThemeMode _parseThemeMode(String mode) {
    final modeLower = mode.toLowerCase();
    if (modeLower == 'light') return ThemeMode.light;
    if (modeLower == 'dark') return ThemeMode.dark;
    return ThemeMode.system; // 默认值，包括'system'和其他所有情况
  }

  /// 解析LogLevel
  static LogLevel _parseLogLevel(String level) {
    switch (level.toLowerCase()) {
      case 'verbose':
        return LogLevel.verbose;
      case 'debug':
        return LogLevel.debug;
      case 'info':
        return LogLevel.info;
      case 'warning':
        return LogLevel.warning;
      case 'error':
        return LogLevel.error;
      default:
        return LogLevel.info;
    }
  }

  /// 解析清理任务频率
  static CleanupTaskFrequency _parseCleanupTaskFrequency(String frequency) {
    switch (frequency.toLowerCase()) {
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

  /// 解析内存清理级别
  static MemoryCleanLevel _parseMemoryCleanLevel(String level) {
    switch (level.toLowerCase()) {
      case 'light':
        return MemoryCleanLevel.light;
      case 'aggressive':
        return MemoryCleanLevel.aggressive;
      default:
        return MemoryCleanLevel.normal;
    }
  }

  /// 解析清理类型列表
  static List<CleanupType> _parseCleanupTypes(dynamic jsonValue) {
    if (jsonValue is List) {
      final types = <CleanupType>[];
      for (final typeStr in jsonValue) {
        if (typeStr is String) {
          switch (typeStr.toLowerCase()) {
            case 'filesystemcache':
              types.add(CleanupType.fileSystemCache);
              break;
            case 'systemservicescache':
              types.add(CleanupType.systemServicesCache);
              break;
            case 'tempfiles':
              types.add(CleanupType.tempFiles);
              break;
            case 'processworkingset':
              types.add(CleanupType.processWorkingSet);
              break;
          }
        }
      }
      return types;
    }
    // 默认返回所有清理类型
    return [
      CleanupType.fileSystemCache,
      CleanupType.systemServicesCache,
      CleanupType.tempFiles,
      CleanupType.processWorkingSet
    ];
  }

  /// 解析磁盘清理选项列表
  static List<DiskCleanupOption> _parseDiskCleanupOptions(dynamic jsonValue) {
    if (jsonValue is List) {
      final options = <DiskCleanupOption>[];
      for (final optionStr in jsonValue) {
        if (optionStr is String) {
          switch (optionStr.toLowerCase()) {
            case 'tempfiles':
              options.add(DiskCleanupOption.tempFiles);
              break;
            case 'browsercache':
              options.add(DiskCleanupOption.browserCache);
              break;
            case 'windowsupdatecache':
              options.add(DiskCleanupOption.windowsUpdateCache);
              break;
            case 'recyclebin':
              options.add(DiskCleanupOption.recycleBin);
              break;
          }
        }
      }
      return options;
    }
    // 默认返回安全的清理选项
    return [DiskCleanupOption.tempFiles, DiskCleanupOption.browserCache];
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeModeToString(themeMode),
      'darkTheme': darkTheme,
      'autoStart': autoStart,
      'showNotifications': showNotifications,
      'minimizeToTray': minimizeToTray,
      'showSystemTray': showSystemTray,
      'refreshRate': refreshRate,
      'language': language,
      'checkUpdates': checkUpdates,
      'memoryOptimizationEnabled': memoryOptimizationEnabled,
      'startupOptimizationEnabled': startupOptimizationEnabled,
      'servicesOptimizationEnabled': servicesOptimizationEnabled,
      'diskCleanupEnabled': diskCleanupEnabled,
      'networkOptimizationEnabled': networkOptimizationEnabled,
      'memoryCleanLevel': memoryCleanLevel.toString().split('.').last,
      'memoryCleanupTypes': memoryCleanupTypes
          .map((type) => type.toString().split('.').last)
          .toList(),
      'diskCleanupOptions': diskCleanupOptions
          .map((option) => option.toString().split('.').last)
          .toList(),
      'optimizeTcpSettings': optimizeTcpSettings,
      'flushDnsOnOptimization': flushDnsOnOptimization,
      'startupExceptions': startupExceptions,
      'serviceExceptions': serviceExceptions,
      'logLevel': logLevel.toString().split('.').last,
      'maxLogSizeMB': maxLogSizeMB,
      'developerMode': developerMode,
      'requiresConfirmationForDangerousActions':
          requiresConfirmationForDangerousActions,
      'autoCleanupEnabled': autoCleanupEnabled,
      'cleanupFrequency': cleanupFrequency.toString().split('.').last,
      'cleanupHour': cleanupHour,
      'cleanupMinute': cleanupMinute,
      'browserCleanupTargets': browserCleanupTargets
          .map((target) => target.toString().split('.').last)
          .toList(),
      'secureDeletionEnabled': secureDeletionEnabled,
      'secureDeletionPasses': secureDeletionPasses,
      'performanceConfig': performanceConfig.toJson(),
    };
  }

  /// 创建配置的副本，允许更新特定属性
  AppConfig copyWith({
    ThemeMode? themeMode,
    bool? darkTheme,
    bool? autoStart,
    bool? showNotifications,
    bool? minimizeToTray,
    bool? showSystemTray,
    int? refreshRate,
    String? language,
    bool? checkUpdates,
    bool? memoryOptimizationEnabled,
    bool? startupOptimizationEnabled,
    bool? servicesOptimizationEnabled,
    bool? diskCleanupEnabled,
    bool? networkOptimizationEnabled,
    MemoryCleanLevel? memoryCleanLevel,
    List<CleanupType>? memoryCleanupTypes,
    List<DiskCleanupOption>? diskCleanupOptions,
    bool? optimizeTcpSettings,
    bool? flushDnsOnOptimization,
    List<String>? startupExceptions,
    List<String>? serviceExceptions,
    LogLevel? logLevel,
    int? maxLogSizeMB,
    bool? developerMode,
    bool? requiresConfirmationForDangerousActions,
    bool? autoCleanupEnabled,
    CleanupTaskFrequency? cleanupFrequency,
    int? cleanupHour,
    int? cleanupMinute,
    List<BrowserTarget>? browserCleanupTargets,
    bool? secureDeletionEnabled,
    int? secureDeletionPasses,
    PerformanceConfig? performanceConfig,
  }) {
    return AppConfig(
      themeMode: themeMode ?? this.themeMode,
      darkTheme: darkTheme ?? this.darkTheme,
      autoStart: autoStart ?? this.autoStart,
      showNotifications: showNotifications ?? this.showNotifications,
      minimizeToTray: minimizeToTray ?? this.minimizeToTray,
      showSystemTray: showSystemTray ?? this.showSystemTray,
      refreshRate: refreshRate ?? this.refreshRate,
      language: language ?? this.language,
      checkUpdates: checkUpdates ?? this.checkUpdates,
      memoryOptimizationEnabled: memoryOptimizationEnabled ?? this.memoryOptimizationEnabled,
      startupOptimizationEnabled: startupOptimizationEnabled ?? this.startupOptimizationEnabled,
      servicesOptimizationEnabled: servicesOptimizationEnabled ?? this.servicesOptimizationEnabled,
      diskCleanupEnabled: diskCleanupEnabled ?? this.diskCleanupEnabled,
      networkOptimizationEnabled: networkOptimizationEnabled ?? this.networkOptimizationEnabled,
      memoryCleanLevel: memoryCleanLevel ?? this.memoryCleanLevel,
      memoryCleanupTypes: memoryCleanupTypes ?? this.memoryCleanupTypes,
      diskCleanupOptions: diskCleanupOptions ?? this.diskCleanupOptions,
      optimizeTcpSettings: optimizeTcpSettings ?? this.optimizeTcpSettings,
      flushDnsOnOptimization: flushDnsOnOptimization ?? this.flushDnsOnOptimization,
      startupExceptions: startupExceptions ?? this.startupExceptions,
      serviceExceptions: serviceExceptions ?? this.serviceExceptions,
      logLevel: logLevel ?? this.logLevel,
      maxLogSizeMB: maxLogSizeMB ?? this.maxLogSizeMB,
      developerMode: developerMode ?? this.developerMode,
      requiresConfirmationForDangerousActions: requiresConfirmationForDangerousActions ?? this.requiresConfirmationForDangerousActions,
      autoCleanupEnabled: autoCleanupEnabled ?? this.autoCleanupEnabled,
      cleanupFrequency: cleanupFrequency ?? this.cleanupFrequency,
      cleanupHour: cleanupHour ?? this.cleanupHour,
      cleanupMinute: cleanupMinute ?? this.cleanupMinute,
      browserCleanupTargets: browserCleanupTargets ?? this.browserCleanupTargets,
      secureDeletionEnabled: secureDeletionEnabled ?? this.secureDeletionEnabled,
      secureDeletionPasses: secureDeletionPasses ?? this.secureDeletionPasses,
      performanceConfig: performanceConfig ?? this.performanceConfig,
    );
  }
}

/// 窗口配置类
class WindowConfig {
  /// 窗口X坐标
  final int x;
  
  /// 窗口Y坐标
  final int y;
  
  /// 窗口宽度
  final int width;
  
  /// 窗口高度
  final int height;
  
  /// 是否最大化
  final bool maximized;
  
  /// 是否全屏
  final bool fullscreen;

  /// 构造函数
  WindowConfig({
    this.x = 0,
    this.y = 0,
    this.width = 1024,
    this.height = 768,
    this.maximized = false,
    this.fullscreen = false,
  });

  /// 从JSON创建WindowConfig实例
  factory WindowConfig.fromJson(Map<String, dynamic> json) {
    return WindowConfig(
      x: json['x'] ?? 0,
      y: json['y'] ?? 0,
      width: json['width'] ?? 1024,
      height: json['height'] ?? 768,
      maximized: json['maximized'] ?? false,
      fullscreen: json['fullscreen'] ?? false,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'maximized': maximized,
      'fullscreen': fullscreen,
    };
  }
}