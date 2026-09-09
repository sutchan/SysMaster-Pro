// part of performance_optimizer_provider.dart —— 优化操作执行 mixin。
part of 'performance_optimizer_provider.dart';

/// 性能优化 Provider 操作 mixin：内存清理、系统优化、建议执行与状态重置。
mixin PerformanceOptimizerActionsMixin on PerformanceOptimizerProviderBase {
  /// 执行建议对应的动作（cleanup_memory / optimize_system 等）。
  Future<void> executeSuggestionAction(String action) async {
    await _logManager.logInfo(
      'Executing suggestion action: $action',
      'PerformanceOptimizerProvider',
    );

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
          await _logManager.logInfo(
            'Process cleanup action executed',
            'PerformanceOptimizerProvider',
          );
          break;
        case 'cleanup_disk':
          // 这里可以添加磁盘清理逻辑
          await _logManager.logInfo(
            'Disk cleanup action executed',
            'PerformanceOptimizerProvider',
          );
          break;
        case 'update_drivers':
          // 这里可以添加驱动更新提示
          await _logManager.logInfo(
            'Driver update action executed',
            'PerformanceOptimizerProvider',
          );
          break;
        case 'scan_security':
          // 这里可以添加安全扫描提示
          await _logManager.logInfo(
            'Security scan action executed',
            'PerformanceOptimizerProvider',
          );
          break;
      }

      // 重新生成优化建议
      _generateOptimizationSuggestions();
    } on Object catch (_) {
      await _logManager.logError(
        PerformanceMessages.executeActionFailed,
        'PerformanceOptimizerProvider',
      );
    }
  }

  /// 执行内存清理，并更新状态与性能统计。
  Future<void> cleanupMemory() async {
    await _logManager.logInfo(
      'Starting memory cleanup...',
      'PerformanceOptimizerProvider',
    );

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

      await _logManager.logInfo(
        'Memory cleanup completed successfully',
        'PerformanceOptimizerProvider',
      );
    } on Object catch (_) {
      await _logManager.logError(
        PerformanceMessages.cleanupMemoryFailed,
        'PerformanceOptimizerProvider',
      );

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

  /// 执行系统优化，并更新状态与性能统计。
  Future<void> optimizeSystem() async {
    await _logManager.logInfo(
      'Starting system optimization...',
      'PerformanceOptimizerProvider',
    );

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

      await _logManager.logInfo(
        'System optimization completed successfully',
        'PerformanceOptimizerProvider',
      );
    } on Object catch (_) {
      await _logManager.logError(
        PerformanceMessages.optimizeSystemFailed,
        'PerformanceOptimizerProvider',
      );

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

  /// 重置优化状态为初始值。
  void resetOptimizationState() {
    _state = _state.copyWith(
      isOptimizing: false,
      optimizationComplete: false,
      optimizationProgress: 0.0,
      currentOptimizationStep: '',
    );
    notifyListeners();
  }
}