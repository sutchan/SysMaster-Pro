// settings.dart - 搴旂敤设置妯″瀷
// 版本: 1.0.0
// 更新日期: 2025-11-30
// 描述: 瀹氫箟搴旂敤鐨勬墍鏈夎缃€夐」鍜屽簭鍒楀寲鏂规硶

class AppSettings {
  // 绯荤粺设置
  bool autoStart; // 寮€鏈鸿嚜鍚?  bool realTimeMonitoring; // 瀹炴椂鐩戞帶
  
  // 閫氱煡设置
  bool notificationsEnabled; // 鍚敤閫氱煡
  
  // 澶栬设置
  String themeMode; // 涓婚妯″紡: light, dark, system
  
  // 璇█设置
  String language; // 璇█浠ｇ爜: zh, en, etc.
  
  // 鏃ュ織设置
  bool loggingEnabled; // 鍚敤鏃ュ織
  String logLevel; // 鏃ュ織绾у埆: debug, info, warning, error, critical
  
  // 鑷姩娓呯悊设置
  bool autoCleanupEnabled; // 鍚敤鑷姩娓呯悊
  int autoCleanupInterval; // 鑷姩娓呯悊闂撮殧(澶?
  
  // 鎬ц兘浼樺寲设置
  bool performanceTipsEnabled; // 鍚敤鎬ц兘鎻愮ず
  
  // 鏋勯€犲嚱鏁?  AppSettings({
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
  
  // 榛樿设置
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
  
  // 浠嶫SON鍒涘缓AppSettings瀹炰緥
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
    };
  }
  
  // 澶嶅埗鏂规硶锛岀敤浜庡垱寤轰慨鏀瑰悗鐨勫壇鏈?  AppSettings copyWith({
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
