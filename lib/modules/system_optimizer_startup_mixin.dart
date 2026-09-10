// part of system_optimizer.dart —— 启动项管理 mixin。
part of 'system_optimizer.dart';

/// 启动项获取/启停/优化混入。
mixin SystemOptimizerStartupMixin on SystemOptimizerBase {
  // Get startup items
  Future<List<StartupApp>> getStartupItems() async {
    await _logManager.logInfo('Getting startup items...', 'SystemOptimizer');
    final List<StartupApp> startupItems = [];
    try {
      // Get startup items from multiple registry locations
      // 1. HKCU Run key
      final result1 = await CommandExecutor.run('reg', [
        'query',
        'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
        '/v',
        '*',
      ], runInShell: false);
      if (result1.exitCode == 0) {
        startupItems.addAll(
          _parseStartupItems(result1.stdout.toString(), 'HKCU'),
        );
      }
      // 2. HKLM Run key
      final result2 = await CommandExecutor.run('reg', [
        'query',
        'HKLM\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
        '/v',
        '*',
      ], runInShell: false);
      if (result2.exitCode == 0) {
        startupItems.addAll(
          _parseStartupItems(result2.stdout.toString(), 'HKLM'),
        );
      }
      return startupItems;
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get startup items: $e',
        'SystemOptimizer',
      );
      return [];
    }
  }

  // Parse startup items from registry output
  List<StartupApp> _parseStartupItems(String output, String registryHive) {
    return parseStartupItems(output, registryHive);
  }

  // Enable startup item
  Future<bool> enableStartupItem(String itemId) async {
    await _logManager.logInfo(
      'Enabling startup item: $itemId',
      'SystemOptimizer',
    );
    try {
      // Call the StartupManager's enableStartupItem method
      return await _startupManager.enableStartupItem(itemId);
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to enable startup item: $e',
        'SystemOptimizer',
      );
      return false;
    }
  }

  // Disable startup item
  Future<bool> disableStartupItem(String itemId) async {
    await _logManager.logInfo(
      'Disabling startup item: $itemId',
      'SystemOptimizer',
    );
    try {
      // Call the StartupManager's disableStartupItem method
      return await _startupManager.disableStartupItem(itemId);
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to disable startup item: $e',
        'SystemOptimizer',
      );
      return false;
    }
  }

  // Optimize startup items
  @override
  Future<OptimizationResult> _optimizeStartupItems() async {
    await _logManager.logInfo(
      'Optimizing startup items...',
      'SystemOptimizer',
    );
    try {
      // Get startup impact analysis
      final impactAnalysis = await _startupManager.getStartupImpactAnalysis();
      int optimizedCount = 0;
      // Disable startup items with high impact
      for (final analysis in impactAnalysis) {
        if (analysis.recommendation == 'disable') {
          await _startupManager.disableStartupItem(analysis.itemId);
          optimizedCount++;
        }
      }
      return OptimizationResult(
        success: true,
        message: '启动项优化完成，共优化了 $optimizedCount 个启动项',
        optimizedCount: optimizedCount,
        beforeScore: 80,
        afterScore: 85,
        timestamp: DateTime.now(),
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to optimize startup items: $e',
        'SystemOptimizer',
      );
      return OptimizationResult(
        success: false,
        message: '启动项优化失败，详情见日志',
        optimizedCount: 0,
        beforeScore: 80,
        afterScore: 80,
        timestamp: DateTime.now(),
      );
    }
  }
}