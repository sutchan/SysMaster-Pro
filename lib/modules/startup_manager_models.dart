// 启动项管理的分析结果模型（从 startup_manager.dart 抽离）。

/// 启动项影响分析结果。
class StartupImpactAnalysis {
  /// 启动项 ID。
  final String itemId;
  /// 启动项名称。
  final String name;
  /// 预估开机延迟（毫秒）。
  final int estimatedDelayMs;
  /// 建议（keep / consider_disable / disable）。
  final String recommendation;

  StartupImpactAnalysis({
    required this.itemId,
    required this.name,
    required this.estimatedDelayMs,
    required this.recommendation,
  });
}

/// 启动时间统计。
class StartupTimeStats {
  /// 总启动时间。
  final Duration totalStartupTime;
  /// 关键路径时间。
  final Duration criticalPathTime;
  /// 各启动项及其耗时。
  final List<StartupItemTiming> items;
  StartupTimeStats({
    required this.totalStartupTime,
    required this.criticalPathTime,
    required this.items,
  });
}

/// 单条启动项耗时。
class StartupItemTiming {
  /// 启动项 ID。
  final String itemId;
  /// 启动项名称。
  final String name;
  /// 相对开机的时间起点。
  final Duration startTime;
  /// 相对开机的时间终点。
  final Duration endTime;
  /// 耗时。
  final Duration duration;

  StartupItemTiming({
    required this.itemId,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.duration,
  });
}