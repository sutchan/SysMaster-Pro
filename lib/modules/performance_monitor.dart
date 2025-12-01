/// 文件名: performance_monitor.dart
/// 版本: 1.0.8
/// 更新日期: 2025-12-01
/// 作者: Sut
/// 描述: 性能监控模块，用于实时监控系统性能数据

import 'dart:async';
import 'dart:io';
import '../models/performance_data.dart';
import '../modules/log_manager.dart';

/// Performance monitor service class
class PerformanceMonitor {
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

  // Update intervals (in milliseconds)
  static const int _defaultUpdateInterval = 1000;
  int _updateInterval = _defaultUpdateInterval;

  // Update timer
  Timer? _updateTimer;

  // Performance history
  final List<CpuPerformanceData> _cpuHistory = [];
  final List<MemoryPerformanceData> _memoryHistory = [];
  final List<DiskPerformanceData> _diskHistory = [];
  final List<NetworkPerformanceData> _networkHistory = [];

  // Maximum history length
  static const int _maxHistoryLength = 1000;

  /// Initialize the performance monitor
  Future<void> initialize({int updateInterval = _defaultUpdateInterval}) async {
    await _logManager.logInfo(
        'Initializing performance monitor...', 'PerformanceMonitor');

    _updateInterval = updateInterval;

    // Start monitoring
    _startMonitoring();

    await _logManager.logInfo(
        'Performance monitor initialized successfully', 'PerformanceMonitor');
  }

  /// Start monitoring performance
  void _startMonitoring() {
    if (_updateTimer != null) {
      _updateTimer?.cancel();
    }

    _updateTimer =
        Timer.periodic(Duration(milliseconds: _updateInterval), (timer) {
      _updatePerformanceData();
    });

    // Initial update
    _updatePerformanceData();
  }

  /// Update performance data
  Future<void> _updatePerformanceData() async {
    try {
      // Update CPU data
      final cpuData = await _getCpuData();
      _cpuDataStream.add(cpuData);
      _cpuHistory.add(cpuData);
      _trimHistory(_cpuHistory);

      // Update memory data
      final memoryData = await _getMemoryData();
      _memoryDataStream.add(memoryData);
      _memoryHistory.add(memoryData);
      _trimHistory(_memoryHistory);

      // Update disk data
      final diskData = await _getDiskData();
      _diskDataStream.add(diskData);
      _diskHistory.add(diskData);
      _trimHistory(_diskHistory);

      // Update network data
      final networkData = await _getNetworkData();
      _networkDataStream.add(networkData);
      _networkHistory.add(networkData);
      _trimHistory(_networkHistory);
    } catch (e) {
      await _logManager.logError(
          'Failed to update performance data: $e', 'PerformanceMonitor');
    }
  }

  /// Trim history to maximum length
  void _trimHistory<T>(List<T> history) {
    if (history.length > _maxHistoryLength) {
      history.removeRange(0, history.length - _maxHistoryLength);
    }
  }

  /// Get CPU performance data
  Future<CpuPerformanceData> _getCpuData() async {
    try {
      // Use Windows Management Instrumentation (WMI) to get CPU usage
      final result = await Process.run(
        'wmic',
        ['cpu', 'get', 'LoadPercentage', '/format:list'],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final loadPercentage =
            double.tryParse(output.split('=')[1].trim()) ?? 0.0;

        return CpuPerformanceData(
          usage: loadPercentage,
          coreUsages: [],
          frequency: 0,
          temperature: 0,
          startTime: DateTime.now(),
          timestamp: DateTime.now(),
        );
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get CPU data: $e', 'PerformanceMonitor');
    }

    // Return default values on error
    return CpuPerformanceData(
      usage: 0,
      coreUsages: [],
      frequency: 0,
      temperature: 0,
      startTime: DateTime.now(),
      timestamp: DateTime.now(),
    );
  }

  /// Get memory performance data
  Future<MemoryPerformanceData> _getMemoryData() async {
    try {
      // Use Windows Management Instrumentation (WMI) to get memory stats
      final result = await Process.run(
        'wmic',
        [
          'OS',
          'get',
          'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',
          '/format:list'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');

        final Map<String, String> stats = {};
        for (final line in lines) {
          final parts = line.split('=');
          if (parts.length == 2) {
            stats[parts[0].trim()] = parts[1].trim();
          }
        }

        // Convert to bytes (WMI returns KB)
        final totalPhysical =
            int.parse(stats['TotalVisibleMemorySize'] ?? '0') * 1024;
        final availablePhysical =
            int.parse(stats['FreePhysicalMemory'] ?? '0') * 1024;
        final usedPhysical = totalPhysical - availablePhysical;

        final totalVirtual =
            int.parse(stats['TotalVirtualMemorySize'] ?? '0') * 1024;
        final availableVirtual =
            int.parse(stats['FreeVirtualMemory'] ?? '0') * 1024;
        final usedVirtual = totalVirtual - availableVirtual;

        // Calculate usage percentage
        final usage =
            totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;

        return MemoryPerformanceData(
          totalPhysical: totalPhysical,
          usedPhysical: usedPhysical,
          availablePhysical: availablePhysical,
          totalVirtual: totalVirtual,
          usedVirtual: usedVirtual,
          availableVirtual: availableVirtual,
          usage: usage,
          timestamp: DateTime.now(),
        );
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get memory data: $e', 'PerformanceMonitor');
    }

    // Return default values on error
    return MemoryPerformanceData(
      totalPhysical: 0,
      usedPhysical: 0,
      availablePhysical: 0,
      totalVirtual: 0,
      usedVirtual: 0,
      availableVirtual: 0,
      usage: 0,
      timestamp: DateTime.now(),
    );
  }

  /// Get disk performance data
  Future<DiskPerformanceData> _getDiskData() async {
    try {
      // Use Windows Management Instrumentation (WMI) to get disk stats
      final result = await Process.run(
        'wmic',
        ['diskdrive', 'get', 'DeviceID,Size,FreeSpace', '/format:list'],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // This is a simplified implementation
        // In a real application, you would parse the output and return detailed disk data
        return DiskPerformanceData(
          driveLetter: 'C:',
          readSpeed: 0,
          writeSpeed: 0,
          iops: 0,
          utilization: 0,
          timestamp: DateTime.now(),
        );
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get disk data: $e', 'PerformanceMonitor');
    }

    // Return default values on error
    return DiskPerformanceData(
      driveLetter: 'C:',
      readSpeed: 0,
      writeSpeed: 0,
      iops: 0,
      utilization: 0,
      timestamp: DateTime.now(),
    );
  }

  /// Get network performance data
  Future<NetworkPerformanceData> _getNetworkData() async {
    try {
      // Use Windows Management Instrumentation (WMI) to get network stats
      final result = await Process.run(
        'wmic',
        ['nic', 'get', 'Name,Speed', '/format:list'],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // This is a simplified implementation
        // In a real application, you would parse the output and return detailed network data
        return NetworkPerformanceData(
          interfaceName: 'Ethernet',
          downloadSpeed: 0,
          uploadSpeed: 0,
          utilization: 0,
          timestamp: DateTime.now(),
        );
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get network data: $e', 'PerformanceMonitor');
    }

    // Return default values on error
    return NetworkPerformanceData(
      interfaceName: 'Ethernet',
      downloadSpeed: 0,
      uploadSpeed: 0,
      utilization: 0,
      timestamp: DateTime.now(),
    );
  }

  /// Get CPU data stream
  Stream<CpuPerformanceData> get cpuDataStream => _cpuDataStream.stream;

  /// Get memory data stream
  Stream<MemoryPerformanceData> get memoryDataStream =>
      _memoryDataStream.stream;

  /// Get disk data stream
  Stream<DiskPerformanceData> get diskDataStream => _diskDataStream.stream;

  /// Get network data stream
  Stream<NetworkPerformanceData> get networkDataStream =>
      _networkDataStream.stream;

  /// Get CPU history
  List<CpuPerformanceData> getCpuHistory() {
    return List.from(_cpuHistory);
  }

  /// Get memory history
  List<MemoryPerformanceData> getMemoryHistory() {
    return List.from(_memoryHistory);
  }

  /// Get disk history
  List<DiskPerformanceData> getDiskHistory() {
    return List.from(_diskHistory);
  }

  /// Get network history
  List<NetworkPerformanceData> getNetworkHistory() {
    return List.from(_networkHistory);
  }

  /// Clear performance history
  Future<void> clearHistory() async {
    _cpuHistory.clear();
    _memoryHistory.clear();
    _diskHistory.clear();
    _networkHistory.clear();

    await _logManager.logInfo(
        'Performance history cleared', 'PerformanceMonitor');
  }

  /// Set update interval
  Future<void> setUpdateInterval(int milliseconds) async {
    _updateInterval = milliseconds;
    _startMonitoring();

    await _logManager.logInfo(
        'Update interval set to $milliseconds ms', 'PerformanceMonitor');
  }

  /// Stop monitoring
  Future<void> stopMonitoring() async {
    _updateTimer?.cancel();
    _updateTimer = null;

    await _logManager.logInfo('Monitoring stopped', 'PerformanceMonitor');
  }

  /// Start monitoring
  Future<void> startMonitoring() async {
    _startMonitoring();
    await _logManager.logInfo('Monitoring started', 'PerformanceMonitor');
  }

  /// Close the performance monitor
  Future<void> close() async {
    await _logManager.logInfo(
        'Closing performance monitor...', 'PerformanceMonitor');

    // Stop monitoring
    _updateTimer?.cancel();

    // Close streams
    await _cpuDataStream.close();
    await _memoryDataStream.close();
    await _diskDataStream.close();
    await _networkDataStream.close();

    await _logManager.logInfo(
        'Performance monitor closed successfully', 'PerformanceMonitor');
  }
}
