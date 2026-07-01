// lib/models/settings.dart v1.4.2

/// 导航栏数据结构
class NavigationItem {
  final String id;
  final String title;
  final String icon;
  final String route;
  final bool visible;
  final int order;
  final String? group;

  NavigationItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.route,
    required this.visible,
    required this.order,
    this.group,
  });

  factory NavigationItem.fromJson(Map<String, dynamic> json) {
    return NavigationItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      icon: json['icon'] ?? '',
      route: json['route'] ?? '',
      visible: json['visible'] ?? true,
      order: json['order'] ?? 0,
      group: json['group'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'route': route,
      'visible': visible,
      'order': order,
      if (group != null) 'group': group,
    };
  }

  NavigationItem copyWith({
    String? id,
    String? title,
    String? icon,
    String? route,
    bool? visible,
    int? order,
    String? group,
  }) {
    return NavigationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      route: route ?? this.route,
      visible: visible ?? this.visible,
      order: order ?? this.order,
      group: group ?? this.group,
    );
  }
}

class AppSettings {
  // 外观设置
  final String themeMode;
  final String language;

  // 行为设置
  final bool autoStart;
  final bool realtimeMonitoring;
  final bool showPerformanceTips;
  final bool autoCleanupEnabled;
  final int autoCleanupInterval;

  // 性能设置
  final int monitoringFrequency;
  final bool enableAutoOptimization;
  final int autoOptimizationThreshold;

  // 通知设置
  final bool enableNotifications;
  final bool enableSound;
  final bool showToast;
  final bool enableEmailAlerts;

  // 日志设置
  final bool enableLogging;
  final String logLevel;
  final int maxLogSize;
  final bool enableLogRotation;
  final int logRetentionDays;

  // 高级设置
  final bool enableDeveloperMode;
  final bool enableTelemetry;
  final bool enableBetaFeatures;
  final bool useHardwareAcceleration;

  // 导航配置
  final List<NavigationItem> navigationItems;

  AppSettings({
    required this.themeMode,
    required this.language,
    required this.autoStart,
    required this.realtimeMonitoring,
    required this.showPerformanceTips,
    required this.autoCleanupEnabled,
    required this.autoCleanupInterval,
    required this.monitoringFrequency,
    required this.enableAutoOptimization,
    required this.autoOptimizationThreshold,
    required this.enableNotifications,
    required this.enableSound,
    required this.showToast,
    required this.enableEmailAlerts,
    required this.enableLogging,
    required this.logLevel,
    required this.maxLogSize,
    required this.enableLogRotation,
    required this.logRetentionDays,
    required this.enableDeveloperMode,
    required this.enableTelemetry,
    required this.enableBetaFeatures,
    required this.useHardwareAcceleration,
    required this.navigationItems,
  });

  static List<NavigationItem> createDefaultNavigationItems() {
    return [
      NavigationItem(
        id: 'dashboard',
        title: '仪表盘',
        icon: 'dashboard',
        route: '/dashboard',
        visible: true,
        order: 0,
        group: 'main',
      ),
      NavigationItem(
        id: 'performance_monitor',
        title: '性能监控',
        icon: 'monitoring',
        route: '/performance-monitor',
        visible: true,
        order: 1,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'process_manager',
        title: '进程管理',
        icon: 'process',
        route: '/process-manager',
        visible: true,
        order: 2,
        group: 'management',
      ),
      NavigationItem(
        id: 'memory_optimizer',
        title: '内存优化',
        icon: 'memory',
        route: '/memory-optimizer',
        visible: true,
        order: 3,
        group: 'optimization',
      ),
      NavigationItem(
        id: 'disk_management',
        title: '磁盘管理',
        icon: 'disk',
        route: '/disk-management',
        visible: true,
        order: 4,
        group: 'management',
      ),
      NavigationItem(
        id: 'network_monitor',
        title: '网络监控',
        icon: 'network',
        route: '/network-monitor',
        visible: true,
        order: 5,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'startup_manager',
        title: '启动管理',
        icon: 'startup',
        route: '/startup-manager',
        visible: true,
        order: 6,
        group: 'management',
      ),
      NavigationItem(
        id: 'system_optimization',
        title: '系统优化',
        icon: 'system',
        route: '/system-optimization',
        visible: true,
        order: 7,
        group: 'optimization',
      ),
      NavigationItem(
        id: 'performance_optimizer',
        title: '性能优化',
        icon: 'performance',
        route: '/performance-optimizer',
        visible: true,
        order: 8,
        group: 'optimization',
      ),
      NavigationItem(
        id: 'cleanup_history',
        title: '清理历史',
        icon: 'history',
        route: '/cleanup-history',
        visible: true,
        order: 9,
        group: 'history',
      ),
      NavigationItem(
        id: 'c_drive_cleaner',
        title: 'C盘清理',
        icon: 'cleaner',
        route: '/c-drive-cleaner',
        visible: true,
        order: 10,
        group: 'tools',
      ),
      NavigationItem(
        id: 'log_viewer',
        title: '日志查看',
        icon: 'log',
        route: '/log-viewer',
        visible: true,
        order: 11,
        group: 'tools',
      ),
      NavigationItem(
        id: 'settings',
        title: '设置',
        icon: 'settings',
        route: '/settings',
        visible: true,
        order: 12,
        group: 'tools',
      ),
      NavigationItem(
        id: 'about',
        title: '关于',
        icon: 'about',
        route: '/about',
        visible: false,
        order: 13,
        group: 'tools',
      ),
    ];
  }

  static List<NavigationItem> defaultNavigationItems() {
    return createDefaultNavigationItems();
  }

  factory AppSettings.defaultSettings() {
    return AppSettings(
      themeMode: 'system',
      language: 'zh',
      autoStart: false,
      realtimeMonitoring: true,
      showPerformanceTips: true,
      autoCleanupEnabled: false,
      autoCleanupInterval: 30,
      monitoringFrequency: 1000,
      enableAutoOptimization: false,
      autoOptimizationThreshold: 80,
      enableNotifications: true,
      enableSound: true,
      showToast: true,
      enableEmailAlerts: false,
      enableLogging: true,
      logLevel: 'info',
      maxLogSize: 10,
      enableLogRotation: true,
      logRetentionDays: 7,
      enableDeveloperMode: false,
      enableTelemetry: true,
      enableBetaFeatures: false,
      useHardwareAcceleration: true,
      navigationItems: createDefaultNavigationItems(),
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final navigationItemsJson = json['navigationItems'] as List<dynamic>? ?? [];
    final navigationItems = navigationItemsJson
        .map((item) => NavigationItem.fromJson(item as Map<String, dynamic>))
        .toList();

    final finalNavigationItems = navigationItems.isEmpty
        ? createDefaultNavigationItems()
        : navigationItems;

    return AppSettings(
      themeMode: json['themeMode'] ?? 'system',
      language: json['language'] ?? 'zh',
      autoStart: json['autoStart'] ?? false,
      realtimeMonitoring: json['realtimeMonitoring'] ?? true,
      showPerformanceTips: json['showPerformanceTips'] ?? true,
      autoCleanupEnabled: json['autoCleanupEnabled'] ?? false,
      autoCleanupInterval: json['autoCleanupInterval'] ?? 30,
      monitoringFrequency: json['monitoringFrequency'] ?? 1000,
      enableAutoOptimization: json['enableAutoOptimization'] ?? false,
      autoOptimizationThreshold: json['autoOptimizationThreshold'] ?? 80,
      enableNotifications: json['enableNotifications'] ?? true,
      enableSound: json['enableSound'] ?? true,
      showToast: json['showToast'] ?? true,
      enableEmailAlerts: json['enableEmailAlerts'] ?? false,
      enableLogging: json['enableLogging'] ?? true,
      logLevel: json['logLevel'] ?? 'info',
      maxLogSize: json['maxLogSize'] ?? 10,
      enableLogRotation: json['enableLogRotation'] ?? true,
      logRetentionDays: json['logRetentionDays'] ?? 7,
      enableDeveloperMode: json['enableDeveloperMode'] ?? false,
      enableTelemetry: json['enableTelemetry'] ?? true,
      enableBetaFeatures: json['enableBetaFeatures'] ?? false,
      useHardwareAcceleration: json['useHardwareAcceleration'] ?? true,
      navigationItems: finalNavigationItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode,
      'language': language,
      'autoStart': autoStart,
      'realtimeMonitoring': realtimeMonitoring,
      'showPerformanceTips': showPerformanceTips,
      'autoCleanupEnabled': autoCleanupEnabled,
      'autoCleanupInterval': autoCleanupInterval,
      'monitoringFrequency': monitoringFrequency,
      'enableAutoOptimization': enableAutoOptimization,
      'autoOptimizationThreshold': autoOptimizationThreshold,
      'enableNotifications': enableNotifications,
      'enableSound': enableSound,
      'showToast': showToast,
      'enableEmailAlerts': enableEmailAlerts,
      'enableLogging': enableLogging,
      'logLevel': logLevel,
      'maxLogSize': maxLogSize,
      'enableLogRotation': enableLogRotation,
      'logRetentionDays': logRetentionDays,
      'enableDeveloperMode': enableDeveloperMode,
      'enableTelemetry': enableTelemetry,
      'enableBetaFeatures': enableBetaFeatures,
      'useHardwareAcceleration': useHardwareAcceleration,
      'navigationItems': navigationItems.map((item) => item.toJson()).toList(),
    };
  }

  AppSettings copyWith({
    String? themeMode,
    String? language,
    bool? autoStart,
    bool? realtimeMonitoring,
    bool? showPerformanceTips,
    bool? autoCleanupEnabled,
    int? autoCleanupInterval,
    int? monitoringFrequency,
    bool? enableAutoOptimization,
    int? autoOptimizationThreshold,
    bool? enableNotifications,
    bool? enableSound,
    bool? showToast,
    bool? enableEmailAlerts,
    bool? enableLogging,
    String? logLevel,
    int? maxLogSize,
    bool? enableLogRotation,
    int? logRetentionDays,
    bool? enableDeveloperMode,
    bool? enableTelemetry,
    bool? enableBetaFeatures,
    bool? useHardwareAcceleration,
    List<NavigationItem>? navigationItems,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      autoStart: autoStart ?? this.autoStart,
      realtimeMonitoring: realtimeMonitoring ?? this.realtimeMonitoring,
      showPerformanceTips: showPerformanceTips ?? this.showPerformanceTips,
      autoCleanupEnabled: autoCleanupEnabled ?? this.autoCleanupEnabled,
      autoCleanupInterval: autoCleanupInterval ?? this.autoCleanupInterval,
      monitoringFrequency: monitoringFrequency ?? this.monitoringFrequency,
      enableAutoOptimization: enableAutoOptimization ?? this.enableAutoOptimization,
      autoOptimizationThreshold: autoOptimizationThreshold ?? this.autoOptimizationThreshold,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      enableSound: enableSound ?? this.enableSound,
      showToast: showToast ?? this.showToast,
      enableEmailAlerts: enableEmailAlerts ?? this.enableEmailAlerts,
      enableLogging: enableLogging ?? this.enableLogging,
      logLevel: logLevel ?? this.logLevel,
      maxLogSize: maxLogSize ?? this.maxLogSize,
      enableLogRotation: enableLogRotation ?? this.enableLogRotation,
      logRetentionDays: logRetentionDays ?? this.logRetentionDays,
      enableDeveloperMode: enableDeveloperMode ?? this.enableDeveloperMode,
      enableTelemetry: enableTelemetry ?? this.enableTelemetry,
      enableBetaFeatures: enableBetaFeatures ?? this.enableBetaFeatures,
      useHardwareAcceleration: useHardwareAcceleration ?? this.useHardwareAcceleration,
      navigationItems: navigationItems ?? this.navigationItems,
    );
  }
}
