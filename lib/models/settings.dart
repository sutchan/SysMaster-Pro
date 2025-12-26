// 文件名: settings.dart
// 版本: 1.0.8
// 更新日期: 2025-12-14
// 作者: Sut
// 描述: 应用设置相关数据模型，包括自动启动、实时监控、通知等设置

class AppSettings {
  // 自动启动
  final bool autoStart;
  // 实时监控
  final bool realTimeMonitoring;
  // 通知启用状态
  final bool notificationsEnabled; // 通知开关
  // 主题模式
  final String themeMode; // 可选值: light, dark, system
  // 语言设置
  final String language; // 可选值: zh, en, etc.
  // 日志启用状态
  final bool loggingEnabled; // 日志记录开关
  // 日志级别
  final String logLevel; // 可选值: debug, info, warning, error, critical
  // 自动清理启用状态
  final bool autoCleanupEnabled; // 自动清理开关
  // 自动清理间隔（天数）
  final int autoCleanupInterval; // 自动清理间隔天数
  // 性能提示启用状态
  final bool performanceTipsEnabled; // 性能提示开关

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
  });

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
    );
  }

  // 从JSON创建AppSettings实例
  factory AppSettings.fromJson(Map<String, dynamic> json) {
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
    );
  }
}
