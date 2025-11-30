/// 文件名: settings.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 设置数据模型，用于存储应用程序的各种设置选项
/// 作者: Sut

class AppSettings {
  /// 是否启用自动启动
  bool autoStart;
  
  /// 是否启用实时监控
  bool realTimeMonitoring;
  
  /// 是否启用通知
  bool notificationsEnabled;
  
  /// 主题模式：light/dark/system
  String themeMode;
  
  /// 语言设置
  String language;
  
  /// 是否启用日志记录
  bool loggingEnabled;
  
  /// 日志级别：debug/info/warning/error
  String logLevel;
  
  /// 是否启用自动清理
  bool autoCleanupEnabled;
  
  /// 自动清理间隔（天）
  int autoCleanupInterval;
  
  /// 是否启用性能优化建议
  bool performanceTipsEnabled;
  
  /// 构造函数
  AppSettings({
    this.autoStart = false,
    this.realTimeMonitoring = true,
    this.notificationsEnabled = true,
    this.themeMode = 'system',
    this.language = 'zh_CN',
    this.loggingEnabled = true,
    this.logLevel = 'info',
    this.autoCleanupEnabled = false,
    this.autoCleanupInterval = 7,
    this.performanceTipsEnabled = true,
  });
  
  /// 从JSON创建AppSettings实例
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      autoStart: json['autoStart'] ?? false,
      realTimeMonitoring: json['realTimeMonitoring'] ?? true,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      themeMode: json['themeMode'] ?? 'system',
      language: json['language'] ?? 'zh_CN',
      loggingEnabled: json['loggingEnabled'] ?? true,
      logLevel: json['logLevel'] ?? 'info',
      autoCleanupEnabled: json['autoCleanupEnabled'] ?? false,
      autoCleanupInterval: json['autoCleanupInterval'] ?? 7,
      performanceTipsEnabled: json['performanceTipsEnabled'] ?? true,
    );
  }
  
  /// 转换为JSON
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
  
  /// 获取默认设置
  static AppSettings get defaultSettings {
    return AppSettings();
  }
}