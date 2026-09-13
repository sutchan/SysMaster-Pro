// part of performance_optimization_service.dart —— 性能统计采集 mixin。
part of 'performance_optimization_service.dart';

/// 性能统计采集混入（CPU/内存/磁盘/网络）。
mixin PerformanceOptimizationStatsMixin on PerformanceOptimizationServiceBase {
  // 获取当前性能统计
  Future<PerformanceStatistics> getPerformanceStatistics() async {
    await _logManager.logInfo(
      'Getting performance statistics...',
      'PerformanceOptimizationService',
    );

    try {
      // 1. 获取CPU使用情况
      double cpuUsage = await _getCpuUsage();

      // 2. 获取内存使用情况
      PerfMemoryUsage memoryUsage = await _getMemoryUsage();

      // 3. 获取磁盘使用情况
      double diskUsage = await _getDiskUsage();

      // 4. 获取网络速度
      OptimizationNetworkSpeed networkSpeed = await _getNetworkSpeed();

      return PerformanceStatistics(
        cpuUsage: cpuUsage,
        memoryUsage: memoryUsage,
        diskUsage: diskUsage,
        networkSpeed: networkSpeed,
        timestamp: DateTime.now(),
      );
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to get performance statistics: $e',
        'PerformanceOptimizationService',
        st,
      );

      // 返回默认值
      return PerformanceStatistics(
        cpuUsage: 0.0,
        memoryUsage: PerfMemoryUsage(total: 0, used: 0, available: 0),
        diskUsage: 0.0,
        networkSpeed: OptimizationNetworkSpeed(upload: 0, download: 0),
        timestamp: DateTime.now(),
      );
    }
  }

  // 获取网络速度
  Future<OptimizationNetworkSpeed> _getNetworkSpeed() async {
    try {
      // 简化实现，实际应用中需要更复杂的网络速度测试
      return OptimizationNetworkSpeed(upload: 0, download: 0);
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to get network speed: $e',
        'PerformanceOptimizationService',
        st,
      );

      return OptimizationNetworkSpeed(upload: 0, download: 0);
    }
  }
}