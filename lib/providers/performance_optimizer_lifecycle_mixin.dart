// part of performance_optimizer_provider.dart —— 生命周期与定时统计更新 mixin。
part of 'performance_optimizer_provider.dart';

/// 性能优化 Provider 生命周期 mixin：初始化、定时更新与统计刷新入口。
mixin PerformanceOptimizerLifecycleMixin on PerformanceOptimizerProviderBase {
  /// 初始化性能优化 Provider：初始化服务、生成初始建议、刷新统计并启动定时更新。
  ///
  /// 幂等：页面切回会再次触发 initState → initialize()，重复调用会叠加
  /// Timer.periodic（每访问一次页面多一个 5 秒定时器）。已初始化时直接返回。
  Future<void> initialize() async {
    if (_updateTimer != null) {
      await _logManager.logInfo(
        'PerformanceOptimizerProvider already initialized, skip.',
        'PerformanceOptimizerProvider',
      );
      return;
    }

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
  ///
  /// 启动前先取消既有定时器，避免重复调用造成多个定时器叠加泄漏。
  void _startPeriodicUpdates() {
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(
      Duration(seconds: _updateIntervalSeconds),
      (timer) async {
        await updatePerformanceStatistics();
      },
    );
  }
}