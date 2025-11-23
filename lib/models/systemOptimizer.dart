/// 文件名: systemOptimizer.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 系统优化模型，定义优化项、启动应用、系统服务和垃圾文件等数据结构

import 'package:flutter/material.dart';

/// Optimization item class
class OptimizationItem {
  final String title;
  final String description;
  final bool isSelected;
  final IconData icon;
  final OptimizationSeverity severity;

  OptimizationItem({
    required this.title,
    required this.description,
    required this.isSelected,
    required this.icon,
    this.severity = OptimizationSeverity.medium,
  });

  OptimizationItem copyWith({
    String? title,
    String? description,
    bool? isSelected,
    IconData? icon,
    OptimizationSeverity? severity,
  }) {
    return OptimizationItem(
      title: title ?? this.title,
      description: description ?? this.description,
      isSelected: isSelected ?? this.isSelected,
      icon: icon ?? this.icon,
      severity: severity ?? this.severity,
    );
  }
}

/// Startup application class
class StartupApp {
  final String id;
  final String name;
  final String path;
  final bool isEnabled;
  final int impactScore; // Impact score from 1-10, where 10 is the highest impact
  StartupApp({
    required this.id,
    required this.name,
    required this.path,
    required this.isEnabled,
    required this.impactScore,
  });

  StartupApp copyWith({
    String? id,
    String? name,
    String? path,
    bool? isEnabled,
    int? impactScore,
  }) {
    return StartupApp(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      isEnabled: isEnabled ?? this.isEnabled,
      impactScore: impactScore ?? this.impactScore,
    );
  }
}

/// Service status enum
enum ServiceStatus {
  running,
  stopped,
  paused,
  starting,
  stopping,
}

/// Service startup type
enum ServiceStartupType {
  automatic,
  automaticDelayed,
  manual,
  disabled,
}

/// System service class
class SystemService {
  final String id;
  final String name;
  final String description;
  final ServiceStatus status;
  final ServiceStartupType startupType;
  final bool isOptimized;
  final bool canBeDisabled;

  SystemService({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.startupType,
    required this.isOptimized,
    required this.canBeDisabled,
  });

  SystemService copyWith({
    String? id,
    String? name,
    String? description,
    ServiceStatus? status,
    ServiceStartupType? startupType,
    bool? isOptimized,
    bool? canBeDisabled,
  }) {
    return SystemService(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      status: status ?? this.status,
      startupType: startupType ?? this.startupType,
      isOptimized: isOptimized ?? this.isOptimized,
      canBeDisabled: canBeDisabled ?? this.canBeDisabled,
    );
  }
}

/// Optimization severity enum
enum OptimizationSeverity {
  low,
  medium,
  high,
}

/// Optimization suggestion class
class OptimizationSuggestion {
  final String title;
  final String description;
  final OptimizationSeverity severity;
  final List<String> affectedItems;

  OptimizationSuggestion({
    required this.title,
    required this.description,
    required this.severity,
    required this.affectedItems,
  });
}

/// Optimization report class
class OptimizationReport {
  final DateTime timestamp;
  final int optimizationScore;
  final List<OptimizationSuggestion> suggestions;
  final int optimizedItems;
  final int potentialPerformanceGain;

  OptimizationReport({
    required this.timestamp,
    required this.optimizationScore,
    required this.suggestions,
    required this.optimizedItems,
    required this.potentialPerformanceGain,
  });
}

/// 垃圾文件类
class JunkFile {
  final String id;
  final String name;
  final String path;
  final int sizeBytes;
  final String category;
  final DateTime lastAccessed;
  final bool isSelected;

  JunkFile({
    required this.id,
    required this.name,
    required this.path,
    required this.sizeBytes,
    required this.category,
    required this.lastAccessed,
    this.isSelected = false,
  });

  JunkFile copyWith({
    String? id,
    String? name,
    String? path,
    int? sizeBytes,
    String? category,
    DateTime? lastAccessed,
    bool? isSelected,
  }) {
    return JunkFile(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      category: category ?? this.category,
      lastAccessed: lastAccessed ?? this.lastAccessed,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

/// System optimizer state class
class SystemOptimizerState {
  final List<OptimizationItem> optimizationItems;
  final List<StartupApp> startupApps;
  final List<SystemService> services;
  final List<JunkFile> junkFiles;
  final bool isLoading;
  final bool isApplying;
  final String? currentOptimizationStep;
  final int cleanProgress;
  final String? error;
  final DateTime? lastOptimizationTime;
  final int optimizationScore;

  SystemOptimizerState({
    this.optimizationItems = const [],
    this.startupApps = const [],
    this.services = const [],
    this.junkFiles = const [],
    this.isLoading = false,
    this.isApplying = false,
    this.currentOptimizationStep,
    this.cleanProgress = 0,
    this.error,
    this.lastOptimizationTime,
    this.optimizationScore = 75,
  });

  SystemOptimizerState copyWith({
    List<OptimizationItem>? optimizationItems,
    List<StartupApp>? startupApps,
    List<SystemService>? services,
    List<JunkFile>? junkFiles,
    bool? isLoading,
    bool? isApplying,
    String? currentOptimizationStep,
    int? cleanProgress,
    String? error,
    DateTime? lastOptimizationTime,
    int? optimizationScore,
  }) {
    return SystemOptimizerState(
      optimizationItems: optimizationItems ?? this.optimizationItems,
      startupApps: startupApps ?? this.startupApps,
      services: services ?? this.services,
      junkFiles: junkFiles ?? this.junkFiles,
      isLoading: isLoading ?? this.isLoading,
      isApplying: isApplying ?? this.isApplying,
      currentOptimizationStep: currentOptimizationStep ?? this.currentOptimizationStep,
      cleanProgress: cleanProgress ?? this.cleanProgress,
      error: error ?? this.error,
      lastOptimizationTime: lastOptimizationTime ?? this.lastOptimizationTime,
      optimizationScore: optimizationScore ?? this.optimizationScore,
    );
  }
}