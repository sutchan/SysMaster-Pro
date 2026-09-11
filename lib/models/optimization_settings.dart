// 系统优化设置相关模型与枚举（从 system_optimization.dart 抽离）。

import 'package:sysmaster_pro/utils/value_equality.dart';

// 视觉效果级别枚举
enum VisualEffectsLevel { full, basic, minimal, off }

// 视觉效果设置模型
class VisualEffectsSettings with ValueEquality {
  final bool enabled;
  final VisualEffectsLevel level;
  final bool windowAnimations;
  final bool desktopComposition;
  final bool taskbarAnimations;
  final bool smoothScrolling;

  VisualEffectsSettings({
    required this.enabled,
    required this.level,
    required this.windowAnimations,
    required this.desktopComposition,
    required this.taskbarAnimations,
    required this.smoothScrolling,
  });

  @override
  List<Object?> get props => [
    enabled,
    level,
    windowAnimations,
    desktopComposition,
    taskbarAnimations,
    smoothScrolling,
  ];

  factory VisualEffectsSettings.fromJson(Map<String, dynamic> json) {
    return VisualEffectsSettings(
      enabled: json['enabled'] as bool,
      level: VisualEffectsLevel.values.byName(json['level'] as String),
      windowAnimations: json['windowAnimations'] as bool,
      desktopComposition: json['desktopComposition'] as bool,
      taskbarAnimations: json['taskbarAnimations'] as bool,
      smoothScrolling: json['smoothScrolling'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'level': level.name,
      'windowAnimations': windowAnimations,
      'desktopComposition': desktopComposition,
      'taskbarAnimations': taskbarAnimations,
      'smoothScrolling': smoothScrolling,
    };
  }
}

// 电源计划模型
class PowerPlan with ValueEquality {
  final String id;
  final String name;
  final String description;

  PowerPlan({required this.id, required this.name, required this.description});

  @override
  List<Object?> get props => [id, name, description];

  factory PowerPlan.fromJson(Map<String, dynamic> json) {
    return PowerPlan(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'description': description};
  }
}

// 电源设置模型
class PowerSettings with ValueEquality {
  final String currentPlan;
  final List<PowerPlan> plans;

  PowerSettings({required this.currentPlan, required this.plans});

  @override
  List<Object?> get props => [currentPlan, plans];

  factory PowerSettings.fromJson(Map<String, dynamic> json) {
    return PowerSettings(
      currentPlan: json['currentPlan'] as String,
      plans: (json['plans'] as List)
          .map((plan) => PowerPlan.fromJson(plan as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentPlan': currentPlan,
      'plans': plans.map((plan) => plan.toJson()).toList(),
    };
  }
}

// 启动项应用模型
class StartupApp with ValueEquality {
  final String id;
  final String name;
  final String path;
  final bool enabled;
  final int delay;

  StartupApp({
    required this.id,
    required this.name,
    required this.path,
    required this.enabled,
    required this.delay,
  });

  @override
  List<Object?> get props => [id, name, path, enabled, delay];

  factory StartupApp.fromJson(Map<String, dynamic> json) {
    return StartupApp(
      id: json['id'] as String,
      name: json['name'] as String,
      path: json['path'] as String,
      enabled: json['enabled'] as bool,
      delay: json['delay'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'enabled': enabled,
      'delay': delay,
    };
  }
}

// 系统保护设置模型
class SystemProtectionSettings with ValueEquality {
  final bool enabled;
  final int diskSpaceUsage;
  final List<Map<String, dynamic>> restorePoints;

  SystemProtectionSettings({
    required this.enabled,
    required this.diskSpaceUsage,
    required this.restorePoints,
  });

  @override
  List<Object?> get props => [enabled, diskSpaceUsage, restorePoints];

  factory SystemProtectionSettings.fromJson(Map<String, dynamic> json) {
    return SystemProtectionSettings(
      enabled: json['enabled'] as bool,
      diskSpaceUsage: json['diskSpaceUsage'] as int,
      restorePoints: List<Map<String, dynamic>>.from(
        json['restorePoints'] as List,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'diskSpaceUsage': diskSpaceUsage,
      'restorePoints': restorePoints,
    };
  }
}

// 系统设置模型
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
