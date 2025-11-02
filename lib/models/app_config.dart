import 'package:flutter/material.dart';

/// 内存清理级别枚举
enum MemoryCleanLevel {
  light, // 轻量级清理
  normal, // 常规清理
  aggressive // 激进清理
}

/// 清理类型枚举
enum CleanupType {
  fileSystemCache, // 文件系统缓存
  systemServicesCache, // 系统服务缓存
  processWorkingSet, // 进程工作集
  pageFile, // 页面文件
  tempFiles // 临时文件
}

/// 磁盘清理选项枚举
enum DiskCleanupOption {
  tempFiles, // 临时文件
  browserCache, // 浏览器缓存
  windowsUpdateCache, // Windows更新缓存
  recycleBin, // 回收站
}

/// 清理任务频率枚举
enum CleanupTaskFrequency {
  daily, // 每天
  weekly, // 每周
  monthly, // 每月
  never, // 从不
}

/// 应用程序配置类 - 简化版本，直接包含设置页面需要的所有配置项
class AppConfig {
  /// 主题模式 (system, light, dark)
  ThemeMode themeMode;

  /// 是否深色主题
  bool darkTheme;

  /// 是否随系统启动
  bool autoStart;

  /// 是否显示通知
  bool showNotifications;

  /// 是否最小化到托盘
  bool minimizeToTray;

  /// 是否显示系统托盘
  bool showSystemTray;

  /// 数据刷新频率（秒）
  int refreshRate;

  /// 语言设置
  String language;

  /// 是否自动检查更新
  bool checkUpdates;

  /// 系统优化相关设置
  bool memoryOptimizationEnabled;
  bool startupOptimizationEnabled;
  bool servicesOptimizationEnabled;
  bool diskCleanupEnabled;
  bool networkOptimizationEnabled;

  /// 内存清理配置
  MemoryCleanLevel memoryCleanLevel;
  List<CleanupType> memoryCleanupTypes;

  /// 磁盘清理配置
  List<DiskCleanupOption> diskCleanupOptions;

  /// 网络优化配置
  bool optimizeTcpSettings;
  bool flushDnsOnOptimization;

  /// 启动优化配置
  List<String> startupExceptions;

  /// 服务优化配置
  List<String> serviceExceptions;

  /// 日志级别
  String logLevel;

  /// 最大日志文件大小（MB）
  int maxLogSizeMB;

  /// 高级设置
  bool developerMode;
  bool requiresConfirmationForDangerousActions;

  /// 清理任务配置
  bool autoCleanupEnabled;
  CleanupTaskFrequency cleanupFrequency;
  int cleanupHour;
  int cleanupMinute;
  List<String> browserCleanupTargets;
  bool secureDeletionEnabled;
  int secureDeletionPasses;
  
  /// 性能监控配置
  PerformanceConfig performanceConfig;

  /// 静态方法，返回默认配置
  static AppConfig defaultConfig() {
    return AppConfig(
      themeMode: ThemeMode.system,
      darkTheme: false,
      autoStart: false,
      showNotifications: true,
      minimizeToTray: true,
      showSystemTray: true,
      refreshRate: 3,
      language: 'zh_CN',
      checkUpdates: true,
      memoryOptimizationEnabled: true,
      startupOptimizationEnabled: false,
      servicesOptimizationEnabled: false,
      diskCleanupEnabled: false,
      networkOptimizationEnabled: false,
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
      logLevel: 'info',
      maxLogSizeMB: 20,
      developerMode: false,
      requiresConfirmationForDangerousActions: true,
      autoCleanupEnabled: false,
      cleanupFrequency: CleanupTaskFrequency.weekly,
      cleanupHour: 2,
      cleanupMinute: 0,
      browserCleanupTargets: ['chrome', 'edge'],
      secureDeletionEnabled: false,
      secureDeletionPasses: 3,
      performanceConfig: PerformanceConfig(),
    );
  }

  /// 构造函数
  AppConfig({
    this.themeMode = ThemeMode.system,
    this.darkTheme = false,
    this.autoStart = false,
    this.showNotifications = true,
    this.minimizeToTray = true,
    this.showSystemTray = true,
    this.refreshRate = 3,
    this.language = 'zh_CN',
    this.checkUpdates = true,
    this.memoryOptimizationEnabled = true,
    this.startupOptimizationEnabled = true,
    this.servicesOptimizationEnabled = true,
    this.diskCleanupEnabled = true,
    this.networkOptimizationEnabled = true,
    MemoryCleanLevel? memoryCleanLevel,
    List<CleanupType>? memoryCleanupTypes,
    List<DiskCleanupOption>? diskCleanupOptions,
    this.optimizeTcpSettings = true,
    this.flushDnsOnOptimization = true,
    List<String>? startupExceptions,
    List<String>? serviceExceptions,
    this.logLevel = 'info',
    this.maxLogSizeMB = 20,
    this.developerMode = false,
    this.requiresConfirmationForDangerousActions = true,
    this.autoCleanupEnabled = false,
    CleanupTaskFrequency? cleanupFrequency,
    this.cleanupHour = 2,
    this.cleanupMinute = 0,
    List<String>? browserCleanupTargets,
    this.secureDeletionEnabled = false,
    this.secureDeletionPasses = 3,
    PerformanceConfig? performanceConfig,
  })  : memoryCleanLevel = memoryCleanLevel ?? MemoryCleanLevel.normal,
        memoryCleanupTypes = memoryCleanupTypes ??
            [
              CleanupType.fileSystemCache,
              CleanupType.systemServicesCache,
              CleanupType.tempFiles,
              CleanupType.processWorkingSet
            ],
        diskCleanupOptions = diskCleanupOptions ??
            [DiskCleanupOption.tempFiles, DiskCleanupOption.browserCache],
        startupExceptions = startupExceptions ?? [],
        serviceExceptions = serviceExceptions ?? [],
        cleanupFrequency = cleanupFrequency ?? CleanupTaskFrequency.weekly,
        browserCleanupTargets = browserCleanupTargets ?? ['chrome', 'edge'],
        performanceConfig = performanceConfig ?? PerformanceConfig();

  /// 从JSON创建配置
  factory AppConfig.fromJson(Map<String, dynamic> json) {
    // 将字符串转换为ThemeMode
    ThemeMode getThemeMode(String mode) {
      switch (mode) {
        case 'light':
          return ThemeMode.light;
        case 'dark':
          return ThemeMode.dark;
        case 'system':
        default:
          return ThemeMode.system;
      }
    }

    return AppConfig(
      themeMode: getThemeMode(
          json.containsKey('themeMode') ? json['themeMode'] : 'system'),
      darkTheme: json.containsKey('darkTheme') ? json['darkTheme'] : false,
      autoStart: json.containsKey('autoStart') ? json['autoStart'] : false,
      showNotifications: json.containsKey('showNotifications')
          ? json['showNotifications']
          : true,
      minimizeToTray:
          json.containsKey('minimizeToTray') ? json['minimizeToTray'] : true,
      showSystemTray:
          json.containsKey('showSystemTray') ? json['showSystemTray'] : true,
      refreshRate: json.containsKey('refreshRate') ? json['refreshRate'] : 3,
      language: json.containsKey('language') ? json['language'] : 'zh_CN',
      checkUpdates:
          json.containsKey('checkUpdates') ? json['checkUpdates'] : true,
      memoryOptimizationEnabled: json.containsKey('memoryOptimizationEnabled')
          ? json['memoryOptimizationEnabled']
          : true,
      startupOptimizationEnabled: json.containsKey('startupOptimizationEnabled')
          ? json['startupOptimizationEnabled']
          : true,
      servicesOptimizationEnabled:
          json.containsKey('servicesOptimizationEnabled')
              ? json['servicesOptimizationEnabled']
              : true,
      diskCleanupEnabled: json.containsKey('diskCleanupEnabled')
          ? json['diskCleanupEnabled']
          : true,
      networkOptimizationEnabled: json.containsKey('networkOptimizationEnabled')
          ? json['networkOptimizationEnabled']
          : true,
      memoryCleanLevel:
          _parseMemoryCleanLevel(json['memoryCleanLevel'] ?? 'normal'),
      memoryCleanupTypes: _parseCleanupTypes(json['memoryCleanupTypes']),
      diskCleanupOptions: _parseDiskCleanupOptions(json['diskCleanupOptions']),
      optimizeTcpSettings: json.containsKey('optimizeTcpSettings')
          ? json['optimizeTcpSettings']
          : true,
      flushDnsOnOptimization: json.containsKey('flushDnsOnOptimization')
          ? json['flushDnsOnOptimization']
          : true,
      startupExceptions: json.containsKey('startupExceptions')
          ? List<String>.from(json['startupExceptions'])
          : [],
      serviceExceptions: json.containsKey('serviceExceptions')
          ? List<String>.from(json['serviceExceptions'])
          : [],
      logLevel: json.containsKey('logLevel') ? json['logLevel'] : 'info',
      maxLogSizeMB:
          json.containsKey('maxLogSizeMB') ? json['maxLogSizeMB'] : 20,
      developerMode:
          json.containsKey('developerMode') ? json['developerMode'] : false,
      requiresConfirmationForDangerousActions:
          json.containsKey('requiresConfirmationForDangerousActions')
              ? json['requiresConfirmationForDangerousActions']
              : true,
      autoCleanupEnabled: json.containsKey('autoCleanupEnabled')
          ? json['autoCleanupEnabled']
          : false,
      cleanupFrequency:
          _parseCleanupTaskFrequency(json['cleanupFrequency'] ?? 'weekly'),
      cleanupHour: json.containsKey('cleanupHour') ? json['cleanupHour'] : 2,
      cleanupMinute:
          json.containsKey('cleanupMinute') ? json['cleanupMinute'] : 0,
      browserCleanupTargets: json.containsKey('browserCleanupTargets')
          ? List<String>.from(json['browserCleanupTargets'])
          : ['chrome', 'edge'],
      secureDeletionEnabled: json.containsKey('secureDeletionEnabled')
          ? json['secureDeletionEnabled']
          : false,
      secureDeletionPasses: json.containsKey('secureDeletionPasses')
          ? json['secureDeletionPasses']
          : 3,
      performanceConfig: json.containsKey('performanceConfig')
          ? PerformanceConfig.fromJson(json['performanceConfig'])
          : PerformanceConfig(),
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    // 将ThemeMode转换为字符串
    String themeModeToString(ThemeMode mode) {
      switch (mode) {
        case ThemeMode.light:
          return 'light';
        case ThemeMode.dark:
          return 'dark';
        case ThemeMode.system:
          return 'system';
      }
      // 理论上不会执行到这里，因为已经涵盖了所有可能的ThemeMode值
    }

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
      'logLevel': logLevel,
      'maxLogSizeMB': maxLogSizeMB,
      'developerMode': developerMode,
      'requiresConfirmationForDangerousActions':
          requiresConfirmationForDangerousActions,
      'autoCleanupEnabled': autoCleanupEnabled,
      'cleanupFrequency': cleanupFrequency.toString().split('.').last,
      'cleanupHour': cleanupHour,
      'cleanupMinute': cleanupMinute,
      'browserCleanupTargets': browserCleanupTargets,
      'secureDeletionEnabled': secureDeletionEnabled,
      'secureDeletionPasses': secureDeletionPasses,
      'performanceConfig': performanceConfig.toJson(),
    };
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
            case 'processworkingset':
              types.add(CleanupType.processWorkingSet);
              break;
            case 'pagefile':
              types.add(CleanupType.pageFile);
              break;
            case 'tempfiles':
              types.add(CleanupType.tempFiles);
              break;
          }
        }
      }
      return types;
    }
    // 默认返回基本清理类型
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

  /// 构造函数
  const WindowConfig({
    this.x = 10,
    this.y = 10,
    this.width = 1280,
    this.height = 720,
    this.maximized = false,
  });

  /// 从JSON创建配置
  factory WindowConfig.fromJson(Map<String, dynamic> json) {
    return WindowConfig(
      x: json.containsKey('x') ? json['x'] : 10,
      y: json.containsKey('y') ? json['y'] : 10,
      width: json.containsKey('width') ? json['width'] : 1280,
      height: json.containsKey('height') ? json['height'] : 720,
      maximized: json.containsKey('maximized') ? json['maximized'] : false,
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
    };
  }
}

/// 通用配置类
class GeneralConfig {
  /// 是否最小化到托盘
  final bool minimizeToTray;

  /// 是否随系统启动
  final bool startWithWindows;

  /// 是否自动检查更新
  final bool checkUpdatesAutomatically;

  /// 主题设置
  final String theme;

  /// 颜色方案
  final String colorScheme;

  /// 字体大小
  final double fontSize;

  /// 是否开启高级模式
  final bool advancedMode;

  /// 启动项优化例外列表
  final List<String> startupExceptions;

  /// 服务优化例外列表
  final List<String> serviceExceptions;

  /// 日志级别
  final String logLevel;

  /// 构造函数
  const GeneralConfig({
    this.minimizeToTray = true,
    this.startWithWindows = false,
    this.checkUpdatesAutomatically = true,
    this.theme = 'Light',
    this.colorScheme = 'Default',
    this.fontSize = 9.75,
    this.advancedMode = false,
    this.startupExceptions = const [],
    this.serviceExceptions = const [],
    this.logLevel = 'Info',
  });

  /// 从JSON创建配置
  factory GeneralConfig.fromJson(Map<String, dynamic> json) {
    return GeneralConfig(
      minimizeToTray:
          json.containsKey('minimizeToTray') ? json['minimizeToTray'] : true,
      startWithWindows: json.containsKey('startWithWindows')
          ? json['startWithWindows']
          : false,
      checkUpdatesAutomatically: json.containsKey('checkUpdatesAutomatically')
          ? json['checkUpdatesAutomatically']
          : true,
      theme: json.containsKey('theme') ? json['theme'] : 'Light',
      colorScheme:
          json.containsKey('colorScheme') ? json['colorScheme'] : 'Default',
      fontSize: json.containsKey('fontSize') ? json['fontSize'] : 9.75,
      advancedMode:
          json.containsKey('advancedMode') ? json['advancedMode'] : false,
      startupExceptions: json.containsKey('startupExceptions')
          ? List<String>.from(json['startupExceptions'])
          : const [],
      serviceExceptions: json.containsKey('serviceExceptions')
          ? List<String>.from(json['serviceExceptions'])
          : const [],
      logLevel: json.containsKey('logLevel') ? json['logLevel'] : 'Info',
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'minimizeToTray': minimizeToTray,
      'startWithWindows': startWithWindows,
      'checkUpdatesAutomatically': checkUpdatesAutomatically,
      'theme': theme,
      'colorScheme': colorScheme,
      'fontSize': fontSize,
      'advancedMode': advancedMode,
      'startupExceptions': startupExceptions,
      'serviceExceptions': serviceExceptions,
      'logLevel': logLevel,
    };
  }

  /// 创建一个新的配置对象，保留原对象的属性，替换指定的属性
  GeneralConfig copyWith({
    bool? minimizeToTray,
    bool? startWithWindows,
    bool? checkUpdatesAutomatically,
    String? theme,
    String? colorScheme,
    double? fontSize,
    bool? advancedMode,
    List<String>? startupExceptions,
    List<String>? serviceExceptions,
    String? logLevel,
  }) {
    return GeneralConfig(
      minimizeToTray: minimizeToTray ?? this.minimizeToTray,
      startWithWindows: startWithWindows ?? this.startWithWindows,
      checkUpdatesAutomatically:
          checkUpdatesAutomatically ?? this.checkUpdatesAutomatically,
      theme: theme ?? this.theme,
      colorScheme: colorScheme ?? this.colorScheme,
      fontSize: fontSize ?? this.fontSize,
      advancedMode: advancedMode ?? this.advancedMode,
      startupExceptions: startupExceptions ?? this.startupExceptions,
      serviceExceptions: serviceExceptions ?? this.serviceExceptions,
      logLevel: logLevel ?? this.logLevel,
    );
  }
}

/// 性能监控配置类
class PerformanceConfig {
  /// 是否启用性能监控
  final bool enabled;

  /// 采样间隔（秒）
  final int samplingInterval;

  /// 是否监控CPU
  final bool monitorCpu;

  /// 是否监控内存
  final bool monitorMemory;

  /// 是否监控磁盘
  final bool monitorDisk;

  /// 是否监控网络
  final bool monitorNetwork;

  /// CPU使用率警告阈值（%）
  final int cpuWarningThreshold;

  /// 内存使用率警告阈值（%）
  final int memoryWarningThreshold;

  /// 磁盘使用率警告阈值（%）
  final int diskWarningThreshold;
  
  /// 磁盘读速度低警告阈值（KB/s）
  final int diskReadSpeedLowThreshold;
  
  /// 磁盘写速度低警告阈值（KB/s）
  final int diskWriteSpeedLowThreshold;

  /// 构造函数
  const PerformanceConfig({
    this.enabled = true,
    this.samplingInterval = 1,
    this.monitorCpu = true,
    this.monitorMemory = true,
    this.monitorDisk = true,
    this.monitorNetwork = true,
    this.cpuWarningThreshold = 80,
    this.memoryWarningThreshold = 75,
    this.diskWarningThreshold = 85,
    this.diskReadSpeedLowThreshold = 1000,
    this.diskWriteSpeedLowThreshold = 500,
  });

  /// 从JSON创建配置
  factory PerformanceConfig.fromJson(Map<String, dynamic> json) {
    return PerformanceConfig(
      enabled: json.containsKey('enabled') ? json['enabled'] : true,
      samplingInterval:
          json.containsKey('samplingInterval') ? json['samplingInterval'] : 1,
      monitorCpu: json.containsKey('monitorCpu') ? json['monitorCpu'] : true,
      monitorMemory:
          json.containsKey('monitorMemory') ? json['monitorMemory'] : true,
      monitorDisk: json.containsKey('monitorDisk') ? json['monitorDisk'] : true,
      monitorNetwork:
          json.containsKey('monitorNetwork') ? json['monitorNetwork'] : true,
      cpuWarningThreshold: json.containsKey('cpuWarningThreshold')
          ? json['cpuWarningThreshold']
          : 80,
      memoryWarningThreshold: json.containsKey('memoryWarningThreshold')
          ? json['memoryWarningThreshold']
          : 75,
      diskWarningThreshold: json.containsKey('diskWarningThreshold')
          ? json['diskWarningThreshold']
          : 85,
      diskReadSpeedLowThreshold: json.containsKey('diskReadSpeedLowThreshold')
          ? json['diskReadSpeedLowThreshold']
          : 1000,
      diskWriteSpeedLowThreshold: json.containsKey('diskWriteSpeedLowThreshold')
          ? json['diskWriteSpeedLowThreshold']
          : 500,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'samplingInterval': samplingInterval,
      'monitorCpu': monitorCpu,
      'monitorMemory': monitorMemory,
      'monitorDisk': monitorDisk,
      'monitorNetwork': monitorNetwork,
      'cpuWarningThreshold': cpuWarningThreshold,
      'memoryWarningThreshold': memoryWarningThreshold,
      'diskWarningThreshold': diskWarningThreshold,
      'diskReadSpeedLowThreshold': diskReadSpeedLowThreshold,
      'diskWriteSpeedLowThreshold': diskWriteSpeedLowThreshold,
    };
  }

  /// 创建一个新的配置对象，保留原对象的属性，替换指定的属性
  PerformanceConfig copyWith({
    bool? enabled,
    int? samplingInterval,
    bool? monitorCpu,
    bool? monitorMemory,
    bool? monitorDisk,
    bool? monitorNetwork,
    int? cpuWarningThreshold,
    int? memoryWarningThreshold,
    int? diskWarningThreshold,
    int? diskReadSpeedLowThreshold,
    int? diskWriteSpeedLowThreshold,
  }) {
    return PerformanceConfig(
      enabled: enabled ?? this.enabled,
      samplingInterval: samplingInterval ?? this.samplingInterval,
      monitorCpu: monitorCpu ?? this.monitorCpu,
      monitorMemory: monitorMemory ?? this.monitorMemory,
      monitorDisk: monitorDisk ?? this.monitorDisk,
      monitorNetwork: monitorNetwork ?? this.monitorNetwork,
      cpuWarningThreshold: cpuWarningThreshold ?? this.cpuWarningThreshold,
      memoryWarningThreshold:
          memoryWarningThreshold ?? this.memoryWarningThreshold,
      diskWarningThreshold: diskWarningThreshold ?? this.diskWarningThreshold,
      diskReadSpeedLowThreshold: diskReadSpeedLowThreshold ?? this.diskReadSpeedLowThreshold,
      diskWriteSpeedLowThreshold: diskWriteSpeedLowThreshold ?? this.diskWriteSpeedLowThreshold,
    );
  }
}

/// 代理配置类
class ProxyConfig {
  /// 是否启用代理
  final bool enabled;

  /// 代理类型
  final String type;

  /// 代理服务器地址
  final String host;

  /// 代理服务器端口
  final int port;

  /// 是否需要身份验证
  final bool requiresAuth;

  /// 用户名
  final String username;

  /// 密码
  final String password;

  /// 不使用代理的地址列表
  final List<String> noProxyList;

  /// 构造函数
  const ProxyConfig({
    this.enabled = false,
    this.type = 'http',
    this.host = '127.0.0.1',
    this.port = 8080,
    this.requiresAuth = false,
    this.username = '',
    this.password = '',
    this.noProxyList = const [],
  });

  /// 从JSON创建配置
  factory ProxyConfig.fromJson(Map<String, dynamic> json) {
    return ProxyConfig(
      enabled: json.containsKey('enabled') ? json['enabled'] : false,
      type: json.containsKey('type') ? json['type'] : 'http',
      host: json.containsKey('host') ? json['host'] : '127.0.0.1',
      port: json.containsKey('port') ? json['port'] : 8080,
      requiresAuth:
          json.containsKey('requiresAuth') ? json['requiresAuth'] : false,
      username: json.containsKey('username') ? json['username'] : '',
      password: json.containsKey('password') ? json['password'] : '',
      noProxyList: json.containsKey('noProxyList')
          ? List<String>.from(json['noProxyList'])
          : const [],
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'type': type,
      'host': host,
      'port': port,
      'requiresAuth': requiresAuth,
      'username': username,
      'password': password,
      'noProxyList': noProxyList,
    };
  }
}

/// 内存优化配置类
class MemoryConfig {
  /// 是否启用自动内存清理
  final bool autoCleanupEnabled;

  /// 清理间隔（分钟）
  final int cleanupInterval;

  /// 清理级别
  final String cleanupLevel;

  /// 清理类型列表
  final List<String> cleanupTypes;

  /// 内存使用率阈值（%）
  final int memoryUsageThreshold;

  /// 构造函数
  const MemoryConfig({
    this.autoCleanupEnabled = true,
    this.cleanupInterval = 30,
    this.cleanupLevel = 'normal',
    this.cleanupTypes = const [
      'fileSystemCache',
      'systemServicesCache',
      'tempFiles'
    ],
    this.memoryUsageThreshold = 80,
  });

  /// 从JSON创建配置
  factory MemoryConfig.fromJson(Map<String, dynamic> json) {
    return MemoryConfig(
      autoCleanupEnabled: json.containsKey('autoCleanupEnabled')
          ? json['autoCleanupEnabled']
          : true,
      cleanupInterval:
          json.containsKey('cleanupInterval') ? json['cleanupInterval'] : 30,
      cleanupLevel:
          json.containsKey('cleanupLevel') ? json['cleanupLevel'] : 'normal',
      cleanupTypes: json.containsKey('cleanupTypes')
          ? List<String>.from(json['cleanupTypes'])
          : const ['fileSystemCache', 'systemServicesCache', 'tempFiles'],
      memoryUsageThreshold: json.containsKey('memoryUsageThreshold')
          ? json['memoryUsageThreshold']
          : 80,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'autoCleanupEnabled': autoCleanupEnabled,
      'cleanupInterval': cleanupInterval,
      'cleanupLevel': cleanupLevel,
      'cleanupTypes': cleanupTypes,
      'memoryUsageThreshold': memoryUsageThreshold,
    };
  }
}

/// 系统优化器配置类
class SystemOptimizerConfig {
  /// 是否启用系统优化
  final bool enabled;

  /// 是否清理内存
  final bool cleanMemory;

  /// 内存优化级别
  final String memoryOptimizationLevel;

  /// 是否清理文件系统缓存
  final bool cleanFileSystemCache;

  /// 是否清理系统服务缓存
  final bool cleanSystemServicesCache;

  /// 是否清理进程工作集
  final bool cleanProcessWorkingSet;

  /// 是否优化分页文件
  final bool optimizePageFile;

  /// 是否清理临时文件
  final bool cleanTempFiles;

  /// 是否优化启动项
  final bool optimizeStartup;

  /// 是否优化系统服务
  final bool optimizeServices;

  /// 是否清理磁盘空间
  final bool cleanDiskSpace;

  /// 是否清理Windows更新缓存
  final bool cleanWindowsUpdateCache;

  /// 是否清空回收站
  final bool emptyRecycleBin;

  /// 是否清理浏览器缓存
  final bool cleanBrowserCache;

  /// 是否优化网络设置
  final bool optimizeNetwork;

  /// 构造函数
  const SystemOptimizerConfig({
    this.enabled = true,
    this.cleanMemory = true,
    this.memoryOptimizationLevel = 'normal',
    this.cleanFileSystemCache = true,
    this.cleanSystemServicesCache = true,
    this.cleanProcessWorkingSet = false,
    this.optimizePageFile = false,
    this.cleanTempFiles = true,
    this.optimizeStartup = true,
    this.optimizeServices = true,
    this.cleanDiskSpace = true,
    this.cleanWindowsUpdateCache = true,
    this.emptyRecycleBin = true,
    this.cleanBrowserCache = true,
    this.optimizeNetwork = true,
  });

  /// 从JSON创建配置
  factory SystemOptimizerConfig.fromJson(Map<String, dynamic> json) {
    return SystemOptimizerConfig(
      enabled: json.containsKey('enabled') ? json['enabled'] : true,
      cleanMemory: json.containsKey('cleanMemory') ? json['cleanMemory'] : true,
      memoryOptimizationLevel: json.containsKey('memoryOptimizationLevel')
          ? json['memoryOptimizationLevel']
          : 'normal',
      cleanFileSystemCache: json.containsKey('cleanFileSystemCache')
          ? json['cleanFileSystemCache']
          : true,
      cleanSystemServicesCache: json.containsKey('cleanSystemServicesCache')
          ? json['cleanSystemServicesCache']
          : true,
      cleanProcessWorkingSet: json.containsKey('cleanProcessWorkingSet')
          ? json['cleanProcessWorkingSet']
          : false,
      optimizePageFile: json.containsKey('optimizePageFile')
          ? json['optimizePageFile']
          : false,
      cleanTempFiles:
          json.containsKey('cleanTempFiles') ? json['cleanTempFiles'] : true,
      optimizeStartup:
          json.containsKey('optimizeStartup') ? json['optimizeStartup'] : true,
      optimizeServices: json.containsKey('optimizeServices')
          ? json['optimizeServices']
          : true,
      cleanDiskSpace:
          json.containsKey('cleanDiskSpace') ? json['cleanDiskSpace'] : true,
      cleanWindowsUpdateCache: json.containsKey('cleanWindowsUpdateCache')
          ? json['cleanWindowsUpdateCache']
          : true,
      emptyRecycleBin:
          json.containsKey('emptyRecycleBin') ? json['emptyRecycleBin'] : true,
      cleanBrowserCache: json.containsKey('cleanBrowserCache')
          ? json['cleanBrowserCache']
          : true,
      optimizeNetwork:
          json.containsKey('optimizeNetwork') ? json['optimizeNetwork'] : true,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'cleanMemory': cleanMemory,
      'memoryOptimizationLevel': memoryOptimizationLevel,
      'cleanFileSystemCache': cleanFileSystemCache,
      'cleanSystemServicesCache': cleanSystemServicesCache,
      'cleanProcessWorkingSet': cleanProcessWorkingSet,
      'optimizePageFile': optimizePageFile,
      'cleanTempFiles': cleanTempFiles,
      'optimizeStartup': optimizeStartup,
      'optimizeServices': optimizeServices,
      'cleanDiskSpace': cleanDiskSpace,
      'cleanWindowsUpdateCache': cleanWindowsUpdateCache,
      'emptyRecycleBin': emptyRecycleBin,
      'cleanBrowserCache': cleanBrowserCache,
      'optimizeNetwork': optimizeNetwork,
    };
  }
}

/// 代理管理器配置类
class ProxyManagerConfig {
  /// 是否启用代理管理
  final bool enabled;

  /// 是否自动切换代理
  final bool autoSwitchProxy;

  /// 代理配置列表
  final List<ProxyConfig> proxyConfigurations;

  /// 代理切换规则
  final Map<String, String> proxyRules;

  /// 构造函数
  const ProxyManagerConfig({
    this.enabled = false,
    this.autoSwitchProxy = false,
    this.proxyConfigurations = const [],
    this.proxyRules = const {},
  });

  /// 从JSON创建配置
  factory ProxyManagerConfig.fromJson(Map<String, dynamic> json) {
    return ProxyManagerConfig(
      enabled: json.containsKey('enabled') ? json['enabled'] : false,
      autoSwitchProxy:
          json.containsKey('autoSwitchProxy') ? json['autoSwitchProxy'] : false,
      proxyConfigurations: json.containsKey('proxyConfigurations')
          ? List<ProxyConfig>.from(json['proxyConfigurations']
              .map((item) => ProxyConfig.fromJson(item)))
          : const [],
      proxyRules: json.containsKey('proxyRules')
          ? Map<String, String>.from(json['proxyRules'])
          : const {},
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'autoSwitchProxy': autoSwitchProxy,
      'proxyConfigurations':
          proxyConfigurations.map((proxy) => proxy.toJson()).toList(),
      'proxyRules': proxyRules,
    };
  }
}
