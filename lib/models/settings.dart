// 鏂囦欢鍚? settings.dart
// 鐗堟湰: 1.0.9
// 鏇存柊鏃ユ湡: 2025-12-27
// 浣滆€? Sut
// 鎻忚堪: 搴旂敤璁剧疆鐩稿叧鏁版嵁妯″瀷锛屽寘鎷嚜鍔ㄥ惎鍔ㄣ€佸疄鏃剁洃鎺с€侀€氱煡绛夎缃?

/// 瀵艰埅椤规暟鎹ā鍨?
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

  // 浠嶫SON鍒涘缓NavigationItem瀹炰緥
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

  // 杞崲涓篔SON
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

  // 鍒涘缓鍓湰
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
  // 鑷姩鍚姩
  final bool autoStart;
  // 瀹炴椂鐩戞帶
  final bool realTimeMonitoring;
  // 閫氱煡鍚敤鐘舵€?
  final bool notificationsEnabled; // 閫氱煡寮€鍏?
  // 涓婚妯″紡
  final String themeMode; // 鍙€夊€? light, dark, system
  // 璇█璁剧疆
  final String language; // 鍙€夊€? zh, en, etc.
  // 鏃ュ織鍚敤鐘舵€?
  final bool loggingEnabled; // 鏃ュ織璁板綍寮€鍏?
  // 鏃ュ織绾у埆
  final String logLevel; // 鍙€夊€? debug, info, warning, error, critical
  // 鑷姩娓呯悊鍚敤鐘舵€?
  final bool autoCleanupEnabled; // 鑷姩娓呯悊寮€鍏?
  // 鑷姩娓呯悊闂撮殧锛堝ぉ鏁帮級
  final int autoCleanupInterval; // 鑷姩娓呯悊闂撮殧澶╂暟
  // 鎬ц兘鎻愮ず鍚敤鐘舵€?
  final bool performanceTipsEnabled; // 鎬ц兘鎻愮ず寮€鍏?
  // 瀵艰埅椤归厤缃?
  final List<NavigationItem> navigationItems; // 宸︿晶宸ュ叿鑿滃崟閰嶇疆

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

  // 鍒涘缓榛樿瀵艰埅椤?
  static List<NavigationItem> createDefaultNavigationItems() {
    return [
      NavigationItem(
        id: 'dashboard',
        title: '浠〃鐩?,
        icon: 'dashboard',
        route: '/dashboard',
        visible: true,
        order: 0,
        group: 'main',
      ),
      NavigationItem(
        id: 'performance_monitor',
        title: '鎬ц兘鐩戞帶',
        icon: 'monitoring',
        route: '/performance-monitor',
        visible: true,
        order: 1,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'process_manager',
        title: '杩涚▼绠＄悊',
        icon: 'process',
        route: '/process-manager',
        visible: true,
        order: 2,
        group: 'management',
      ),
      NavigationItem(
        id: 'memory_optimizer',
        title: '鍐呭瓨浼樺寲',
        icon: 'memory',
        route: '/memory-optimizer',
        visible: true,
        order: 3,
        group: 'optimization',
      ),
      NavigationItem(
        id: 'disk_management',
        title: '纾佺洏绠＄悊',
        icon: 'disk',
        route: '/disk-management',
        visible: true,
        order: 4,
        group: 'management',
      ),
      NavigationItem(
        id: 'network_monitor',
        title: '缃戠粶鐩戞帶',
        icon: 'network',
        route: '/network-monitor',
        visible: true,
        order: 5,
        group: 'monitoring',
      ),
      NavigationItem(
        id: 'startup_manager',
        title: '鍚姩绠＄悊',
        icon: 'startup',
        route: '/startup-manager',
        visible: true,
        order: 6,
        group: 'management',
      ),
      NavigationItem(
        id: 'system_optimization',
        title: '绯荤粺浼樺寲',
        icon: 'system',
        route: '/system-optimization',
        visible: true,
        order: 7,
        group: 'optimization',
      ),
      NavigationItem(
        id: 'performance_optimizer',
        title: '鎬ц兘浼樺寲',
        icon: 'performance',
        route: '/performance-optimizer',
        visible: true,
        order: 8,
        group: 'optimization',
      ),
      NavigationItem(
        id: 'cleanup_history',
        title: '娓呯悊鍘嗗彶',
        icon: 'history',
        route: '/cleanup-history',
        visible: true,
        order: 9,
        group: 'history',
      ),
      NavigationItem(
        id: 'log_viewer',
        title: '鏃ュ織鏌ョ湅',
        icon: 'log',
        route: '/log-viewer',
        visible: true,
        order: 10,
        group: 'tools',
      ),
      NavigationItem(
        id: 'settings',
        title: '璁剧疆',
        icon: 'settings',
        route: '/settings',
        visible: true,
        order: 11,
        group: 'tools',
      ),
      NavigationItem(
        id: 'about',
        title: '鍏充簬',
        icon: 'about',
        route: '/about',
        visible: false,
        order: 12,
        group: 'tools',
      ),
    ];
  }

  // 鍒涘缓榛樿璁剧疆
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

  // 浠嶫SON鍒涘缓AppSettings瀹炰緥
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final navigationItemsJson = json['navigationItems'] as List<dynamic>? ?? [];
    final navigationItems = navigationItemsJson
        .map((item) => NavigationItem.fromJson(item as Map<String, dynamic>))
        .toList();

    // 濡傛灉瀵艰埅椤逛负绌猴紝浣跨敤榛樿瀵艰埅椤?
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

  // 杞崲涓篔SON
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

  // 鍒涘缓鍓湰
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

