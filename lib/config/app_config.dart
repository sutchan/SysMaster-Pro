import 'package:flutter/material.dart';

/// Log level enumeration
enum LogLevel {
  verbose,
  debug,
  info,
  warning,
  error,
}

/// Memory cleaning level enumeration
enum MemoryCleanLevel {
  light,
  normal,
  aggressive,
}

/// Cleanup type enumeration
enum CleanupType {
  fileSystemCache,
  systemServicesCache,
  tempFiles,
  processWorkingSet,
}

/// Disk cleanup options enumeration
enum DiskCleanupOption {
  tempFiles,
  browserCache,
  windowsUpdateCache,
  thumbnails,
  recycleBin,
  logFiles,
}

/// Cleanup task frequency enumeration
enum CleanupTaskFrequency {
  daily,
  weekly,
  monthly,
  never,
}

/// Browser cleanup target enumeration
enum BrowserTarget {
  chrome,
  firefox,
  edge,
  opera,
  brave,
}

/// Performance configuration class
class PerformanceConfig {
  /// CPU performance mode
  final String cpuMode;

  /// Memory optimization strategy
  final String memoryStrategy;

  /// Disk optimization level
  final int diskOptimizationLevel;

  /// Network optimization options
  final Map<String, bool> networkOptions;

  /// Disk read speed threshold (KB/s)
  final int diskReadSpeedLowThreshold;

  /// Disk write speed threshold (KB/s)
  final int diskWriteSpeedLowThreshold;

  /// Memory warning threshold (MB)
  final int memoryWarningThreshold;

  /// Memory critical threshold (MB)
  final int memoryCriticalThreshold;

  /// CPU warning threshold (percentage)
  final int cpuWarningThreshold;

  /// CPU critical threshold (percentage)
  final int cpuCriticalThreshold;

  /// Whether performance monitoring is enabled
  final bool performanceMonitoring;

  /// Performance refresh interval in milliseconds
  final int performanceRefreshInterval;

  /// Whether performance alerts are enabled
  final bool performanceAlerts;

  /// Constructor  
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

  /// Create PerformanceConfig instance from JSON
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

  /// Convert to JSON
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

  /// Create a new PerformanceConfig instance, copying all properties from the current instance and updating the specified properties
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

/// Application configuration class
class AppConfig {
  /// Theme mode
  final ThemeMode themeMode;

  /// Dark theme
  final bool darkTheme;

  /// Auto start on boot
  final bool autoStart;

  /// Show notifications
  final bool showNotifications;

  /// Minimize to tray
  final bool minimizeToTray;

  /// Show system tray
  final bool showSystemTray;

  /// Refresh rate
  final int refreshRate;

  /// Language
  final String language;

  /// Check for updates
  final bool checkUpdates;

  /// Memory optimization enabled
  final bool memoryOptimizationEnabled;

  /// Startup optimization enabled
  final bool startupOptimizationEnabled;

  /// Services optimization enabled
  final bool servicesOptimizationEnabled;

  /// Disk cleanup enabled
  final bool diskCleanupEnabled;

  /// Network optimization enabled
  final bool networkOptimizationEnabled;

  /// CPU optimization enabled
  final bool cpuOptimizationEnabled;

  /// Memory cleaning level
  final MemoryCleanLevel memoryCleanLevel;

  /// Memory cleanup type list
  final List<CleanupType> memoryCleanupTypes;

  /// Disk cleanup options list
  final List<DiskCleanupOption> diskCleanupOptions;

  /// Whether to optimize TCP settings
  final bool optimizeTcpSettings;

  /// Whether to flush DNS when optimizing
  final bool flushDnsOnOptimization;

  /// Startup exclusion list
  final List<String> startupExceptions;

  /// Service exclusion list
  final List<String> serviceExceptions;

  /// Log level
  final LogLevel logLevel;

  /// Maximum log size (MB)
  final int maxLogSizeMB;

  /// Maximum log age in days
  final int maxLogAgeDays;

  /// Cleanup log files
  final bool cleanupLogFiles;

  /// Show network alerts
  final bool showNetworkAlerts;

  /// Developer mode
  final bool developerMode;

  /// Dangerous operations require confirmation
  final bool requiresConfirmationForDangerousActions;

  /// Auto cleanup enabled
  final bool autoCleanupEnabled;

  /// Cleanup task frequency
  final CleanupTaskFrequency cleanupFrequency;

  /// Cleanup hour
  final int cleanupHour;

  /// Cleanup minute
  final int cleanupMinute;

  /// Browser cleanup target list
  final List<BrowserTarget> browserCleanupTargets;

  /// Secure deletion enabled
  final bool secureDeletionEnabled;

  /// Secure deletion passes
  final int secureDeletionPasses;

  /// Performance configuration
  final PerformanceConfig performanceConfig;

  /// Constructor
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
  });

  /// Get default configuration instance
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
      cpuOptimizationEnabled: true,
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
      maxLogAgeDays: 7,
      cleanupLogFiles: true,
      showNetworkAlerts: true,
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

  /// Create AppConfig instance from JSON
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
          : PerformanceConfig(),
    );
  }

  /// Convert to JSON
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
    };
  }

  /// Parse ThemeMode
  static ThemeMode _parseThemeMode(String mode) {
    final modeLower = mode.toLowerCase();
    if (modeLower == 'light') return ThemeMode.light;
    if (modeLower == 'dark') return ThemeMode.dark;
    return ThemeMode.system; // Default value, including 'system' and all other cases
  }

  /// Parse LogLevel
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

  /// Parse cleanup task frequency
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

  /// Parse memory cleaning level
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

  /// Parse CleanupType list
  static List<CleanupType> _parseCleanupTypes(List<dynamic> types) {
    return types
        .map((type) => _parseCleanupType(type.toString()))
        .whereType<CleanupType>()
        .toList();
  }

  /// Parse single CleanupType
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

  /// Parse DiskCleanupOption list
  static List<DiskCleanupOption> _parseDiskCleanupOptions(List<dynamic> options) {
    return options
        .map((option) => _parseDiskCleanupOption(option.toString()))
        .whereType<DiskCleanupOption>()
        .toList();
  }

  /// Parse single DiskCleanupOption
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

  /// Parse BrowserTarget list
  static List<BrowserTarget> _parseBrowserTargets(List<dynamic> targets) {
    return targets
        .map((target) => _parseBrowserTarget(target.toString()))
        .whereType<BrowserTarget>()
        .toList();
  }

  /// Parse single BrowserTarget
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

  /// Create a copy of the configuration, allowing updates to specified properties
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

/// Window configuration class
class WindowConfig {
  /// Window X coordinate
  final int x;

  /// Window Y coordinate
  final int y;

  /// Window width
  final int width;

  /// Window height
  final int height;

  /// Whether the window is maximized
  final bool maximized;

  /// Whether the window is fullscreen
  final bool fullscreen;

  /// Constructor
  const WindowConfig({
    this.x = 0,
    this.y = 0,
    this.width = 1024,
    this.height = 768,
    this.maximized = false,
    this.fullscreen = false,
  });

  /// Create WindowConfig instance from JSON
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

  /// Convert to JSON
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

  /// Create a copy of the window configuration, allowing updates to specified properties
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
