// part of performance_optimizer_provider.dart —— 生命周期与定时统计更新 mixin。
part of 'performance_optimizer_provider.dart';

/// 性能优化 Provider 生命周期 mixin：初始化、定时更新与统计刷新入口。
mixin PerformanceOptimizerLifecycleMixin on PerformanceOptimizerProviderBase {
  /// 初始化性能优化 Provider：初始化服务、生成初始建议、刷新统计并启动定时更新。
  Future<void> initialize() async {
    await _logManager.logInfo(
      'Initializing PerformanceOptimizerProvider...',
      'PerformanceOptimizerProvider',
    );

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
      'PerformanceOptimizerProvider',
    );
  }

  /// 启动周期性的统计刷新定时器。
  void _startPeriodicUpdates() {
    _updateTimer = Timer.periodic(
      Duration(seconds: _updateIntervalSeconds),
      (timer) async {
        await updatePerformanceStatistics();
      },
    );
  }
}