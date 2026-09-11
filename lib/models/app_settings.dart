// 应用设置模型（从 settings.dart 抽离）。默认导航项/分组配置在 navigation_defaults.dart。
import 'package:sysmaster_pro/models/navigation_item.dart';
import 'package:sysmaster_pro/models/navigation_defaults.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

export 'package:sysmaster_pro/models/navigation_defaults.dart'
    show kCoreRoutesInSimpleMode;

class AppSettings with ValueEquality {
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

  @override
  List<Object?> get props => [
    uiMode,
    themeMode,
    language,
    autoStart,
    realtimeMonitoring,
    showPerformanceTips,
    autoCleanupEnabled,
    autoCleanupInterval,
    monitoringFrequency,
    enableAutoOptimization,
    autoOptimizationThreshold,
    enableNotifications,
    enableSound,
    showToast,
    enableEmailAlerts,
    enableLogging,
    logLevel,
    maxLogSize,
    enableLogRotation,
    logRetentionDays,
    enableDeveloperMode,
    enableTelemetry,
    enableBetaFeatures,
    useHardwareAcceleration,
    navigationItems,
  ];

  /// 构建默认导航项列表（实现位于 navigation_defaults.dart）。
  static List<NavigationItem> createDefaultNavigationItems() {
    return buildDefaultNavigationItems();
  }

  /// 分组展示名（与原型侧栏分组文案一致），用于侧栏分组标题。
  static const Map<String, String> navigationGroupLabels = kNavigationGroupLabels;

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
