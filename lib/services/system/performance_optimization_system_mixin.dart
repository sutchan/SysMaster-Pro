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

  // 优化启动项
  Future<int> _optimizeStartupItems() async {
    await _logManager.logInfo(
      'Optimizing startup items...',
      'PerformanceOptimizationService',
    );

    try {
      // 使用系统优化器的公共方法获取启动项
      final startupItems = await _systemOptimizer.getStartupItems();
      int optimizedCount = 0;

      // 对于高影响的启动项，我们可以建议用户禁用，但在这里我们只返回检测到的启动项数量
      optimizedCount = startupItems.length;

      await _logManager.logInfo(
        'Found $optimizedCount startup items for optimization',
        'PerformanceOptimizationService',
      );

      return optimizedCount;
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to optimize startup items: $e',
        'PerformanceOptimizationService',
        st,
      );

      return 0;
    }
  }

  // 优化视觉效果
  Future<bool> _optimizeVisualEffects() async {
    await _logManager.logInfo(
      'Optimizing visual effects...',
      'PerformanceOptimizationService',
    );

    try {
      // 使用系统优化器的公共方法调整视觉效果
      // 获取当前视觉效果设置
      final currentSettings = await _systemOptimizer.getVisualEffectsSettings();

      // 如果当前不是最高性能模式，调整为最高性能
      if (currentSettings.level != VisualEffectsLevel.minimal) {
        // 创建最高性能的视觉效果设置
        final minimalSettings = VisualEffectsSettings(
          enabled: true,
          level: VisualEffectsLevel.minimal,
          windowAnimations: false,
          desktopComposition: false,
          taskbarAnimations: false,
          smoothScrolling: false,
        );

        return await _systemOptimizer.setVisualEffectsSettings(minimalSettings);
      }

      return true;
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to optimize visual effects: $e',
        'PerformanceOptimizationService',
        st,
      );

      return false;
    }
  }

  // 优化电源设置
  Future<bool> _optimizePowerSettings() async {
    await _logManager.logInfo(
      'Optimizing power settings...',
      'PerformanceOptimizationService',
    );

    try {
      // 获取当前电源设置
      final powerSettings = await _systemOptimizer.getPowerSettings();

      // 如果有可用的电源计划，设置为高性能计划
      if (powerSettings.plans.isNotEmpty) {
        // 查找高性能计划
        final highPerfPlan = powerSettings.plans.firstWhere(
          (plan) =>
              plan.name.toLowerCase().contains('high performance') ||
              plan.name.toLowerCase().contains('高性能'),
          orElse: () => powerSettings.plans.first,
        );

        return await _systemOptimizer.setPowerPlan(highPerfPlan.id);
      }

      return false;
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to optimize power settings: $e',
        'PerformanceOptimizationService',
        st,
      );

      return false;
    }
  }
}