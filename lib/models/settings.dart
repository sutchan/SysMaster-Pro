// 文件�?settings.dart
// 版本: 1.0.8
// 更新日期: 2025-12-14
// 作�? Sut
// 描述: 应用设置相关数据模型，包括自动启动、实时监控、通知等设�?

class AppSettings {
  // 自动启动
  bool autoStart;
  // 实时监控
  bool realTimeMonitoring;
  // 通知启用状�?
  bool notificationsEnabled; // 通知开�?
  // 主题模式
  String themeMode; // 可选�? light, dark, system
  // 语言设置
  String language; // 可选�? zh, en, etc.
  // 日志启用状�?
  bool loggingEnabled; // 日志记录开�?
  // 日志级别
  String logLevel; // 可选�? debug, info, warning, error, critical
  // 自动清理启用状�?
  bool autoCleanupEnabled; // 自动清理开�?
  // 自动清理间隔（天�?
  int autoCleanupInterval; // 自动清理间隔天数
  // 性能提示启用状�?
  bool performanceTipsEnabled; // 性能提示开�?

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
    bool autoStart,
    bool realTimeMonitoring,
    bool notificationsEnabled,
    String themeMode,
    String language,
    bool loggingEnabled,
    String logLevel,
    bool autoCleanupEnabled,
    int autoCleanupInterval,
    bool performanceTipsEnabled,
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
