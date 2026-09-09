import 'dart:async';
import 'package:sysmaster_pro/models/performance_data.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/modules/performance_data_fetchers.dart';
import 'package:sysmaster_pro/services/service_ports.dart';

// Performance monitor service class
class PerformanceMonitor implements PerformanceMonitorPort {
  // Singleton pattern implementation
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();
  // Log manager instance
  final LogManager _logManager = LogManager();
  // Performance data streams
  final StreamController<CpuPerformanceData> _cpuDataStream =
      StreamController<CpuPerformanceData>.broadcast();
  final StreamController<MemoryPerformanceData> _memoryDataStream =
      StreamController<MemoryPerformanceData>.broadcast();
  final StreamController<DiskPerformanceData> _diskDataStream =
      StreamController<DiskPerformanceData>.broadcast();
  final StreamController<NetworkPerformanceData> _networkDataStream =
      StreamController<NetworkPerformanceData>.broadcast();
  final StreamController<GpuPerformanceData> _gpuDataStream =
      StreamController<GpuPerformanceData>.broadcast();
  // Update intervals (in milliseconds)
  static const int _defaultUpdateInterval = 1000;
  int _updateInterval = _defaultUpdateInterval;
  // Update timer
  Timer? _updateTimer;
  // 重入锁：防止 Timer 周期叠加（上一周期未完成即启动下一周期，
  // 导致 PowerShell 子进程雪崩，是闪退根因）
  bool _updating = false;
  // Performance history
  final List<CpuPerformanceData> _cpuHistory = [];
  final List<MemoryPerformanceData> _memoryHistory = [];
  final List<DiskPerformanceData> _diskHistory = [];
  final List<NetworkPerformanceData> _networkHistory = [];
  final List<GpuPerformanceData> _gpuHistory = [];
  // Maximum history length
  static const int _maxHistoryLength = 1000;
  // Initialize the performance monitor
  @override
  Future<void> initialize({int updateInterval = _defaultUpdateInterval}) async {
    await _logManager.logInfo(
      'Initializing performance monitor...',
      'PerformanceMonitor',
    );
    _updateInterval = updateInterval;
    // Start monitoring
    _startMonitoring();
    await _logManager.logInfo(
      'Performance monitor initialized successfully',
      'PerformanceMonitor',
    );
  }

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
    if (history.length > _maxHistoryLength) {
      history.removeRange(0, history.length - _maxHistoryLength);
    }
  }

  // Get CPU data stream
  @override
  Stream<CpuPerformanceData> get cpuDataStream => _cpuDataStream.stream;
  // Get memory data stream
  @override
  Stream<MemoryPerformanceData> get memoryDataStream =>
      _memoryDataStream.stream;
  // Get disk data stream
  @override
  Stream<DiskPerformanceData> get diskDataStream => _diskDataStream.stream;
  // Get network data stream
  @override
  Stream<NetworkPerformanceData> get networkDataStream =>
      _networkDataStream.stream;
  // Get GPU data stream
  @override
  Stream<GpuPerformanceData> get gpuDataStream => _gpuDataStream.stream;
  // Get CPU history
  @override
  List<CpuPerformanceData> getCpuHistory() {
    return List.from(_cpuHistory);
  }

  // Get memory history
  @override
  List<MemoryPerformanceData> getMemoryHistory() {
    return List.from(_memoryHistory);
  }

  // Get disk history
  @override
  List<DiskPerformanceData> getDiskHistory() {
    return List.from(_diskHistory);
  }

  // Get network history
  @override
  List<NetworkPerformanceData> getNetworkHistory() {
    return List.from(_networkHistory);
  }

  // Clear performance history
  @override
  Future<void> clearHistory() async {
    _cpuHistory.clear();
    _memoryHistory.clear();
    _diskHistory.clear();
    _networkHistory.clear();
    await _logManager.logInfo(
      'Performance history cleared',
      'PerformanceMonitor',
    );
  }

  // Set update interval
  Future<void> setUpdateInterval(int milliseconds) async {
    _updateInterval = milliseconds;
    _startMonitoring();
    await _logManager.logInfo(
      'Update interval set to $milliseconds ms',
      'PerformanceMonitor',
    );
  }

  // Stop monitoring
  @override
  Future<void> stopMonitoring() async {
    _updateTimer?.cancel();
    _updateTimer = null;
    await _logManager.logInfo('Monitoring stopped', 'PerformanceMonitor');
  }

  // Start monitoring
  Future<void> startMonitoring() async {
    _startMonitoring();
    await _logManager.logInfo('Monitoring started', 'PerformanceMonitor');
  }

  // Close the performance monitor
  Future<void> close() async {
    await _logManager.logInfo(
      'Closing performance monitor...',
      'PerformanceMonitor',
    );
    // Stop monitoring
    _updateTimer?.cancel();
    // Close streams
    await _cpuDataStream.close();
    await _memoryDataStream.close();
    await _diskDataStream.close();
    await _networkDataStream.close();
    await _gpuDataStream.close();
    await _logManager.logInfo(
      'Performance monitor closed successfully',
      'PerformanceMonitor',
    );
  }
}
