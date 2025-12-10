// settings.dart -

// : 1.0.0

// : 2025-11-30

// :

class AppSettings {

  // 开机自启

  bool autoStart;

  // 实时监控

  bool realTimeMonitoring;

  //

  bool notificationsEnabled; //

  //

  String themeMode; // : light, dark, system

  //

  String language; // : zh, en, etc.

  //

  bool loggingEnabled; //

  String logLevel; // : debug, info, warning, error, critical

  //

  bool autoCleanupEnabled; //

  int autoCleanupInterval; // (?

  //

  bool performanceTipsEnabled; //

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

  //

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

  // SONAppSettings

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

  // SON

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
