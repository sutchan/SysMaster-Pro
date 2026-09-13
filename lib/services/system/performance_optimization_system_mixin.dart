// part of performance_optimization_service.dart —— 系统优化执行 mixin。
part of 'performance_optimization_service.dart';

/// 系统优化执行混入（内存清理/启动项/视觉效果/电源）。
mixin PerformanceOptimizationSystemMixin on PerformanceOptimizationServiceBase {
  // 执行内存清理
  Future<PerfMemoryCleanupResult> cleanupMemory() async {
    await _logManager.logInfo(
      'Cleaning up memory...',
      'PerformanceOptimizationService',
    );

    try {
      // 获取内存使用情况
      PerfMemoryUsage beforeUsage = await _getMemoryUsage();

      // 在Dart中，内存清理主要由垃圾回收器自动处理
      // 我们通过比较清理前后的内存使用情况来评估清理效果

      // 短暂延迟，让垃圾回收器有时间工作
      await Future<void>.delayed(const Duration(milliseconds: 500));

      // 获取清理后的内存使用情况
      PerfMemoryUsage afterUsage = await _getMemoryUsage();

      // 计算释放的内存
      int freedMemory = beforeUsage.used - afterUsage.used;

      await _logManager.logInfo(
        'Memory cleanup completed, freed $freedMemory bytes',
        'PerformanceOptimizationService',
      );

      return PerfMemoryCleanupResult(
        success: true,
        freedMemory: freedMemory,
        beforeUsage: beforeUsage,
        afterUsage: afterUsage,
        timestamp: DateTime.now(),
      );
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to cleanup memory: $e',
        'PerformanceOptimizationService',
        st,
      );

      return PerfMemoryCleanupResult(
        success: false,
        freedMemory: 0,
        beforeUsage: PerfMemoryUsage(total: 0, used: 0, available: 0),
        afterUsage: PerfMemoryUsage(total: 0, used: 0, available: 0),
        timestamp: DateTime.now(),
      );
    }
  }

  // 执行系统优化
  Future<SystemOptimizationResult> optimizeSystem() async {
    await _logManager.logInfo(
      'Optimizing system...',
      'PerformanceOptimizationService',
    );

    try {
      // 1. 执行内存清理
      PerfMemoryCleanupResult memoryResult = await cleanupMemory();

      // 2. 优化启动项
      int startupItemsOptimized = await _optimizeStartupItems();

      // 3. 优化视觉效果
      bool visualEffectsOptimized = await _optimizeVisualEffects();

      // 4. 优化电源设置
      bool powerSettingsOptimized = await _optimizePowerSettings();

      return SystemOptimizationResult(
        success: true,
        memoryCleanupResult: memoryResult,
        startupItemsOptimized: startupItemsOptimized,
        visualEffectsOptimized: visualEffectsOptimized,
        powerSettingsOptimized: powerSettingsOptimized,
        timestamp: DateTime.now(),
      );
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to optimize system: $e',
        'PerformanceOptimizationService',
        st,
      );

      return SystemOptimizationResult(
        success: false,
        memoryCleanupResult: PerfMemoryCleanupResult(
          success: false,
          freedMemory: 0,
          beforeUsage: PerfMemoryUsage(total: 0, used: 0, available: 0),
          afterUsage: PerfMemoryUsage(total: 0, used: 0, available: 0),
          timestamp: DateTime.now(),
        ),
        startupItemsOptimized: 0,
        visualEffectsOptimized: false,
        powerSettingsOptimized: false,
        timestamp: DateTime.now(),
      );
    }
  }
}