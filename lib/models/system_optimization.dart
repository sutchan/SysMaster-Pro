// 鏂囦欢鍚? system_optimization.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 系统优化鐩稿叧妯″瀷瀹氫箟

import 'package:flutter/material.dart'; // 瀵煎叆TimeOfDay
import 'task_scheduler.dart'; // 瀵煎叆浠诲姟璋冨害鐩稿叧妯″瀷

/// 瑙嗚鏁堟灉绾у埆鏋氫妇
enum VisualEffectsLevel {
  full,    // 瀹屾暣瑙嗚鏁堟灉
  basic,   // 鍩烘湰瑙嗚鏁堟灉
  minimal, // 鏈€灏忚瑙夋晥鏋?  off,     // 鍏抽棴瑙嗚鏁堟灉
}

/// 瑙嗚鏁堟灉设置妯″瀷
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

/// 鐢垫簮璁″垝妯″瀷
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

/// 鐢垫簮设置妯″瀷
class PowerSettings {
  final String currentPlan;
  final List<PowerPlan> plans;

  PowerSettings({
    required this.currentPlan,
    required this.plans,
  });
}

/// 鍚姩搴旂敤妯″瀷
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



/// 绯荤粺淇濇姢设置妯″瀷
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

/// 杩樺師鐐圭被鍨嬫灇涓?enum RestorePointType {
  systemUpdate,
  applicationInstall,
  manual,
  systemCheckpoint,
}

/// 杩樺師鐐规ā鍨?class RestorePoint {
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

/// 绯荤粺设置妯″瀷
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

/// 系统优化寤鸿妯″瀷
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

/// 浼樺寲缁撴灉妯″瀷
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

/// 鍚姩椤规ā鍨?class StartupItem {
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

/// 鏈嶅姟鐘舵€佹灇涓?enum ServiceStatus {
  running,
  stopped,
  paused,
  starting,
  stopping,
}

/// 鏈嶅姟鍚姩绫诲瀷鏋氫妇
enum ServiceStartupType {
  automatic,
  manual,
  disabled,
  delayedAutomatic,
}

/// 鏈嶅姟椤规ā鍨?class ServiceItem {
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

/// 缃戠粶閫傞厤鍣ㄦā鍨?class NetworkAdapter {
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

/// 缃戠粶淇℃伅妯″瀷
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

/// 设置绫诲埆鏋氫妇
enum SettingCategory {
  visualEffects,
  powerSettings,
  startupApps,
  scheduledTasks,
  systemProtection,
}

/// 浼樺寲澶囦唤妯″瀷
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

