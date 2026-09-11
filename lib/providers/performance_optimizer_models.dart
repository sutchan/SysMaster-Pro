// 性能优化相关状态模型（从 performance_optimizer_provider.dart 抽离）。
// 包含 Provider 状态快照与优化建议模型。
import 'package:sysmaster_pro/services/system/performance_optimization_service.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

/// 性能优化状态类：在一次快照中描述当前优化进度、最新统计与历史数据。
class PerformanceOptimizerState with ValueEquality {
  /// 是否正在优化。
  final bool isOptimizing;

  /// 优化是否已完成。
  final bool optimizationComplete;

  /// 优化进度（0.0 ~ 1.0）。
  final double optimizationProgress;

  /// 当前优化步骤描述。
  final String currentOptimizationStep;

  /// 最新性能统计。
  final PerformanceStatistics? latestStatistics;

  /// 性能统计历史列表（最近 [maxHistoryRecords] 条）。
  final List<PerformanceStatistics> statisticsHistory;

  /// 最近一次内存清理结果。
  final PerfMemoryCleanupResult? lastMemoryCleanupResult;

  /// 最近一次系统优化结果。
  final SystemOptimizationResult? lastSystemOptimizationResult;

  /// 优化建议列表。
  final List<OptimizerSuggestion> optimizationSuggestions;

  PerformanceOptimizerState({
    this.isOptimizing = false,
    this.optimizationComplete = false,
    this.optimizationProgress = 0.0,
    this.currentOptimizationStep = '',
    this.latestStatistics,
    this.statisticsHistory = const [],
    this.lastMemoryCleanupResult,
    this.lastSystemOptimizationResult,
    this.optimizationSuggestions = const [],
  });

  /// 返回复制后的新状态，仅覆盖传入字段。
  PerformanceOptimizerState copyWith({
    bool? isOptimizing,
    bool? optimizationComplete,
    double? optimizationProgress,
    String? currentOptimizationStep,
    PerformanceStatistics? latestStatistics,
    List<PerformanceStatistics>? statisticsHistory,
    PerfMemoryCleanupResult? lastMemoryCleanupResult,
    SystemOptimizationResult? lastSystemOptimizationResult,
    List<OptimizerSuggestion>? optimizationSuggestions,
  }) {
    return PerformanceOptimizerState(
      isOptimizing: isOptimizing ?? this.isOptimizing,
      optimizationComplete: optimizationComplete ?? this.optimizationComplete,
      optimizationProgress: optimizationProgress ?? this.optimizationProgress,
      currentOptimizationStep:
          currentOptimizationStep ?? this.currentOptimizationStep,
      latestStatistics: latestStatistics ?? this.latestStatistics,
      statisticsHistory: statisticsHistory ?? this.statisticsHistory,
      lastMemoryCleanupResult:
          lastMemoryCleanupResult ?? this.lastMemoryCleanupResult,
      lastSystemOptimizationResult:
          lastSystemOptimizationResult ?? this.lastSystemOptimizationResult,
      optimizationSuggestions:
          optimizationSuggestions ?? this.optimizationSuggestions,
    );
  }

  @override
  List<Object?> get props => [
    isOptimizing,
    optimizationComplete,
    optimizationProgress,
    currentOptimizationStep,
    latestStatistics,
    statisticsHistory,
    lastMemoryCleanupResult,
    lastSystemOptimizationResult,
    optimizationSuggestions,
  ];
}

/// 优化建议类：描述一条可执行的优化建议及其触发操作。
class OptimizerSuggestion with ValueEquality {
  /// 建议标题。
  final String title;

  /// 建议详细说明。
  final String description;

  /// 建议执行的动作标识（对应 Provider 中的 switch 分支）。
  final String action;

  /// 优先级（数字越小越优先）。
  final int priority;

  /// 是否已完成。
  final bool isCompleted;

  OptimizerSuggestion({
    required this.title,
    required this.description,
    required this.action,
    this.priority = 0,
    this.isCompleted = false,
  });

  @override
  List<Object?> get props => [title, description, action, priority, isCompleted];

  @override
  String toString() {
    return 'OptimizerSuggestion{title: $title, description: $description, action: $action, priority: $priority, isCompleted: $isCompleted}';
  }
}