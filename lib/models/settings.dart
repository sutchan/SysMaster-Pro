// 文件名称: settings.dart
// 版本: 1.1.0
// 更新日期: 2026-01-10 12:00
// 作者: Sut
// 描述: 应用设置相关数据类型，包含自动启动、实时监控、通知等配置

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

  // 从JSON创建NavigationItem实例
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

  // 转换为JSON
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

  // 创建副本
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
  // 自动启动
  final bool autoStart;
  // 实时监控
  final bool realTimeMonitoring;
  // 通知启用状态
  final bool notificationsEnabled; // 通知开启
  // 主题模式
  final String themeMode; // 可选项: light, dark, system
  // 语言设置
  final String language; // 可选项: zh, en, etc.
  // 日志启用状态
  final bool loggingEnabled; // 日志记录开启
  // 日志级别
  final String logLevel; // 可选项: debug, info, warning, error, critical
  // 自动清理启用状态
  final bool autoCleanupEnabled; // 自动清理开启
  // 自动清理间隔（天数）
  final int autoCleanupInterval; // 自动清理间隔天数
  // 性能提示启用状态
  final bool performanceTipsEnabled; // 性能提示开启
  // 导航栏配置
  final List<NavigationItem> navigationItems; // 左侧工具菜单配置

  AppSettings({
    required this.autoStart,
    required this.realTimeMonitoring,
    required this.notificationsEnabled,
    required this.themeMode,
    required this.language,
    required this.loggingEnabled,
    required this.logLevel,
    required this.autoCleanupEnabled,
    required this.autoCleanupInterval,
    required this.performanceTipsEnabled,
    required this.navigationItems,
  });

  // 创建默认导航项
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
        id: 'log_viewer',
        title: '日志查看',
        icon: 'log',
        route: '/log-viewer',
        visible: true,
        order: 10,
        group: 'tools',
      ),
      NavigationItem(
        id: 'settings',
        title: '设置',
        icon: 'settings',
        route: '/settings',
        visible: true,
        order: 11,
        group: 'tools',
      ),
      NavigationItem(
        id: 'about',
        title: '关于',
        icon: 'about',
        route: '/about',
        visible: false,
        order: 12,
        group: 'tools',
      ),
    ];
  }

  // 创建默认设置
  factory AppSettings.defaultSettings() {
    return AppSettings(
      autoStart: false,
      realTimeMonitoring: true,
      notificationsEnabled: true,
      themeMode: 'system',
      language: 'zh',
      loggingEnabled: true,
      logLevel: 'info',
      autoCleanupEnabled: true,
      autoCleanupInterval: 7,
      performanceTipsEnabled: true,
      navigationItems: createDefaultNavigationItems(),
    );
  }

  // 从JSON创建AppSettings实例
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final navigationItemsJson = json['navigationItems'] as List<dynamic>? ?? [];
    final navigationItems = navigationItemsJson
        .map((item) => NavigationItem.fromJson(item as Map<String, dynamic>))
        .toList();

    // 如果导航项为空，使用默认导航项
    final finalNavigationItems = navigationItems.isEmpty
        ? createDefaultNavigationItems()
        : navigationItems;

    return AppSettings(
      autoStart: json['autoStart'] ?? false,
      realTimeMonitoring: json['realTimeMonitoring'] ?? true,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      themeMode: json['themeMode'] ?? 'system',
      language: json['language'] ?? 'zh',
      loggingEnabled: json['loggingEnabled'] ?? true,
      logLevel: json['logLevel'] ?? 'info',
      autoCleanupEnabled: json['autoCleanupEnabled'] ?? true,
      autoCleanupInterval: json['autoCleanupInterval'] ?? 7,
      performanceTipsEnabled: json['performanceTipsEnabled'] ?? true,
      navigationItems: finalNavigationItems,
    );
  }

  // 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'autoStart': autoStart,
      'realTimeMonitoring': realTimeMonitoring,
      'notificationsEnabled': notificationsEnabled,
      'themeMode': themeMode,
      'language': language,
      'loggingEnabled': loggingEnabled,
      'logLevel': logLevel,
      'autoCleanupEnabled': autoCleanupEnabled,
      'autoCleanupInterval': autoCleanupInterval,
      'performanceTipsEnabled': performanceTipsEnabled,
      'navigationItems': navigationItems.map((item) => item.toJson()).toList(),
    };
  }

  // 创建副本
  AppSettings copyWith({
    bool? autoStart,
    bool? realTimeMonitoring,
    bool? notificationsEnabled,
    String? themeMode,
    String? language,
    bool? loggingEnabled,
    String? logLevel,
    bool? autoCleanupEnabled,
    int? autoCleanupInterval,
    bool? performanceTipsEnabled,
    List<NavigationItem>? navigationItems,
  }) {
    return AppSettings(
      autoStart: autoStart ?? this.autoStart,
      realTimeMonitoring: realTimeMonitoring ?? this.realTimeMonitoring,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      loggingEnabled: loggingEnabled ?? this.loggingEnabled,
      logLevel: logLevel ?? this.logLevel,
      autoCleanupEnabled: autoCleanupEnabled ?? this.autoCleanupEnabled,
      autoCleanupInterval: autoCleanupInterval ?? this.autoCleanupInterval,
      performanceTipsEnabled:
          performanceTipsEnabled ?? this.performanceTipsEnabled,
      navigationItems: navigationItems ?? this.navigationItems,
    );
  }
}
