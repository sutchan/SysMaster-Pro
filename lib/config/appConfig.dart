/// 文件名: appConfig.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 应用程序配置类，定义应用程序的各种配置选项和枚举类型

import 'package:flutter/material.dart';

/// 日志级别枚举
enum LogLevel {
  verbose,
  debug,
  info,
  warning,
  error,
}

/// 内存清理级别枚举
enum MemoryCleanLevel {
  light,
  normal,
  aggressive,
}

/// 清理类型枚举
enum CleanupType {
  fileSystemCache,
  systemServicesCache,
  tempFiles,
  processWorkingSet,
}

/// 磁盘清理选项枚举
enum DiskCleanupOption {
  tempFiles,
  browserCache,
  windowsUpdateCache,
  thumbnails,
  recycleBin,
  logFiles,
}

/// 清理任务频率枚举
enum CleanupTaskFrequency {
  daily,
  weekly,
  monthly,
  never,
}

/// 清理调度类型枚举
enum CleanupScheduleType {
  /// 每日
  daily,
  /// 每周
  weekly,
  /// 每月
  monthly,
  /// 从不
  never,
}

/// 浏览器清理目标枚举
enum BrowserTarget {
  chrome,
  firefox,
  edge,
  opera,
  brave,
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

  /// 磁盘读取速度阈值 (KB/s)
  final int diskReadSpeedLowThreshold;

  /// 磁盘写入速度阈值 (KB/s)
  final int diskWriteSpeedLowThreshold;

  /// 内存警告阈值 (MB)
  final int memoryWarningThreshold;

  /// 内存临界阈值 (MB)
  final int memoryCriticalThreshold;

  /// CPU警告阈值 (百分比)
  final int cpuWarningThreshold;

  /// CPU临界阈值 (百分比)
  final int cpuCriticalThreshold;

  /// 是否启用性能监控
  final bool performanceMonitoring;

  /// 性能刷新间隔（毫秒）
  final int performanceRefreshInterval;

  /// 是否启用性能告警
  final bool performanceAlerts;

  /// 构造函数
  const PerformanceConfig({
    this.cpuMode = 'balanced',
    this.memoryStrategy = 'normal',
    this.diskOptimizationLevel = 2,
    this.networkOptions = const {'tcpOptimization': true, 'dnsFlush': true},
    this.diskReadSpeedLowThreshold = 1000,
    this.diskWriteSpeedLowThreshold = 500,
    this.memoryWarningThreshold = 1024,
    this.memoryCriticalThreshold = 512,
    this.cpuWarningThreshold = 80,
    this.cpuCriticalThreshold = 90,
    this.performanceMonitoring = true,
    this.performanceRefreshInterval = 3000,
    this.performanceAlerts = true,
  });

  /// 从 JSON 创建 PerformanceConfig 实例
  factory PerformanceConfig.fromJson(Map<String, dynamic> json) {
    return PerformanceConfig(
      cpuMode: json['cpuMode'] ?? 'balanced',
      memoryStrategy: json['memoryStrategy'] ?? 'normal',
      diskOptimizationLevel: json['diskOptimizationLevel'] ?? 2,
      networkOptions: json['networkOptions'] != null
          ? Map<String, bool>.from(json['networkOptions'])
          : const {'tcpOptimization': true, 'dnsFlush': true},
      diskReadSpeedLowThreshold: json['diskReadSpeedLowThreshold'] ?? 1000,
      diskWriteSpeedLowThreshold: json['diskWriteSpeedLowThreshold'] ?? 500,
      memoryWarningThreshold: json['memoryWarningThreshold'] ?? 1024,
      memoryCriticalThreshold: json['memoryCriticalThreshold'] ?? 512,
      cpuWarningThreshold: json['cpuWarningThreshold'] ?? 80,
      cpuCriticalThreshold: json['cpuCriticalThreshold'] ?? 90,
      performanceMonitoring: json['performanceMonitoring'] ?? true,
      performanceRefreshInterval: json['performanceRefreshInterval'] ?? 3000,
      performanceAlerts: json['performanceAlerts'] ?? true,
    );
  }

  /// 转换为 JSON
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
      'performanceMonitoring': performanceMonitoring,
      'performanceRefreshInterval': performanceRefreshInterval,
      'performanceAlerts': performanceAlerts,
    };
  }

  /// 复制当前实例并更新指定属性，创建新的 PerformanceConfig 实例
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
    bool? performanceMonitoring,
    int? performanceRefreshInterval,
    bool? performanceAlerts,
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
      performanceMonitoring: performanceMonitoring ?? this.performanceMonitoring,
      performanceRefreshInterval: performanceRefreshInterval ?? this.performanceRefreshInterval,
      performanceAlerts: performanceAlerts ?? this.performanceAlerts,
    );
  }
}

/// 应用配置类
class AppConfig {
  /// 应用版本
  static const String appVersion = '1.0.4+1';

  /// 主题模式
  final ThemeMode themeMode;

  /// 深色主题
  final bool darkTheme;

  /// 开机自启动
  final bool autoStart;

  /// 显示通知
  final bool showNotifications;

  /// 最小化到托盘
  final bool minimizeToTray;

  /// 显示系统托盘
  final bool showSystemTray;

  /// 刷新频率
  final int refreshRate;

  /// 语言
  final String language;

  /// 检查更新
  final bool checkUpdates;

  /// 启用内存优化
  final bool memoryOptimizationEnabled;

  /// 启用启动项优化
  final bool startupOptimizationEnabled;

  /// 启用服务优化
  final bool servicesOptimizationEnabled;

  /// 启用磁盘清理
  final bool diskCleanupEnabled;

  /// 启用网络优化
  final bool networkOptimizationEnabled;

  /// 启用 CPU 优化
  final bool cpuOptimizationEnabled;

  /// 内存清理级别
  final MemoryCleanLevel memoryCleanLevel;

  /// 内存清理类型列表
  final List<CleanupType> memoryCleanupTypes;

  /// 磁盘清理选项列表
  final List<DiskCleanupOption> diskCleanupOptions;

  /// 是否优化 TCP 设置
  final bool optimizeTcpSettings;

  /// 优化时是否刷新 DNS
  final bool flushDnsOnOptimization;

  /// 启动项排除列表
  final List<String> startupExceptions;

  /// 服务排除列表
  final List<String> serviceExceptions;

  /// 日志级别
  final LogLevel logLevel;

  /// 最大日志大小（MB）
  final int maxLogSizeMB;

  /// 最大日志保留天数
  final int maxLogAgeDays;

  /// 清理日志文件
  final bool cleanupLogFiles;

  /// 显示网络告警
  final bool showNetworkAlerts;

  /// 开发者模式
  final bool developerMode;

  /// 危险操作需要确认
  final bool requiresConfirmationForDangerousActions;

  /// 启用自动清理
  final bool autoCleanupEnabled;

  /// 清理任务频率
  final CleanupTaskFrequency cleanupFrequency;

  /// 清理小时
  final int cleanupHour;

  /// 清理分钟
  final int cleanupMinute;

  /// 浏览器清理目标列表
  final List<BrowserTarget> browserCleanupTargets;

  /// 启用安全删除
  final bool secureDeletionEnabled;

  /// 安全删除遍数
  final int secureDeletionPasses;

  /// 性能配置
  final PerformanceConfig performanceConfig;

  /// 是否启用清理任务调度
  final bool cleanupTaskEnabled;

  /// 清理任务调度类型
  final CleanupScheduleType cleanupTaskScheduleType;

  /// 清理任务调度时间（小时）
  final int cleanupTaskScheduleHour;

  /// 清理任务调度时间（分钟）
  final int cleanupTaskScheduleMinute;

  /// 清理任务目标列表
  final List<CleanupType> cleanupTaskTargets;

  /// 获取应用版本
  String get version => appVersion;

  /// 构造函数
  const AppConfig({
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
    this.cpuOptimizationEnabled = true,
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
    this.maxLogAgeDays = 7,
    this.cleanupLogFiles = true,
    this.showNetworkAlerts = true,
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
    this.cleanupTaskEnabled = false,
    this.cleanupTaskScheduleType = CleanupScheduleType.weekly,
    this.cleanupTaskScheduleHour = 3,
    this.cleanupTaskScheduleMinute = 0,
    this.cleanupTaskTargets = const [
      CleanupType.fileSystemCache,
      CleanupType.tempFiles,
    ],
  });

  /// 获取默认配置实例
  static AppConfig defaultConfig() {
    return const AppConfig(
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
      cpuOptimizationEnabled: true,
      memoryCleanLevel: MemoryCleanLevel.normal,
      memoryCleanupTypes: [
        CleanupType.fileSystemCache,
        CleanupType.systemServicesCache,
        CleanupType.tempFiles,
        CleanupType.processWorkingSet
      ],
      diskCleanupOptions: [
        DiskCleanupOption.tempFiles,
        DiskCleanupOption.browserCache
      ],
      optimizeTcpSettings: true,
      flushDnsOnOptimization: true,
      startupExceptions: [],
      serviceExceptions: [],
      logLevel: LogLevel.info,
      maxLogSizeMB: 10,
      maxLogAgeDays: 7,
      cleanupLogFiles: true,
      showNetworkAlerts: true,
      developerMode: false,
      requiresConfirmationForDangerousActions: true,
      autoCleanupEnabled: false,
      cleanupFrequency: CleanupTaskFrequency.weekly,
      cleanupHour: 2,
      cleanupMinute: 0,
      browserCleanupTargets: [],
      secureDeletionEnabled: false,
      secureDeletionPasses: 3,
      performanceConfig: const PerformanceConfig(),
      cleanupTaskEnabled: false,
      cleanupTaskScheduleType: CleanupScheduleType.weekly,
      cleanupTaskScheduleHour: 3,
      cleanupTaskScheduleMinute: 0,
      cleanupTaskTargets: const [
        CleanupType.fileSystemCache,
        CleanupType.tempFiles,
      ],
    );
  }

  /// 从 JSON 创建 AppConfig 实例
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
      cpuOptimizationEnabled: json['cpuOptimizationEnabled'] ?? true,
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
          : const [
              DiskCleanupOption.tempFiles,
              DiskCleanupOption.browserCache
            ],
      optimizeTcpSettings: json['optimizeTcpSettings'] ?? true,
      flushDnsOnOptimization: json['flushDnsOnOptimization'] ?? true,
      startupExceptions: json.containsKey('startupExceptions')
          ? List<String>.from(json['startupExceptions'])
          : const [],
      serviceExceptions: json.containsKey('serviceExceptions')
          ? List<String>.from(json['serviceExceptions'])
          : const [],
      logLevel: json.containsKey('logLevel')
          ? _parseLogLevel(json['logLevel'])
          : LogLevel.info,
      maxLogSizeMB: json['maxLogSizeMB'] ?? 10,
      maxLogAgeDays: json['maxLogAgeDays'] ?? 7,
      cleanupLogFiles: json['cleanupLogFiles'] ?? true,
      showNetworkAlerts: json['showNetworkAlerts'] ?? true,
      developerMode: json['developerMode'] ?? false,
      requiresConfirmationForDangerousActions: json['requiresConfirmationForDangerousActions'] ?? true,
      autoCleanupEnabled: json['autoCleanupEnabled'] ?? false,
      cleanupFrequency: json.containsKey('cleanupFrequency')
          ? _parseCleanupTaskFrequency(json['cleanupFrequency'])
          : CleanupTaskFrequency.weekly,
      cleanupHour: json['cleanupHour'] ?? 2,
      cleanupMinute: json['cleanupMinute'] ?? 0,
      browserCleanupTargets: json.containsKey('browserCleanupTargets')
          ? _parseBrowserTargets(json['browserCleanupTargets'])
          : const [],
      secureDeletionEnabled: json['secureDeletionEnabled'] ?? false,
      secureDeletionPasses: json['secureDeletionPasses'] ?? 3,
      performanceConfig: json.containsKey('performanceConfig')
          ? PerformanceConfig.fromJson(json['performanceConfig'])
          : const PerformanceConfig(),
      cleanupTaskEnabled: json['cleanupTaskEnabled'] ?? false,
      cleanupTaskScheduleType: json.containsKey('cleanupTaskScheduleType')
          ? _parseCleanupScheduleType(json['cleanupTaskScheduleType'])
          : CleanupScheduleType.weekly,
      cleanupTaskScheduleHour: json['cleanupTaskScheduleHour'] ?? 3,
      cleanupTaskScheduleMinute: json['cleanupTaskScheduleMinute'] ?? 0,
      cleanupTaskTargets: json.containsKey('cleanupTaskTargets')
          ? _parseCleanupTaskTargets(json['cleanupTaskTargets'])
          : const [
              CleanupType.fileSystemCache,
              CleanupType.tempFiles,
            ],
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.toString().split('.').last,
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
      'cpuOptimizationEnabled': cpuOptimizationEnabled,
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
      'maxLogAgeDays': maxLogAgeDays,
      'cleanupLogFiles': cleanupLogFiles,
      'showNetworkAlerts': showNetworkAlerts,
      'developerMode': developerMode,
      'requiresConfirmationForDangerousActions': requiresConfirmationForDangerousActions,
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
      'cleanupTaskEnabled': cleanupTaskEnabled,
      'cleanupTaskScheduleType': cleanupTaskScheduleType.toString().split('.').last,
      'cleanupTaskScheduleHour': cleanupTaskScheduleHour,
      'cleanupTaskScheduleMinute': cleanupTaskScheduleMinute,
      'cleanupTaskTargets': cleanupTaskTargets
          .map((target) => target.toString().split('.').last)
          .toList(),
    };
  }

  /// 解析 ThemeMode
  static ThemeMode _parseThemeMode(String mode) {
    final modeLower = mode.toLowerCase();
    if (modeLower == 'light') return ThemeMode.light;
    if (modeLower == 'dark') return ThemeMode.dark;
    return ThemeMode.system; // Default value, including 'system' and all other cases
  }

  /// 解析 LogLevel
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

  /// 解析清理调度类型
  static CleanupScheduleType _parseCleanupScheduleType(String type) {
    switch (type.toLowerCase()) {
      case 'daily':
        return CleanupScheduleType.daily;
      case 'weekly':
        return CleanupScheduleType.weekly;
      case 'monthly':
        return CleanupScheduleType.monthly;
      case 'never':
        return CleanupScheduleType.never;
      default:
        return CleanupScheduleType.weekly;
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

  /// 解析 CleanupType 列表
  static List<CleanupType> _parseCleanupTypes(List<dynamic> types) {
    return types
        .map((type) => _parseCleanupType(type.toString()))
        .whereType<CleanupType>()
        .toList();
  }

  /// 解析清理任务目标列表
  static List<CleanupType> _parseCleanupTaskTargets(List<dynamic> targets) {
    return targets
        .map((target) => _parseCleanupType(target.toString()))
        .whereType<CleanupType>()
        .toList();
  }

  /// 解析单个 CleanupType
  static CleanupType? _parseCleanupType(String type) {
    switch (type.toLowerCase()) {
      case 'filesystemcache':
        return CleanupType.fileSystemCache;
      case 'systemservicescache':
        return CleanupType.systemServicesCache;
      case 'tempfiles':
        return CleanupType.tempFiles;
      case 'processworkingset':
        return CleanupType.processWorkingSet;
      default:
        return null;
    }
  }

  /// 解析 DiskCleanupOption 列表
  static List<DiskCleanupOption> _parseDiskCleanupOptions(List<dynamic> options) {
    return options
        .map((option) => _parseDiskCleanupOption(option.toString()))
        .whereType<DiskCleanupOption>()
        .toList();
  }

  /// 解析单个 DiskCleanupOption
  static DiskCleanupOption? _parseDiskCleanupOption(String option) {
    switch (option.toLowerCase()) {
      case 'tempfiles':
        return DiskCleanupOption.tempFiles;
      case 'browsercache':
        return DiskCleanupOption.browserCache;
      case 'windowsupdatecache':
        return DiskCleanupOption.windowsUpdateCache;
      case 'thumbnails':
        return DiskCleanupOption.thumbnails;
      case 'recyclebin':
        return DiskCleanupOption.recycleBin;
      case 'logfiles':
        return DiskCleanupOption.logFiles;
      default:
        return null;
    }
  }

  /// 解析 BrowserTarget 列表
  static List<BrowserTarget> _parseBrowserTargets(List<dynamic> targets) {
    return targets
        .map((target) => _parseBrowserTarget(target.toString()))
        .whereType<BrowserTarget>()
        .toList();
  }

  /// 解析单个 BrowserTarget
  static BrowserTarget? _parseBrowserTarget(String target) {
    switch (target.toLowerCase()) {
      case 'chrome':
        return BrowserTarget.chrome;
      case 'firefox':
        return BrowserTarget.firefox;
      case 'edge':
        return BrowserTarget.edge;
      case 'opera':
        return BrowserTarget.opera;
      case 'brave':
        return BrowserTarget.brave;
      default:
        return null;
    }
  }

  /// 创建配置副本并更新指定属性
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
    bool? cpuOptimizationEnabled,
    MemoryCleanLevel? memoryCleanLevel,
    List<CleanupType>? memoryCleanupTypes,
    List<DiskCleanupOption>? diskCleanupOptions,
    bool? optimizeTcpSettings,
    bool? flushDnsOnOptimization,
    List<String>? startupExceptions,
    List<String>? serviceExceptions,
    LogLevel? logLevel,
    int? maxLogSizeMB,
    int? maxLogAgeDays,
    bool? cleanupLogFiles,
    bool? showNetworkAlerts,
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
      cpuOptimizationEnabled: cpuOptimizationEnabled ?? this.cpuOptimizationEnabled,
      memoryCleanLevel: memoryCleanLevel ?? this.memoryCleanLevel,
      memoryCleanupTypes: memoryCleanupTypes ?? this.memoryCleanupTypes,
      diskCleanupOptions: diskCleanupOptions ?? this.diskCleanupOptions,
      optimizeTcpSettings: optimizeTcpSettings ?? this.optimizeTcpSettings,
      flushDnsOnOptimization: flushDnsOnOptimization ?? this.flushDnsOnOptimization,
      startupExceptions: startupExceptions ?? this.startupExceptions,
      serviceExceptions: serviceExceptions ?? this.serviceExceptions,
      logLevel: logLevel ?? this.logLevel,
      maxLogSizeMB: maxLogSizeMB ?? this.maxLogSizeMB,
      maxLogAgeDays: maxLogAgeDays ?? this.maxLogAgeDays,
      cleanupLogFiles: cleanupLogFiles ?? this.cleanupLogFiles,
      showNetworkAlerts: showNetworkAlerts ?? this.showNetworkAlerts,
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
  /// 窗口 X 坐标
  final int x;

  /// 窗口 Y 坐标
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
  const WindowConfig({
    this.x = 0,
    this.y = 0,
    this.width = 1024,
    this.height = 768,
    this.maximized = false,
    this.fullscreen = false,
  });

  /// 从 JSON 创建 WindowConfig 实例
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

  /// 转换为 JSON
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

  /// 创建窗口配置副本并更新指定属性
  WindowConfig copyWith({
    int? x,
    int? y,
    int? width,
    int? height,
    bool? maximized,
    bool? fullscreen,
  }) {
    return WindowConfig(
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      maximized: maximized ?? this.maximized,
      fullscreen: fullscreen ?? this.fullscreen,
    );
  }
}
