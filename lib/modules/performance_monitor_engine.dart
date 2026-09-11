// 性能监控·采集引擎组：监控启动/性能数据刷新/历史裁剪。
part of 'performance_monitor.dart';

extension PerformanceMonitorEngine on PerformanceMonitor {
  // Start monitoring performance
  void _startMonitoring() {
    if (_updateTimer != null) {
      _updateTimer!.cancel();
    }
    _updateTimer = Timer.periodic(Duration(milliseconds: _updateInterval), (
      timer,
    ) {
      _updatePerformanceData();
    });
    // Initial update
    _updatePerformanceData();
  }

  // Update performance data
  Future<void> _updatePerformanceData() async {
    // 上一周期未跑完则直接跳过本 tick，杜绝周期叠加
    if (_updating) return;
    _updating = true;
    try {
      // Update CPU data
      final cpuData = await fetchCpuPerformanceData(_logManager.logError);
      _cpuDataStream.add(cpuData);
      _cpuHistory.add(cpuData);
      _trimHistory(_cpuHistory);
      // Update memory data
      final memoryData = await fetchMemoryPerformanceData();
      _memoryDataStream.add(memoryData);
      _memoryHistory.add(memoryData);
      _trimHistory(_memoryHistory);
      // Update disk data
      final diskData = await fetchDiskPerformanceData();
      _diskDataStream.add(diskData);
      _diskHistory.add(diskData);
      _trimHistory(_diskHistory);
      // Update network data
      final networkData = await fetchNetworkPerformanceData(
        _logManager.logError,
      );
      _networkDataStream.add(networkData);
      _networkHistory.add(networkData);
      _trimHistory(_networkHistory);
      // Update GPU data
      final gpuData = await fetchGpuPerformanceData(_logManager.logError);
      _gpuDataStream.add(gpuData);
      _gpuHistory.add(gpuData);
      _trimHistory(_gpuHistory);
    } on Object catch (e) {
      // 避免 logError 自身异常逃逸到 Timer 回调（未捕获异步异常可能引发闪退）
      try {
        await _logManager.logError(
          'Failed to update performance data: $e',
          'PerformanceMonitor',
        );
      } on Object catch (_) {
        // 忽略日志写入失败
      }
    } finally {
      _updating = false;
    }
  }

  // Trim history to maximum length
  void _trimHistory<T>(List<T> history) {
    if (history.length > PerformanceMonitor._maxHistoryLength) {
      history.removeRange(0, history.length - PerformanceMonitor._maxHistoryLength);
    }
  }
}
