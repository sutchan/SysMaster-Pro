import 'package:flutter/material.dart';

/// 娴兼ê瀵叉い瑙勬殶閹诡喗膩閸?class OptimizationItem {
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

/// 閸氼垰濮╂い瑙勬殶閹诡喗膩閸?class StartupApp {
  final String id;
  final String name;
  final String path;
  final bool isEnabled;
  final int impactScore; // 瑜板崬鎼烽崚鍡樻殶閿?-10閿涘矁绉烘妯哄閸濆秷绉烘径?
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

/// 閺堝秴濮熼悩鑸碘偓浣圭亣娑?enum ServiceStatus {
  running,
  stopped,
  paused,
  starting,
  stopping,
}

/// 閺堝秴濮熼崥顖氬З缁鐎烽弸姘
enum ServiceStartupType {
  automatic,
  automaticDelayed,
  manual,
  disabled,
}

/// 缁崵绮洪張宥呭鏁版嵁濡€崇€?class SystemService {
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

/// 娴兼ê瀵插楦款唴娑撱儵鍣哥粙瀣閺嬫矮濡?enum OptimizationSeverity {
  low,
  medium,
  high,
}

/// 娴兼ê瀵插楦款唴鏁版嵁濡€崇€?class OptimizationSuggestion {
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

/// 娴兼ê瀵查幎銉ユ啞鏁版嵁濡€崇€?class OptimizationReport {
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

/// 缁崵绮烘导妯哄閸ｃ劎濮搁幀浣规殶閹诡喗膩閸?class SystemOptimizerState {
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
