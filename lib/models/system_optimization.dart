/// 文件名: system_optimization.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-02

/// 作者: Sut

/// 描述: System optimization models

/// Visual effects level enumeration

enum VisualEffectsLevel {

  full, // Full visual effects

  basic, // Basic visual effects

  minimal, // Minimal visual effects

  off, // No visual effects

}

/// Visual effects settings model

class VisualEffectsSettings {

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

}

/// Power plan model

class PowerPlan {

  final String id;

  final String name;

  final String description;

  PowerPlan({

    required this.id,

    required this.name,

    required this.description,

  });

}

/// Power settings model

class PowerSettings {

  final String currentPlan;

  final List<PowerPlan> plans;

  PowerSettings({

    required this.currentPlan,

    required this.plans,

  });

}

/// Startup app model

class StartupApp {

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

}

/// System protection settings model

class SystemProtectionSettings {

  final bool enabled;

  final int diskSpaceUsage;

  final List<Map<String, dynamic>> restorePoints;

  SystemProtectionSettings({

    required this.enabled,

    required this.diskSpaceUsage,

    required this.restorePoints,

  });

}

/// System settings model

class SystemSettings {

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

}

///

class OptimizationSuggestion {

  final String id;

  final String title;

  final String description;

  final int impactLevel;

  final bool isApplied;

  final String category;

  OptimizationSuggestion({

    required this.id,

    required this.title,

    required this.description,

    required this.impactLevel,

    required this.isApplied,

    required this.category,

  });

}

///

class OptimizationResult {

  final bool success;

  final String message;

  final int optimizedCount;

  final int beforeScore;

  final int afterScore;

  final DateTime timestamp;

  OptimizationResult({

    required this.success,

    required this.message,

    required this.optimizedCount,

    required this.beforeScore,

    required this.afterScore,

    required this.timestamp,

  });

}

/// 启动项模型

class StartupItem {

  final String id;

  final String name;

  final String path;

  final bool enabled;

  final int delay;

  StartupItem({

    required this.id,

    required this.name,

    required this.path,

    required this.enabled,

    required this.delay,

  });

}

/// 服务状态枚举

enum ServiceStatus {

  running,

  stopped,

  paused,

  starting,

  stopping,

}

///

enum ServiceStartupType {

  automatic,

  manual,

  disabled,

  delayedAutomatic,

}

/// 服务项模型

class ServiceItem {

  final String id;

  final String name;

  final String displayName;

  final String description;

  final ServiceStatus status;

  final ServiceStartupType startupType;

  final int score;

  final String path;

  final int? processId;

  ServiceItem({

    required this.id,

    required this.name,

    required this.displayName,

    required this.description,

    required this.status,

    required this.startupType,

    required this.score,

    required this.path,

    this.processId,

  });

}

/// 网络适配器模型

class NetworkAdapter {

  final String name;

  final String description;

  final bool isEnabled;

  final List<String> ipAddresses;

  final String macAddress;

  final int speed;

  NetworkAdapter({

    required this.name,

    required this.description,

    required this.isEnabled,

    required this.ipAddresses,

    required this.macAddress,

    required this.speed,

  });

}

///

class NetworkInfo {

  final bool isConnected;

  final String networkType;

  final double downloadSpeed;

  final double uploadSpeed;

  final int latency;

  final int score;

  final List<NetworkAdapter> adapters;

  NetworkInfo({

    required this.isConnected,

    required this.networkType,

    required this.downloadSpeed,

    required this.uploadSpeed,

    required this.latency,

    required this.score,

    required this.adapters,

  });

}

///

enum SettingCategory {

  visualEffects,

  powerSettings,

  startupApps,

  scheduledTasks,

  systemProtection,

}

///

class OptimizationBackup {

  final String id;

  final DateTime timestamp;

  final Map<String, dynamic> backupData;

  OptimizationBackup({

    required this.id,

    required this.timestamp,

    required this.backupData,

  });

}
