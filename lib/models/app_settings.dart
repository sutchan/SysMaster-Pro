// 应用设置模型（从 settings.dart 抽离）。默认导航项/分组配置在 navigation_defaults.dart。
import 'package:sysmaster_pro/models/navigation_item.dart';
import 'package:sysmaster_pro/models/navigation_defaults.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

export 'package:sysmaster_pro/models/navigation_defaults.dart'

    show kCoreRoutesInSimpleMode;

part 'app_settings_navigation.dart';
part 'app_settings_serialization.dart';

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

  factory AppSettings.defaultSettings() => defaultAppSettings();

  factory AppSettings.fromJson(Map<String, dynamic> json) => appSettingsFromJson(json);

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
}
