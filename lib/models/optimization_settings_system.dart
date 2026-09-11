// 优化设置·系统设置组：系统设置/分类/备份模型。
part of 'optimization_settings.dart';

class SystemSettings with ValueEquality {
  final VisualEffectsSettings visualEffects;
  final PowerSettings powerSettings;
  final List<StartupApp> startupApps;
  final List<Map<String, dynamic>> scheduledTasks;
  final SystemProtectionSettings systemProtection;

  SystemSettings({
    required this.visualEffects,
    required this.powerSettings,
    required this.startupApps,
    required this.scheduledTasks,
    required this.systemProtection,
  });

  @override
  List<Object?> get props => [
    visualEffects,
    powerSettings,
    startupApps,
    scheduledTasks,
    systemProtection,
  ];

  factory SystemSettings.fromJson(Map<String, dynamic> json) {
    return SystemSettings(
      visualEffects: VisualEffectsSettings.fromJson(
        json['visualEffects'] as Map<String, dynamic>,
      ),
      powerSettings: PowerSettings.fromJson(
        json['powerSettings'] as Map<String, dynamic>,
      ),
      startupApps: (json['startupApps'] as List)
          .map((app) => StartupApp.fromJson(app as Map<String, dynamic>))
          .toList(),
      scheduledTasks: List<Map<String, dynamic>>.from(
        json['scheduledTasks'] as List,
      ),
      systemProtection: SystemProtectionSettings.fromJson(
        json['systemProtection'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'visualEffects': visualEffects.toJson(),
      'powerSettings': powerSettings.toJson(),
      'startupApps': startupApps.map((app) => app.toJson()).toList(),
      'scheduledTasks': scheduledTasks,
      'systemProtection': systemProtection.toJson(),
    };
  }
}

// 设置类别枚举
enum SettingCategory {
  visualEffects,
  powerSettings,
  startupApps,
  scheduledTasks,
  systemProtection,
}

// 优化备份模型
class OptimizationBackup with ValueEquality {
  final String id;
  final DateTime timestamp;
  final Map<String, dynamic> backupData;

  OptimizationBackup({
    required this.id,
    required this.timestamp,
    required this.backupData,
  });

  @override
  List<Object?> get props => [id, timestamp, backupData];

  factory OptimizationBackup.fromJson(Map<String, dynamic> json) {
    return OptimizationBackup(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      backupData: json['backupData'] as Map<String, dynamic>,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'backupData': backupData,
    };
  }
}
