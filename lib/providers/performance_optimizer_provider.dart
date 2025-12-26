// 文件: performance_optimizer_provider.dart
// 版本: 1.0.14
// 更新日期: 2025-12-21
// 作者: Sut
// 描述: 性能优化状态管理Provider

import 'dart:async';
import 'package:flutter/material.dart';
import '../services/performance_optimization_service.dart';
import '../modules/log_manager.dart';

// 性能优化状态类
class PerformanceOptimizerState {
  final bool isOptimizing;
  final bool optimizationComplete;
  final double optimizationProgress;
  final String currentOptimizationStep;
  final PerformanceStatistics? latestStatistics;
  final List<PerformanceStatistics> statisticsHistory;
  final MemoryCleanupResult? lastMemoryCleanupResult;
  final SystemOptimizationResult? lastSystemOptimizationResult;
  final List<OptimizationSuggestion> optimizationSuggestions;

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

  PerformanceOptimizerState copyWith({
    bool? isOptimizing,
    bool? optimizationComplete,
    double? optimizationProgress,
    String? currentOptimizationStep,
    PerformanceStatistics? latestStatistics,
    List<PerformanceStatistics>? statisticsHistory,
    MemoryCleanupResult? lastMemoryCleanupResult,
    SystemOptimizationResult? lastSystemOptimizationResult,
    List<OptimizationSuggestion>? optimizationSuggestions,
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
}

// 优化建议类
class OptimizationSuggestion {
  final String title;
  final String description;
  final String action;
  final int priority;
  final bool isCompleted;

  OptimizationSuggestion({
    required this.title,
    required this.description,
    required this.action,
    this.priority = 0,
    this.isCompleted = false,
  });

  @override
  String toString() {
    return 'OptimizationSuggestion{title: $title, description: $description, action: $action, priority: $priority, isCompleted: $isCompleted}';
  }
}

// 性能优化状态管理Provider
class PerformanceOptimizerProvider extends ChangeNotifier {
  // 性能优化状态
  PerformanceOptimizerState _state = PerformanceOptimizerState();

  // 性能优化服务实例
  final PerformanceOptimizationService _optimizationService =
      PerformanceOptimizationService();

  // 日志管理器实例
  final LogManager _logManager = LogManager();

  // 定时更新计时器
  Timer? _updateTimer;

  // 更新间隔（秒）
  static const int _updateIntervalSeconds = 5;

  // 历史数据最大记录数
  static const int _maxHistoryRecords = 50;

  // 获取当前状态
  PerformanceOptimizerState get state => _state;

  // 初始化性能优化Provider
  Future<void> initialize() async {
    await _logManager.logInfo('Initializing PerformanceOptimizerProvider...',
        'PerformanceOptimizerProvider');

    // 初始化性能优化服务
    await _optimizationService.initialize();

    // 生成初始优化建议
    _generateOptimizationSuggestions();

    // 获取初始性能统计
    await updatePerformanceStatistics();

    // 启动定时更新
    _startPeriodicUpdates();

    await _logManager.logInfo(
        'PerformanceOptimizerProvider initialized successfully',
        'PerformanceOptimizerProvider');
  }

  // 启动定时更新
  void _startPeriodicUpdates() {
    _updateTimer = Timer.periodic(
      Duration(seconds: _updateIntervalSeconds),
      (timer) async {
        await updatePerformanceStatistics();
      },
    );
  }

  // 停止定时更新
  void _stopPeriodicUpdates() {
    _updateTimer?.cancel();
    _updateTimer = null;
  }

  // 更新性能统计信息
  Future<void> updatePerformanceStatistics() async {
    await _logManager.logInfo(
        'Updating performance statistics...', 'PerformanceOptimizerProvider');

    try {
      final statistics = await _optimizationService.getPerformanceStatistics();

      // 更新历史数据
      final updatedHistory =
          List<PerformanceStatistics>.from(_state.statisticsHistory);
      updatedHistory.add(statistics);

      // 限制历史记录数量
      if (updatedHistory.length > _maxHistoryRecords) {
        updatedHistory.removeAt(0);
      }

      _state = _state.copyWith(
        latestStatistics: statistics,
        statisticsHistory: updatedHistory,
      );

      notifyListeners();

      await _logManager.logInfo('Performance statistics updated successfully',
          'PerformanceOptimizerProvider');
    } catch (e) {
      await _logManager.logError('Failed to update performance statistics: $e',
          'PerformanceOptimizerProvider');
    }
  }

  // 生成优化建议
  void _generateOptimizationSuggestions() {
    final suggestions = <OptimizationSuggestion>[];

    // 根据当前性能状态生成建议
    if (_state.latestStatistics != null) {
      final stats = _state.latestStatistics!;

      // CPU使用率高的建议
      if (stats.cpuUsage > 80) {
        suggestions.add(OptimizationSuggestion(
          title: 'CPU使用率过高',
          description: '当前CPU使用率超过80%，建议关闭不必要的程序或进程。',
          action: 'cleanup_processes',
          priority: 1,
        ));
      }

      // 内存使用率高的建议
      if (stats.memoryUsage.usagePercentage > 70) {
        suggestions.add(OptimizationSuggestion(
          title: '内存使用率过高',
          description: '当前内存使用率超过70%，建议执行内存清理或关闭不必要的程序。',
          action: 'cleanup_memory',
          priority: 1,
        ));
      }

      // 磁盘使用率高的建议
      if (stats.diskUsage > 85) {
        suggestions.add(OptimizationSuggestion(
          title: '磁盘使用率过高',
          description: '当前磁盘使用率超过85%，建议清理磁盘空间或扩展存储。',
          action: 'cleanup_disk',
          priority: 1,
        ));
      }
    }

    // 添加常规建议
    suggestions.addAll([
      OptimizationSuggestion(
        title: '执行系统优化',
        description: '定期执行系统优化可以提高系统性能和稳定性。',
        action: 'optimize_system',
        priority: 2,
      ),
      OptimizationSuggestion(
        title: '更新系统驱动',
        description: '保持系统驱动程序更新可以提高硬件性能和兼容性。',
        action: 'update_drivers',
        priority: 3,
      ),
      OptimizationSuggestion(
        title: '检查系统安全',
        description: '定期扫描系统可以防止恶意软件影响性能。',
        action: 'scan_security',
        priority: 3,
      ),
    ]);

    _state = _state.copyWith(optimizationSuggestions: suggestions);
    notifyListeners();
  }

  // 执行建议操作
  Future<void> executeSuggestionAction(String action) async {
    await _logManager.logInfo(
        'Executing suggestion action: $action', 'PerformanceOptimizerProvider');

    try {
      switch (action) {
        case 'cleanup_memory':
          await cleanupMemory();
          break;
        case 'optimize_system':
          await optimizeSystem();
          break;
        case 'cleanup_processes':
          // 这里可以添加进程清理逻辑
          await _logManager.logInfo('Process cleanup action executed',
              'PerformanceOptimizerProvider');
          break;
        case 'cleanup_disk':
          // 这里可以添加磁盘清理逻辑
          await _logManager.logInfo(
              'Disk cleanup action executed', 'PerformanceOptimizerProvider');
          break;
        case 'update_drivers':
          // 这里可以添加驱动更新提示
          await _logManager.logInfo(
              'Driver update action executed', 'PerformanceOptimizerProvider');
          break;
        case 'scan_security':
          // 这里可以添加安全扫描提示
          await _logManager.logInfo(
              'Security scan action executed', 'PerformanceOptimizerProvider');
          break;
      }

      // 重新生成优化建议
      _generateOptimizationSuggestions();
    } catch (e) {
      await _logManager.logError(
          'Failed to execute suggestion action $action: $e',
          'PerformanceOptimizerProvider');
    }
  }

  // 执行内存清理
  Future<void> cleanupMemory() async {
    await _logManager.logInfo(
        'Starting memory cleanup...', 'PerformanceOptimizerProvider');

    try {
      // 更新状态为正在优化
      _state = _state.copyWith(
        isOptimizing: true,
        currentOptimizationStep: '清理内存',
        optimizationProgress: 0.3,
        optimizationComplete: false,
      );
      notifyListeners();

      // 执行内存清理
      final result = await _optimizationService.cleanupMemory();

      // 更新状态
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 1.0,
        optimizationComplete: true,
        lastMemoryCleanupResult: result,
      );

      // 更新性能统计
      await updatePerformanceStatistics();

      notifyListeners();

      await _logManager.logInfo('Memory cleanup completed successfully',
          'PerformanceOptimizerProvider');
    } catch (e) {
      await _logManager.logError(
          'Failed to cleanup memory: $e', 'PerformanceOptimizerProvider');

      // 更新状态为优化失败
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 0.0,
        optimizationComplete: false,
      );

      notifyListeners();
    }
  }

  // 执行系统优化
  Future<void> optimizeSystem() async {
    await _logManager.logInfo(
        'Starting system optimization...', 'PerformanceOptimizerProvider');

    try {
      // 更新状态为正在优化
      _state = _state.copyWith(
        isOptimizing: true,
        currentOptimizationStep: '开始系统优化',
        optimizationProgress: 0.1,
        optimizationComplete: false,
      );
      notifyListeners();

      // 执行系统优化
      final result = await _optimizationService.optimizeSystem();

      // 更新状态
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 1.0,
        optimizationComplete: true,
        lastSystemOptimizationResult: result,
      );

      // 更新性能统计
      await updatePerformanceStatistics();

      notifyListeners();

      await _logManager.logInfo('System optimization completed successfully',
          'PerformanceOptimizerProvider');
    } catch (e) {
      await _logManager.logError(
          'Failed to optimize system: $e', 'PerformanceOptimizerProvider');

      // 更新状态为优化失败
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 0.0,
        optimizationComplete: false,
      );

      notifyListeners();
    }
  }

  // 重置优化状态
  void resetOptimizationState() {
    _state = _state.copyWith(
      isOptimizing: false,
      optimizationComplete: false,
      optimizationProgress: 0.0,
      currentOptimizationStep: '',
    );
    notifyListeners();
  }

  // 关闭性能优化服务
  Future<void> dispose() async {
    await _logManager.logInfo('Disposing PerformanceOptimizerProvider...',
        'PerformanceOptimizerProvider');

    // 停止定时更新
    _stopPeriodicUpdates();

    // 关闭性能优化服务
    await _optimizationService.close();

    await _logManager.logInfo(
        'PerformanceOptimizerProvider disposed successfully',
        'PerformanceOptimizerProvider');

    super.dispose();
  }
}
