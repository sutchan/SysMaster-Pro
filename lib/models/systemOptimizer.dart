import 'package:flutter/material.dart';

/// Optimization item class
class OptimizationItem {
  final String title;
  final String description;
  final bool isSelected;
  final IconData icon;

  OptimizationItem({
    required this.title,
    required this.description,
    required this.isSelected,
    required this.icon,
  });

  OptimizationItem copyWith({
    String? title,
    String? description,
    bool? isSelected,
    IconData? icon,
  }) {
    return OptimizationItem(
      title: title ?? this.title,
      description: description ?? this.description,
      isSelected: isSelected ?? this.isSelected,
      icon: icon ?? this.icon,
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

/// System optimizer state class
class SystemOptimizerState {
  final List<OptimizationItem> optimizationItems;
  final List<StartupApp> startupApps;
  final List<SystemService> services;
  final bool isLoading;
  final bool isApplying;
  final String? currentOptimizationStep;
  final int cleanProgress;
  final String? error;
  final DateTime? lastOptimizationTime;

  SystemOptimizerState({
    this.optimizationItems = const [],
    this.startupApps = const [],
    this.services = const [],
    this.isLoading = false,
    this.isApplying = false,
    this.currentOptimizationStep,
    this.cleanProgress = 0,
    this.error,
    this.lastOptimizationTime,
  });

  SystemOptimizerState copyWith({
    List<OptimizationItem>? optimizationItems,
    List<StartupApp>? startupApps,
    List<SystemService>? services,
    bool? isLoading,
    bool? isApplying,
    String? currentOptimizationStep,
    int? cleanProgress,
    String? error,
    DateTime? lastOptimizationTime,
  }) {
    return SystemOptimizerState(
      optimizationItems: optimizationItems ?? this.optimizationItems,
      startupApps: startupApps ?? this.startupApps,
      services: services ?? this.services,
      isLoading: isLoading ?? this.isLoading,
      isApplying: isApplying ?? this.isApplying,
      currentOptimizationStep: currentOptimizationStep,
      cleanProgress: cleanProgress ?? this.cleanProgress,
      error: error,
      lastOptimizationTime: lastOptimizationTime,
    );
  }
}
