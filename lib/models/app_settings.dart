// 应用设置模型（从 settings.dart 抽离）。
import 'package:sysmaster_pro/models/navigation_item.dart';

/// 简单版界面模式下仅展示的核心导航路由（专家版显示全部）。
const Set<String> kCoreRoutesInSimpleMode = {
  '/dashboard',
  '/memory-optimizer',
  '/disk-management',
  '/system-optimization',
  '/performance-optimizer',
  '/process-manager',
  '/startup-manager',
  '/settings',
};

class AppSettings {
  // 界面模式: 'simple' 简单版 / 'expert' 专家版
  final String uiMode;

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
    this.uiMode = 'simple',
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
    // 分组与原型 prototype.html 侧栏一致：监控中心 / 系统工具 / 日志与设置。
    // 标题命名同步原型中文文案（磁盘分析、内存清理、系统清理、启动项、日志管理、应用设置）。
    return [
      // —— 监控中心 ——
      NavigationItem(
        id: 'dashboard',
        title: '仪表盘',
        icon: 'dashboard',
        route: '/dashboard',
        visible: true,
        order: 0,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'system_info',
        title: '系统信息',
        icon: 'info',
        route: '/system-info',
        visible: true,
        order: 1,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'performance_monitor',
        title: '性能监控',
        icon: 'monitoring',
        route: '/performance-monitor',
        visible: true,
        order: 2,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'memory_optimizer',
        title: '内存清理',
        icon: 'memory',
        route: '/memory-optimizer',
        visible: true,
        order: 3,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'disk_management',
        title: '磁盘分析',
        icon: 'disk',
        route: '/disk-management',
        visible: true,
        order: 4,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'c_drive_cleaner',
        title: '系统清理',
        icon: 'cleaning_services',
        route: '/c-drive-cleaner',
        visible: true,
        order: 5,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'system_optimization',
        title: '系统优化',
        icon: 'system',
        route: '/system-optimization',
        visible: true,
        order: 6,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'performance_optimizer',
        title: '性能优化',
        icon: 'performance',
        route: '/performance-optimizer',
        visible: true,
        order: 7,
        group: 'monitoring',
      ),
      // —— 系统工具 ——
      NavigationItem(
        id: 'process_manager',
        title: '进程管理',
        icon: 'process',
        route: '/process-manager',
        visible: true,
        order: 0,
        group: 'tools',
      ),
      NavigationItem(
        id: 'startup_manager',
        title: '启动项',
        icon: 'startup',
        route: '/startup-manager',
        visible: true,
        order: 1,
        group: 'tools',
      ),
      NavigationItem(
        id: 'network_monitor',
        title: '网络监控',
        icon: 'network',
        route: '/network-monitor',
        visible: true,
        order: 2,
        group: 'tools',
      ),
      NavigationItem(
        id: 'cleanup_history',
        title: '清理历史',
        icon: 'history',
        route: '/cleanup-history',
        visible: true,
        order: 3,
        group: 'tools',
      ),
      NavigationItem(
        id: 'scheduled_task',
        title: '计划任务',
        icon: 'calendar',
        route: '/scheduled-task',
        visible: true,
        order: 4,
        group: 'tools',
      ),
      NavigationItem(
        id: 'maintenance_task',
        title: '维护任务',
        icon: 'wrench',
        route: '/maintenance-task',
        visible: true,
        order: 5,
        group: 'tools',
      ),
      // —— 日志与设置 ——
      NavigationItem(
        id: 'log_viewer',
        title: '日志管理',
        icon: 'log',
        route: '/log-viewer',
        visible: true,
        order: 0,
        group: 'settings',
      ),
      NavigationItem(
        id: 'settings',
        title: '应用设置',
        icon: 'settings',
        route: '/settings',
        visible: true,
        order: 1,
        group: 'settings',
      ),
      NavigationItem(
        id: 'about',
        title: '关于',
        icon: 'about',
        route: '/about',
        visible: false,
        order: 2,
        group: 'settings',
      ),
      // —— 其他 ——
      NavigationItem(
        id: 'component_showcase',
        title: '组件库',
        icon: 'widgets',
        route: '/component-showcase',
        visible: true,
        order: 0,
        group: 'other',
      ),
    ];
  }

  /// 分组展示名（与原型侧栏分组文案一致），用于侧栏分组标题。
  static const Map<String, String> navigationGroupLabels = {
    'monitoring': '监控中心',
    'tools': '系统工具',
    'settings': '日志与设置',
    'other': '其他',
  };

  static List<NavigationItem> defaultNavigationItems() {
    return createDefaultNavigationItems();
  }

  /// 按界面模式过滤导航项：简单版仅保留 [kCoreRoutesInSimpleMode] 中的核心路由，
  /// 专家版返回全部可见项。
  List<NavigationItem> filteredNavigationItems() {
    final visibleItems = navigationItems.where((item) => item.visible).toList();
    if (uiMode == 'expert') {
      return visibleItems..sort((a, b) => a.order.compareTo(b.order));
    }
    return visibleItems
        .where((item) => kCoreRoutesInSimpleMode.contains(item.route))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  factory AppSettings.defaultSettings() {
    return AppSettings(
      uiMode: 'simple',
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
    final defaults = createDefaultNavigationItems();
    final defaultGroupByRoute = <String, String?>{};
    for (final item in defaults) {
      defaultGroupByRoute[item.route] = item.group;
    }

    final navigationItemsJson = json['navigationItems'] as List<dynamic>? ?? [];
    final navigationItems = navigationItemsJson
        .map((item) => NavigationItem.fromJson(item as Map<String, dynamic>))
        .where((item) => item.route.isNotEmpty)
        .map((item) {
          // 归一化分组：持久化数据中的旧/异常分组统一回当前默认分组，
          // 解决旧版本写入的英文分组在侧边栏显示为中英文混杂的问题。
          final canonicalGroup = defaultGroupByRoute[item.route];
          if (canonicalGroup != null && canonicalGroup != item.group) {
            return NavigationItem(
              id: item.id,
              title: item.title,
              icon: item.icon,
              route: item.route,
              visible: item.visible,
              order: item.order,
              group: canonicalGroup,
            );
          }
          return item;
        })
        .toList();

    // 用默认条目补齐新增路由，并移除已失效的路由。
    final persistedRoutes = navigationItems.map((item) => item.route).toSet();
    for (final defaultItem in defaults) {
      if (!persistedRoutes.contains(defaultItem.route)) {
        navigationItems.add(defaultItem);
      }
    }
    navigationItems.removeWhere(
      (item) => !defaultGroupByRoute.containsKey(item.route),
    );

    final finalNavigationItems = navigationItems.isEmpty
        ? createDefaultNavigationItems()
        : navigationItems;

    return AppSettings(
      uiMode: json['uiMode'] as String? ?? 'simple',
      themeMode: json['themeMode'] as String? ?? 'system',
      language: json['language'] as String? ?? 'zh',
      autoStart: json['autoStart'] as bool? ?? false,
      realtimeMonitoring: json['realtimeMonitoring'] as bool? ?? true,
      showPerformanceTips: json['showPerformanceTips'] as bool? ?? true,
      autoCleanupEnabled: json['autoCleanupEnabled'] as bool? ?? false,
      autoCleanupInterval: json['autoCleanupInterval'] as int? ?? 30,
      monitoringFrequency: json['monitoringFrequency'] as int? ?? 1000,
      enableAutoOptimization: json['enableAutoOptimization'] as bool? ?? false,
      autoOptimizationThreshold:
          json['autoOptimizationThreshold'] as int? ?? 80,
      enableNotifications: json['enableNotifications'] as bool? ?? true,
      enableSound: json['enableSound'] as bool? ?? true,
      showToast: json['showToast'] as bool? ?? true,
      enableEmailAlerts: json['enableEmailAlerts'] as bool? ?? false,
      enableLogging: json['enableLogging'] as bool? ?? true,
      logLevel: json['logLevel'] as String? ?? 'info',
      maxLogSize: json['maxLogSize'] as int? ?? 10,
      enableLogRotation: json['enableLogRotation'] as bool? ?? true,
      logRetentionDays: json['logRetentionDays'] as int? ?? 7,
      enableDeveloperMode: json['enableDeveloperMode'] as bool? ?? false,
      enableTelemetry: json['enableTelemetry'] as bool? ?? true,
      enableBetaFeatures: json['enableBetaFeatures'] as bool? ?? false,
      useHardwareAcceleration: json['useHardwareAcceleration'] as bool? ?? true,
      navigationItems: finalNavigationItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uiMode': uiMode,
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
    String? uiMode,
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
      uiMode: uiMode ?? this.uiMode,
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      autoStart: autoStart ?? this.autoStart,
      realtimeMonitoring: realtimeMonitoring ?? this.realtimeMonitoring,
      showPerformanceTips: showPerformanceTips ?? this.showPerformanceTips,
      autoCleanupEnabled: autoCleanupEnabled ?? this.autoCleanupEnabled,
      autoCleanupInterval: autoCleanupInterval ?? this.autoCleanupInterval,
      monitoringFrequency: monitoringFrequency ?? this.monitoringFrequency,
      enableAutoOptimization:
          enableAutoOptimization ?? this.enableAutoOptimization,
      autoOptimizationThreshold:
          autoOptimizationThreshold ?? this.autoOptimizationThreshold,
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
      useHardwareAcceleration:
          useHardwareAcceleration ?? this.useHardwareAcceleration,
      navigationItems: navigationItems ?? this.navigationItems,
    );
  }
}
