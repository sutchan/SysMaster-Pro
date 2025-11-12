import 'package:flutter/material.dart';

/// 鏃ュ織绾у埆鏋氫妇
enum LogLevel {
  verbose,
  debug,
  info,
  warning,
  error,
}

/// 鍐呭瓨娓呯悊绾у埆鏋氫妇
enum MemoryCleanLevel {
  light,
  normal,
  aggressive,
}

/// 娓呯悊绫诲瀷鏋氫妇
enum CleanupType {
  fileSystemCache,
  systemServicesCache,
  tempFiles,
  processWorkingSet,
}

/// 纾佺洏娓呯悊閫夐」鏋氫妇
enum DiskCleanupOption {
  tempFiles,
  browserCache,
  windowsUpdateCache,
  thumbnails,
  recycleBin,
  logFiles,
}

/// 娓呯悊浠诲姟棰戠巼鏋氫妇
enum CleanupTaskFrequency {
  daily,
  weekly,
  monthly,
  never,
}

/// 娴忚鍣ㄦ竻鐞嗙洰鏍囨灇涓緀num BrowserTarget {
  chrome,
  firefox,
  edge,
  opera,
  brave,
}

/// 鎬ц兘閰嶇疆绫?class PerformanceConfig {
  /// CPU鎬ц兘妯″紡
  final String cpuMode;

  /// 鍐呭瓨浼樺寲绛栫暐
  final String memoryStrategy;

  /// 纾佺洏浼樺寲绾у埆
  final int diskOptimizationLevel;

  /// 缃戠粶浼樺寲閫夐」
  final Map<String, bool> networkOptions;

  /// 纾佺洏璇诲彇閫熷害闃堝€?(KB/s)
  final int diskReadSpeedLowThreshold;

  /// 纾佺洏鍐欏叆閫熷害闃堝€?(KB/s)
  final int diskWriteSpeedLowThreshold;

  /// 鍐呭瓨璀﹀憡闃堝€?(MB)
  final int memoryWarningThreshold;

  /// 鍐呭瓨涓寸晫闃堝€?(MB)
  final int memoryCriticalThreshold;

  /// CPU璀﹀憡闃堝€?(鐧惧垎姣?
  final int cpuWarningThreshold;

  /// CPU涓寸晫闃堝€?(鐧惧垎姣?
  final int cpuCriticalThreshold;

  /// 鏋勯€犲嚱鏁?  const PerformanceConfig({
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
  });

  /// 浠嶫SON鍒涘缓PerformanceConfig瀹炰緥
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
    );
  }

  /// 杞崲涓篔SON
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

  /// 鍒涘缓涓€涓柊鐨凱erformanceConfig瀹炰緥锛屽鍒剁幇鏈夊疄渚嬬殑灞炴€у苟鏇存柊鎸囧畾鐨勫睘鎬?  PerformanceConfig copyWith({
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

/// 搴旂敤閰嶇疆绫?class AppConfig {
  /// 涓婚妯″紡
  final ThemeMode themeMode;

  /// 娣辫壊涓婚
  final bool darkTheme;

  /// 寮€鏈鸿嚜鍚姩
  final bool autoStart;

  /// 鏄剧ず閫氱煡
  final bool showNotifications;

  /// 鏈€灏忓寲鍒版墭鐩?  final bool minimizeToTray;

  /// 鏄剧ず绯荤粺鎵樼洏
  final bool showSystemTray;

  /// 鏇存柊棰戠巼
  final int refreshRate;

  /// 璇█
  final String language;

  /// 妫€娴嬫洿鏂? final bool checkUpdates;

  /// 鍐呭瓨浼樺寲鏄惁鍚敤
  final bool memoryOptimizationEnabled;

  /// 鍚姩浼樺寲鏄惁鍚敤
  final bool startupOptimizationEnabled;

  /// 鏈嶅姟浼樺寲鏄惁鍚敤
  final bool servicesOptimizationEnabled;

  /// 纾佺洏娓呯悊鏄惁鍚敤
  final bool diskCleanupEnabled;

  /// 缃戠粶浼樺寲鏄惁鍚敤
  final bool networkOptimizationEnabled;

  /// CPU浼樺寲鏄惁鍚敤
  final bool cpuOptimizationEnabled;

  /// 鍐呭瓨娓呯悊绾у埆
  final MemoryCleanLevel memoryCleanLevel;

  /// 鍐呭瓨娓呯悊绫诲瀷鍒楄〃
  final List<CleanupType> memoryCleanupTypes;

  /// 纾佺洏娓呯悊閫夐」鍒楄〃
  final List<DiskCleanupOption> diskCleanupOptions;

  /// 鏄惁浼樺寲TCP璁剧疆
  final bool optimizeTcpSettings;

  /// 浼樺寲鏃舵槸鍚﹀埛鏂癉NS
  final bool flushDnsOnOptimization;

  /// 鍚姩椤规帓闄ゅ垪琛?  final List<String> startupExceptions;

  /// 鏈嶅姟鎺掗櫎鍒楄〃
  final List<String> serviceExceptions;

  /// 鏃ュ織绾у埆
  final LogLevel logLevel;

  /// 鏈€澶ф棩蹇楀ぇ灏?MB)
  final int maxLogSizeMB;

  /// 寮€鍙戣€呮ā寮?  final bool developerMode;

  /// 鍗遍櫓鎿嶄綔闇€瑕佺‘璁?  final bool requiresConfirmationForDangerousActions;

  /// 鑷姩娓呯悊鏄惁鍚敤
  final bool autoCleanupEnabled;

  /// 娓呯悊浠诲姟棰戠巼
  final CleanupTaskFrequency cleanupFrequency;

  /// 娓呯悊灏忔椂
  final int cleanupHour;

  /// 娓呯悊鍒嗛挓
  final int cleanupMinute;

  /// 娴忚鍣ㄦ竻鐞嗙洰鏍囧垪琛?  final List<BrowserTarget> browserCleanupTargets;

  /// 瀹夊叏鍒犻櫎鏄惁鍚敤
  final bool secureDeletionEnabled;

  /// 瀹夊叏鍒犻櫎娆℃暟
  final int secureDeletionPasses;

  /// 鎬ц兘閰嶇疆
  final PerformanceConfig performanceConfig;

  /// 鏋勯€犲嚱鏁? const AppConfig({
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

  /// 鑾峰彇榛樿閰嶇疆瀹炰緥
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

  /// 浠嶫SON鍒涘缓AppConfig瀹炰緥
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

  /// 杞崲涓篔SON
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

  /// 瑙ｆ瀽ThemeMode
  static ThemeMode _parseThemeMode(String mode) {
    final modeLower = mode.toLowerCase();
    if (modeLower == 'light') return ThemeMode.light;
    if (modeLower == 'dark') return ThemeMode.dark;
    return ThemeMode.system; // 榛樿鍊硷紝鍖呮嫭'system'鍜屾墍鏈夊叾浠栨儏鍐?  }

  /// 瑙ｆ瀽LogLevel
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

  /// 瑙ｆ瀽娓呯悊浠诲姟棰戠巼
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

  /// 瑙ｆ瀽鍐呭瓨娓呯悊绾у埆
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

  /// 瑙ｆ瀽CleanupType鍒楄〃
  static List<CleanupType> _parseCleanupTypes(List<dynamic> types) {
    return types
        .map((type) => _parseCleanupType(type.toString()))
        .whereType<CleanupType>()
        .toList();
  }

  /// 瑙ｆ瀽鍗曚釜CleanupType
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

  /// 瑙ｆ瀽DiskCleanupOption鍒楄〃
  static List<DiskCleanupOption> _parseDiskCleanupOptions(List<dynamic> options) {
    return options
        .map((option) => _parseDiskCleanupOption(option.toString()))
        .whereType<DiskCleanupOption>()
        .toList();
  }

  /// 瑙ｆ瀽鍗曚釜DiskCleanupOption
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

  /// 瑙ｆ瀽BrowserTarget鍒楄〃
  static List<BrowserTarget> _parseBrowserTargets(List<dynamic> targets) {
    return targets
        .map((target) => _parseBrowserTarget(target.toString()))
        .whereType<BrowserTarget>()
        .toList();
  }

  /// 瑙ｆ瀽鍗曚釜BrowserTarget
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

  /// 鍒涘缓閰嶇疆鐨勫壇鏈紝鍏佽鏇存柊鎸囧畾灞炴€? AppConfig copyWith({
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

/// 缁愭褰涢柊宥囩枂缁?class WindowConfig {
  /// 缁愭褰沊閸ф劖鐖?  final int x;

  /// 缁愭褰沋閸ф劖鐖?  final int y;

  /// 缁愭褰涚€硅棄瀹?  final int width;

  /// 缁愭褰涙妯哄
  final int height;

  /// 鏄惁閺堚偓婢堆冨
  final bool maximized;

  /// 鏄惁閸忋劌鐫?  final bool fullscreen;

  /// 閺嬪嫰鈧姴鍤遍弫?  const WindowConfig({
    this.x = 0,
    this.y = 0,
    this.width = 1024,
    this.height = 768,
    this.maximized = false,
    this.fullscreen = false,
  });

  /// 娴犲东SON閸掓稑缂揥indowConfig鐎圭偘绶?  factory WindowConfig.fromJson(Map<String, dynamic> json) {
    return WindowConfig(
      x: json['x'] ?? 0,
      y: json['y'] ?? 0,
      width: json['width'] ?? 1024,
      height: json['height'] ?? 768,
      maximized: json['maximized'] ?? false,
      fullscreen: json['fullscreen'] ?? false,
    );
  }

  /// 鏉烆剚宕叉稉绡擲ON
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

  /// 閸掓稑缂撶粣妤€褰涢柊宥囩枂閻ㄥ嫬澹囬張?  WindowConfig copyWith({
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
