// settings.dart - 应用设置模型
// 版本: 1.0.0
// 更新日期: 2025-11-30
// 描述: 定义应用的所有设置选项和序列化方法

class AppSettings {
  // 系统设置
  bool autoStart; // 开机自启
  bool realTimeMonitoring; // 实时监控
  
  // 通知设置
  bool notificationsEnabled; // 启用通知
  
  // 外观设置
  String themeMode; // 主题模式: light, dark, system
  
  // 语言设置
  String language; // 语言代码: zh, en, etc.
  
  // 日志设置
  bool loggingEnabled; // 启用日志
  String logLevel; // 日志级别: debug, info, warning, error, critical
  
  // 自动清理设置
  bool autoCleanupEnabled; // 启用自动清理
  int autoCleanupInterval; // 自动清理间隔(天)
  
  // 性能优化设置
  bool performanceTipsEnabled; // 启用性能提示
  
  // 构造函数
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
  
  // 默认设置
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
  
  // 复制方法，用于创建修改后的副本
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
      performanceTipsEnabled: performanceTipsEnabled ?? this.performanceTipsEnabled,
    );
  }
}