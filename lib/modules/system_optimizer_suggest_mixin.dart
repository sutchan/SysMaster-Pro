// part of system_optimizer.dart —— 优化建议与综合执行 mixin。
part of 'system_optimizer.dart';

/// 优化建议获取/应用混入（含内存清理与系统垃圾清理）。
mixin SystemOptimizerSuggestMixin on SystemOptimizerBase {
  // 获取优化建议
  Future<List<OptimizationSuggestion>> getOptimizationSuggestions() async {
    await _logManager.logInfo('获取优化建议...', 'SystemOptimizer');
    try {
      // This is a simplified implementation
      // In a real application, you would analyze system settings and provide actual suggestions
      return [
        OptimizationSuggestion(
          id: '1',
          title: '优化启动项',
          description: '禁用不需要的启动项可以加速系统启动速度',
          impactLevel: 3,
          isApplied: false,
          category: 'startup',
        ),
        OptimizationSuggestion(
          id: '2',
          title: '调整视觉效果',
          description: '降低视觉效果可以提升系统性能',
          impactLevel: 2,
          isApplied: false,
          category: 'visual',
        ),
      ];
    } on Object catch (e) {
      await _logManager.logError('获取优化建议失败: $e', 'SystemOptimizer');
      // Return empty list on error
      return [];
    }
  }

  // Apply optimization suggestion
  Future<OptimizationResult> applyOptimizationSuggestion(
    String suggestionId,
  ) async {
    await _logManager.logInfo(
      'Applying optimization suggestion: $suggestionId',
      'SystemOptimizer',
    );
    try {
      // Get all suggestions first
      final suggestions = await getOptimizationSuggestions();
      final suggestion = suggestions.firstWhere(
        (s) => s.id == suggestionId,
        orElse: () => throw CustomError(
          type: ErrorType.dataParsing,
          message: '优化建议未找到',
          location: 'SystemOptimizer.getOptimizationSuggestion',
          solution: '请检查建议ID是否正确',
        ),
      );
      // Apply specific optimization based on suggestion category
      switch (suggestion.category) {
        case 'startup':
          // Optimize startup items
          return await _optimizeStartupItems();
        case 'memory':
          // Clean memory
          return await _cleanMemory();
        case 'system':
          // Clean system junk
          return await _cleanSystemJunk();
        case 'visual':
          // Adjust visual effects
          return await _adjustVisualEffects();
        default:
          // Default optimization
          return await _optimizeStartupItems();
      }
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to apply optimization suggestion: $e',
        'SystemOptimizer',
      );
      return OptimizationResult(
        success: false,
        message: '优化应用失败，详情见日志',
        optimizedCount: 0,
        beforeScore: 80,
        afterScore: 80,
        timestamp: DateTime.now(),
      );
    }
  }

  // Apply all optimization suggestions
  Future<List<OptimizationResult>> applyAllOptimizationSuggestions() async {
    await _logManager.logInfo(
      'Applying all optimization suggestions...',
      'SystemOptimizer',
    );
    final results = <OptimizationResult>[];
    // Apply all optimization types
    results.add(await _optimizeStartupItems());
    results.add(await _cleanMemory());
    results.add(await _cleanSystemJunk());
    results.add(await _adjustVisualEffects());
    await _logManager.logInfo(
      'Applied ${results.length} optimization suggestions',
      'SystemOptimizer',
    );
    return results;
  }

  // Clean memory
  Future<OptimizationResult> _cleanMemory() async {
    await _logManager.logInfo('Cleaning memory...', 'SystemOptimizer');
    try {
      // Clean memory with medium level
      final result = await _memoryCleaner.cleanupMemory(CleanupLevel.medium);
      return OptimizationResult(
        success: result.success,
        message:
            '内存清理完成，释放了 ${result.freedMemory ~/ (1024 * 1024)} MB 内存',
        optimizedCount: result.success ? 1 : 0,
        beforeScore: 80,
        afterScore: 85,
        timestamp: DateTime.now(),
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to clean memory: $e',
        'SystemOptimizer',
      );
      return OptimizationResult(
        success: false,
        message: '内存清理失败，详情见日志',
        optimizedCount: 0,
        beforeScore: 80,
        afterScore: 80,
        timestamp: DateTime.now(),
      );
    }
  }

  // Clean system junk files
  Future<OptimizationResult> _cleanSystemJunk() async {
    await _logManager.logInfo('Cleaning system junk...', 'SystemOptimizer');
    try {
      // 扫描并清理临时文件、缓存、日志与浏览器缓存（四类垃圾）
      final files = await _systemCleaner.scanJunkFiles(const [
        JunkType.temporaryFiles,
        JunkType.cacheFiles,
        JunkType.logFiles,
        JunkType.browserCache,
      ]);
      final result = await _systemCleaner.cleanJunkFiles(files);

      return OptimizationResult(
        success: true,
        message:
            '系统清理完成，共清理 ${result.successCount} 个文件，释放 ${result.freedSpace ~/ (1024 * 1024)} MB 空间',
        optimizedCount: result.successCount,
        beforeScore: 80,
        afterScore: 85,
        timestamp: DateTime.now(),
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to clean system junk: $e',
        'SystemOptimizer',
      );
      return OptimizationResult(
        success: false,
        message: '系统清理失败，详情见日志',
        optimizedCount: 0,
        beforeScore: 80,
        afterScore: 80,
        timestamp: DateTime.now(),
      );
    }
  }
}