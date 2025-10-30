/// 应用程序配置类
class AppConfig {
  /// 通用配置
  GeneralConfig general;
  
  /// 窗口配置
  WindowConfig window;
  
  /// 性能监控配置
  PerformanceConfig performance;
  
  /// 代理配置
  ProxyConfig proxy;
  
  /// 内存优化配置
  MemoryConfig memory;
  
  /// 系统优化器配置
  SystemOptimizerConfig systemOptimizer;
  
  /// 代理管理器配置
  ProxyManagerConfig proxyManager;
  
  /// 构造函数
  AppConfig({
    this.general = const GeneralConfig(),
    this.window = const WindowConfig(),
    this.performance = const PerformanceConfig(),
    this.proxy = const ProxyConfig(),
    this.memory = const MemoryConfig(),
    this.systemOptimizer = const SystemOptimizerConfig(),
    this.proxyManager = const ProxyManagerConfig(),
  });
  
  /// 从JSON创建配置
  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      general: json.containsKey('general') 
          ? GeneralConfig.fromJson(json['general'])
          : const GeneralConfig(),
      window: json.containsKey('window')
          ? WindowConfig.fromJson(json['window'])
          : const WindowConfig(),
      performance: json.containsKey('performance')
          ? PerformanceConfig.fromJson(json['performance'])
          : const PerformanceConfig(),
      proxy: json.containsKey('proxy')
          ? ProxyConfig.fromJson(json['proxy'])
          : const ProxyConfig(),
      memory: json.containsKey('memory')
          ? MemoryConfig.fromJson(json['memory'])
          : const MemoryConfig(),
      systemOptimizer: json.containsKey('systemOptimizer')
          ? SystemOptimizerConfig.fromJson(json['systemOptimizer'])
          : const SystemOptimizerConfig(),
      proxyManager: json.containsKey('proxyManager')
          ? ProxyManagerConfig.fromJson(json['proxyManager'])
          : const ProxyManagerConfig(),
    );
  }
  
  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'general': general.toJson(),
      'window': window.toJson(),
      'performance': performance.toJson(),
      'proxy': proxy.toJson(),
      'memory': memory.toJson(),
      'systemOptimizer': systemOptimizer.toJson(),
      'proxyManager': proxyManager.toJson(),
    };
  }
  
  /// 创建默认配置
  factory AppConfig.defaultConfig() {
    return AppConfig();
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
      minimizeToTray: json.containsKey('minimizeToTray') ? json['minimizeToTray'] : true,
      startWithWindows: json.containsKey('startWithWindows') ? json['startWithWindows'] : false,
      checkUpdatesAutomatically: json.containsKey('checkUpdatesAutomatically') ? json['checkUpdatesAutomatically'] : true,
      theme: json.containsKey('theme') ? json['theme'] : 'Light',
      colorScheme: json.containsKey('colorScheme') ? json['colorScheme'] : 'Default',
      fontSize: json.containsKey('fontSize') ? json['fontSize'] : 9.75,
      advancedMode: json.containsKey('advancedMode') ? json['advancedMode'] : false,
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
      checkUpdatesAutomatically: checkUpdatesAutomatically ?? this.checkUpdatesAutomatically,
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
  });
  
  /// 从JSON创建配置
  factory PerformanceConfig.fromJson(Map<String, dynamic> json) {
    return PerformanceConfig(
      enabled: json.containsKey('enabled') ? json['enabled'] : true,
      samplingInterval: json.containsKey('samplingInterval') ? json['samplingInterval'] : 1,
      monitorCpu: json.containsKey('monitorCpu') ? json['monitorCpu'] : true,
      monitorMemory: json.containsKey('monitorMemory') ? json['monitorMemory'] : true,
      monitorDisk: json.containsKey('monitorDisk') ? json['monitorDisk'] : true,
      monitorNetwork: json.containsKey('monitorNetwork') ? json['monitorNetwork'] : true,
      cpuWarningThreshold: json.containsKey('cpuWarningThreshold') ? json['cpuWarningThreshold'] : 80,
      memoryWarningThreshold: json.containsKey('memoryWarningThreshold') ? json['memoryWarningThreshold'] : 75,
      diskWarningThreshold: json.containsKey('diskWarningThreshold') ? json['diskWarningThreshold'] : 85,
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
  }) {
    return PerformanceConfig(
      enabled: enabled ?? this.enabled,
      samplingInterval: samplingInterval ?? this.samplingInterval,
      monitorCpu: monitorCpu ?? this.monitorCpu,
      monitorMemory: monitorMemory ?? this.monitorMemory,
      monitorDisk: monitorDisk ?? this.monitorDisk,
      monitorNetwork: monitorNetwork ?? this.monitorNetwork,
      cpuWarningThreshold: cpuWarningThreshold ?? this.cpuWarningThreshold,
      memoryWarningThreshold: memoryWarningThreshold ?? this.memoryWarningThreshold,
      diskWarningThreshold: diskWarningThreshold ?? this.diskWarningThreshold,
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
      requiresAuth: json.containsKey('requiresAuth') ? json['requiresAuth'] : false,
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
    this.cleanupTypes = const ['fileSystemCache', 'systemServicesCache', 'tempFiles'],
    this.memoryUsageThreshold = 80,
  });
  
  /// 从JSON创建配置
  factory MemoryConfig.fromJson(Map<String, dynamic> json) {
    return MemoryConfig(
      autoCleanupEnabled: json.containsKey('autoCleanupEnabled') ? json['autoCleanupEnabled'] : true,
      cleanupInterval: json.containsKey('cleanupInterval') ? json['cleanupInterval'] : 30,
      cleanupLevel: json.containsKey('cleanupLevel') ? json['cleanupLevel'] : 'normal',
      cleanupTypes: json.containsKey('cleanupTypes')
          ? List<String>.from(json['cleanupTypes'])
          : const ['fileSystemCache', 'systemServicesCache', 'tempFiles'],
      memoryUsageThreshold: json.containsKey('memoryUsageThreshold') ? json['memoryUsageThreshold'] : 80,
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
      memoryOptimizationLevel: json.containsKey('memoryOptimizationLevel') ? json['memoryOptimizationLevel'] : 'normal',
      cleanFileSystemCache: json.containsKey('cleanFileSystemCache') ? json['cleanFileSystemCache'] : true,
      cleanSystemServicesCache: json.containsKey('cleanSystemServicesCache') ? json['cleanSystemServicesCache'] : true,
      cleanProcessWorkingSet: json.containsKey('cleanProcessWorkingSet') ? json['cleanProcessWorkingSet'] : false,
      optimizePageFile: json.containsKey('optimizePageFile') ? json['optimizePageFile'] : false,
      cleanTempFiles: json.containsKey('cleanTempFiles') ? json['cleanTempFiles'] : true,
      optimizeStartup: json.containsKey('optimizeStartup') ? json['optimizeStartup'] : true,
      optimizeServices: json.containsKey('optimizeServices') ? json['optimizeServices'] : true,
      cleanDiskSpace: json.containsKey('cleanDiskSpace') ? json['cleanDiskSpace'] : true,
      cleanWindowsUpdateCache: json.containsKey('cleanWindowsUpdateCache') ? json['cleanWindowsUpdateCache'] : true,
      emptyRecycleBin: json.containsKey('emptyRecycleBin') ? json['emptyRecycleBin'] : true,
      cleanBrowserCache: json.containsKey('cleanBrowserCache') ? json['cleanBrowserCache'] : true,
      optimizeNetwork: json.containsKey('optimizeNetwork') ? json['optimizeNetwork'] : true,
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
      autoSwitchProxy: json.containsKey('autoSwitchProxy') ? json['autoSwitchProxy'] : false,
      proxyConfigurations: json.containsKey('proxyConfigurations')
          ? List<ProxyConfig>.from(
              json['proxyConfigurations'].map((item) => ProxyConfig.fromJson(item))
            )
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
      'proxyConfigurations': proxyConfigurations.map((proxy) => proxy.toJson()).toList(),
      'proxyRules': proxyRules,
    };
  }
}