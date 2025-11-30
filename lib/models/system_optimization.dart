// 文件名: system_optimization.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 系统优化相关模型定义

import 'package:flutter/material.dart'; // 导入TimeOfDay
import 'task_scheduler.dart'; // 导入任务调度相关模型

/// 视觉效果级别枚举
enum VisualEffectsLevel {
  full,    // 完整视觉效果
  basic,   // 基本视觉效果
  minimal, // 最小视觉效果
  off,     // 关闭视觉效果
}

/// 视觉效果设置模型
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

/// 电源计划模型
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

/// 电源设置模型
class PowerSettings {
  final String currentPlan;
  final List<PowerPlan> plans;

  PowerSettings({
    required this.currentPlan,
    required this.plans,
  });
}

/// 启动应用模型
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



/// 系统保护设置模型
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

/// 还原点类型枚举
enum RestorePointType {
  systemUpdate,
  applicationInstall,
  manual,
  systemCheckpoint,
}

/// 还原点模型
class RestorePoint {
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

/// 系统设置模型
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

/// 系统优化建议模型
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
