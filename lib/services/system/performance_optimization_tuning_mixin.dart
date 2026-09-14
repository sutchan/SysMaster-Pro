// part of performance_optimization_service.dart —— 系统调优 mixin（启动项/视觉/电源）。
part of 'performance_optimization_service.dart';

/// 系统调优混入（启动项、视觉效果、电源计划的具体优化步骤）。
///
/// 从 [PerformanceOptimizationSystemMixin] 抽离，避免单文件超过 200 行；
/// 通过 `on PerformanceOptimizationServiceBase` 访问库级私有 `_logManager` / `_systemOptimizer`。
mixin PerformanceOptimizationTuningMixin on PerformanceOptimizationServiceBase {
  // 优化启动项
  @override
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
  @override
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
  @override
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
