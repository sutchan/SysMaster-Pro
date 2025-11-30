// ? system_optimization.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : 

import 'package:flutter/material.dart'; // TimeOfDay
import 'task_scheduler.dart'; // 

/// 
enum VisualEffectsLevel {
  full,    // 
  basic,   // 
  minimal, // ?  off,     // 
}

/// 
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

/// 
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

/// 
class PowerSettings {
  final String currentPlan;
  final List<PowerPlan> plans;

  PowerSettings({
    required this.currentPlan,
    required this.plans,
  });
}

/// 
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



/// 
class SystemProtectionSettings {
  final bool enabled;
  final int diskSpaceUsage;
  final List<RestorePoint> restorePoints;

  SystemProtectionSettings({
    required this.enabled,
    required this.diskSpaceUsage,
    required this.restorePoints,
  });
}

/// ?enum RestorePointType {
  systemUpdate,
  applicationInstall,
  manual,
  systemCheckpoint,
}

/// ?class RestorePoint {
  final String id;
  final String name;
  final DateTime date;
  final RestorePointType type;

  RestorePoint({
    required this.id,
    required this.name,
    required this.date,
    required this.type,
  });
}

/// 
class SystemSettings {
  final VisualEffectsSettings visualEffects;
  final PowerSettings powerSettings;
  final List<StartupApp> startupApps;
  final List<ScheduledTask> scheduledTasks;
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

/// ?class StartupItem {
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

/// ?enum ServiceStatus {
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

/// ?class ServiceItem {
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

/// ?class NetworkAdapter {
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

