// lib/modules/performance_monitor.dart v1.4.2
import 'dart:async';
import 'dart:convert';
import '../models/performance_data.dart';
import '../modules/log_manager.dart';
import '../utils/command_executor.dart';

// Performance monitor service class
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
  final StreamController<GpuPerformanceData> _gpuDataStream =
      StreamController<GpuPerformanceData>.broadcast();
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
  final List<GpuPerformanceData> _gpuHistory = [];
  // Maximum history length
  static const int _maxHistoryLength = 1000;
  // Initialize the performance monitor
  Future<void> initialize({int updateInterval = _defaultUpdateInterval}) async {
    await _logManager.logInfo(
        'Initializing performance monitor...', 'PerformanceMonitor');
    _updateInterval = updateInterval;
    // Start monitoring
    _startMonitoring();
    await _logManager.logInfo(
        'Performance monitor initialized successfully', 'PerformanceMonitor');
  }

  // Start monitoring performance
  void _startMonitoring() {
    if (_updateTimer != null) {
      _updateTimer!.cancel();
    }
    _updateTimer =
        Timer.periodic(Duration(milliseconds: _updateInterval), (timer) {
      _updatePerformanceData();
    });
    // Initial update
    _updatePerformanceData();
  }

  // Update performance data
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
      // Update GPU data
      final gpuData = await _getGpuData();
      _gpuDataStream.add(gpuData);
      _gpuHistory.add(gpuData);
      _trimHistory(_gpuHistory);
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to update performance data: $e', 'PerformanceMonitor',
          stackTrace);
    }
  }

  // Trim history to maximum length
  void _trimHistory<T>(List<T> history) {
    if (history.length > _maxHistoryLength) {
      history.removeRange(0, history.length - _maxHistoryLength);
    }
  }

  // Get CPU performance data
  Future<CpuPerformanceData> _getCpuData() async {
    double usage = 0.0;
    List<double> coreUsages = [];
    double frequency = 0.0;
    double temperature = 0.0;
    int coreCount = 0;

    // 改进方法1：使用PowerShell获取CPU使用率和每个核心的使用率，使用更短的采样间隔
    try {
      // 首先获取CPU核心数，用于后续计算
      final coreResult = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          'Get-WmiObject -Class Win32_Processor | Select-Object -ExpandProperty NumberOfLogicalProcessors'
        ],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );

      if (coreResult.exitCode == 0) {
        final coreOutput = coreResult.stdout.toString().trim();
        coreCount = int.tryParse(coreOutput) ?? 0;
      }

      // 使用更可靠的方法获取CPU使用率，采样间隔设置为0.5秒，获取2个样本
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          '\$samples = Get-Counter -Counter "Processor(_Total)% Processor Time" -SampleInterval 0.5 -MaxSamples 2; \$samples.CounterSamples | Select-Object -ExpandProperty CookedValue | Measure-Object -Average | Select-Object -ExpandProperty Average'
        ],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString().trim();
        final usageValue = double.tryParse(output);
        if (usageValue != null) {
          usage = usageValue;
        }
      }

      // 同时获取每个核心的使用率
      if (coreCount > 0) {
        final coresResult = await CommandExecutor.run(
          'powershell',
          [
            '-Command',
            'Get-Counter -Counter "Processor(*)% Processor Time" -SampleInterval 0.5 -MaxSamples 2 | Where-Object { \$_.CounterSamples.Path -notlike "*_Total*" } | ForEach-Object { \$_.CounterSamples | Select-Object -ExpandProperty CookedValue } | Measure-Object -Average | Select-Object -ExpandProperty Average'
          ],
          runInShell: false,
          stdoutEncoding: utf8,
          stderrEncoding: utf8,
        );

        if (coresResult.exitCode == 0) {
          final coresOutput = coresResult.stdout.toString().trim();
          final lines = coresOutput.split('\n');
          for (final line in lines) {
            final coreUsage = double.tryParse(line.trim());
            if (coreUsage != null) {
              coreUsages.add(coreUsage);
            }
          }
        }
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get CPU data using PowerShell: $e', 'PerformanceMonitor',
          stackTrace);

      // 方法2：使用wmic获取CPU使用率（备选方案）
      try {
        final result = await CommandExecutor.run(
          'wmic',
          ['cpu', 'get', 'LoadPercentage', '/Format:Value'],
          runInShell: false,
          stdoutEncoding: utf8,
          stderrEncoding: utf8,
        );

        if (result.exitCode == 0) {
          final output = result.stdout.toString().trim();
          final match = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
          if (match != null) {
            usage = double.tryParse(match.group(1) ?? '0') ?? 0.0;
          }
        }
      } catch (wmicError, stackTrace) {
        await _logManager.logError(
            'Failed to get CPU data using WMI: $wmicError',
            'PerformanceMonitor', stackTrace);

        // 方法3：使用typeperf获取CPU使用率（最后选择）
        try {
          final result = await CommandExecutor.run(
            'typeperf',
            [
              '-sc',
              '2',
              '-si',
              '0.5',
              r'"\Processor(_Total)\% Processor Time"',
              '-f',
              'CSV'
            ],
            runInShell: false,
            stdoutEncoding: utf8,
            stderrEncoding: utf8,
          );

          if (result.exitCode == 0) {
            final output = result.stdout.toString();
            final lines = output.split('\n');
            List<double> values = [];
            for (int i = 2; i < lines.length; i++) {
              final dataLine = lines[i].trim();
              if (dataLine.isNotEmpty) {
                final parts = dataLine.split(',');
                if (parts.length > 1) {
                  final usageStr = parts[1].replaceAll('"', '');
                  final usageValue = double.tryParse(usageStr);
                  if (usageValue != null) {
                    values.add(usageValue);
                  }
                }
              }
            }
            // 计算平均值
            if (values.isNotEmpty) {
              usage = values.reduce((a, b) => a + b) / values.length;
            }
          }
        } catch (typeperfError, stackTrace) {
          await _logManager.logError(
              'Failed to get CPU data using typeperf: $typeperfError',
              'PerformanceMonitor', stackTrace);
        }
      }
    }

    // 获取CPU频率
    try {
      final freqResult = await CommandExecutor.run(
        'wmic',
        ['cpu', 'get', 'CurrentClockSpeed,MaxClockSpeed', '/format:list'],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );

      if (freqResult.exitCode == 0) {
        final output = freqResult.stdout.toString();
        final currentFreqMatch =
            RegExp(r'CurrentClockSpeed=(\d+)').firstMatch(output);
        if (currentFreqMatch != null) {
          frequency = double.tryParse(currentFreqMatch.group(1) ?? '0') ?? 0.0;
        }
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get CPU frequency: $e', 'PerformanceMonitor',
          stackTrace);
    }

    // 获取CPU温度（如果可用）
    try {
      final tempResult = await CommandExecutor.run(
        'wmic',
        [
          'path',
          'Win32_TemperatureProbe',
          'get',
          'CurrentReading',
          '/format:list'
        ],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );

      if (tempResult.exitCode == 0) {
        final output = tempResult.stdout.toString();
        final tempMatch = RegExp(r'CurrentReading=(\d+)').firstMatch(output);
        if (tempMatch != null) {
          // Convert from tenths of degrees Celsius to degrees Celsius
          temperature =
              (double.tryParse(tempMatch.group(1) ?? '0') ?? 0.0) / 10.0;
        }
      }
    } catch (e) {
      // 忽略温度获取错误，因为不是所有系统都支持
    }

    // 确保使用率在合理范围内（0-100%）
    usage = usage.clamp(0.0, 100.0);

    return CpuPerformanceData(
      usage: usage,
      coreUsages: coreUsages,
      frequency: frequency.toInt(),
      temperature: temperature,
      startTime: DateTime.now(),
      timestamp: DateTime.now(),
    );
  }

  // Get memory performance data
  Future<MemoryPerformanceData> _getMemoryData() async {
    try {
      // Use Windows Management Instrumentation (WMI) to get memory stats
      final result = await CommandExecutor.run(
        'wmic',
        [
          'OS',
          'get',
          'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',
          '/format:list'
        ],
        runInShell: false,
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
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get memory data: $e', 'PerformanceMonitor', stackTrace);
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

  // Get disk performance data
  Future<DiskPerformanceData> _getDiskData() async {
    try {
      // Use typeperf to get disk performance counters
      final result = await CommandExecutor.run(
        'typeperf',
        [
          '-sc',
          '1',
          r'"\PhysicalDisk(_Total)\% Disk Time"',
          r'"\PhysicalDisk(_Total)\Disk Reads/sec"',
          r'"\PhysicalDisk(_Total)\Disk Writes/sec"'
        ],
        runInShell: false,
      );
      double utilization = 0.0;
      double readSpeed = 0.0;
      double writeSpeed = 0.0;
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        if (lines.length > 2) {
          final dataLine = lines[2].trim();
          final parts = dataLine.split(',');
          if (parts.length > 3) {
            // Parse disk time percentage
            final utilizationStr = parts[1].replaceAll('"', '');
            utilization = double.tryParse(utilizationStr) ?? 0.0;
            // Parse reads/sec and writes/sec (convert to bytes/sec using typical sector size of 512 bytes)
            final readsPerSecStr = parts[2].replaceAll('"', '');
            final writesPerSecStr = parts[3].replaceAll('"', '');
            final readsPerSec = double.tryParse(readsPerSecStr) ?? 0.0;
            final writesPerSec = double.tryParse(writesPerSecStr) ?? 0.0;
            // Assuming typical sector size of 512 bytes
            readSpeed = readsPerSec * 512;
            writeSpeed = writesPerSec * 512;
          }
        }
      }
      return DiskPerformanceData(
        driveLetter: 'C:',
        readSpeed: readSpeed,
        writeSpeed: writeSpeed,
        iops:
            0, // Simplified: IOPS calculation would require more complex parsing
        utilization: utilization,
        timestamp: DateTime.now(),
      );
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get disk data: $e', 'PerformanceMonitor', stackTrace);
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

  // Get GPU performance data
  Future<GpuPerformanceData> _getGpuData() async {
    try {
      // 获取GPU使用率，目前Windows没有直接的命令可以获取，使用模拟数据
      // 实际项目中可以使用更复杂的方法获取GPU使用率
      double usage = 0.0;
      double temperature = 0.0;
      int frequency = 0;
      int totalMemory = 0;
      int usedMemory = 0;
      int availableMemory = 0;

      // 尝试使用PowerShell获取GPU基本信息
      try {
        final result = await CommandExecutor.run(
          'powershell',
          [
            '-Command',
            'Get-WmiObject -Class Win32_VideoController | Select-Object -First 1 | Format-List AdapterRAM, CurrentRefreshRate'
          ],
          runInShell: false,
          stdoutEncoding: utf8,
          stderrEncoding: utf8,
        );

        if (result.exitCode == 0) {
          final output = result.stdout.toString().trim();
          // 解析显存大小
          final ramMatch = RegExp(r'AdapterRAM\s*:\s*(\d+)').firstMatch(output);
          if (ramMatch != null) {
            totalMemory = int.tryParse(ramMatch.group(1) ?? '0') ?? 0;
            // 模拟使用情况（50%使用率）
            usedMemory = totalMemory ~/ 2;
            availableMemory = totalMemory - usedMemory;
          }
        }
      } catch (e, stackTrace) {
        await _logManager.logError(
            'Failed to get GPU data using PowerShell: $e',
            'PerformanceMonitor', stackTrace);
      }

      return GpuPerformanceData(
        usage: usage,
        temperature: temperature,
        frequency: frequency,
        totalMemory: totalMemory,
        usedMemory: usedMemory,
        availableMemory: availableMemory,
        timestamp: DateTime.now(),
      );
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get GPU data: $e', 'PerformanceMonitor', stackTrace);
      // 返回默认值
      return GpuPerformanceData(
        usage: 0.0,
        temperature: 0.0,
        frequency: 0,
        totalMemory: 0,
        usedMemory: 0,
        availableMemory: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  // Get network performance data
  Future<NetworkPerformanceData> _getNetworkData() async {
    try {
      // Use typeperf to get network performance counters
      final result = await CommandExecutor.run(
        'typeperf',
        [
          '-sc',
          '1',
          r'"\Network Interface(*)\Bytes Received/sec"',
          r'"\Network Interface(*)\Bytes Sent/sec"'
        ],
        runInShell: false,
      );
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        // Find the first network interface that has data
        for (int i = 2; i < lines.length; i++) {
          final dataLine = lines[i].trim();
          if (dataLine.isNotEmpty) {
            final parts = dataLine.split(',');
            if (parts.length > 3) {
              // Extract interface name from the first part
              final interfacePart = parts[0].replaceAll('"', '');
              final interfaceName =
                  interfacePart.split('\\')[1].split('(*)')[0];
              // Parse received and sent bytes/sec
              final receivedStr = parts[1].replaceAll('"', '');
              final sentStr = parts[2].replaceAll('"', '');
              final downloadSpeed = double.tryParse(receivedStr) ?? 0.0;
              final uploadSpeed = double.tryParse(sentStr) ?? 0.0;
              // Calculate utilization (simplified)
              double utilization = 0.0;
              return NetworkPerformanceData(
                interfaceName: interfaceName,
                downloadSpeed: downloadSpeed,
                uploadSpeed: uploadSpeed,
                utilization: utilization,
                timestamp: DateTime.now(),
              );
            }
          }
        }
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get network data: $e', 'PerformanceMonitor',
          stackTrace);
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

  // Get CPU data stream
  Stream<CpuPerformanceData> get cpuDataStream => _cpuDataStream.stream;
  // Get memory data stream
  Stream<MemoryPerformanceData> get memoryDataStream =>
      _memoryDataStream.stream;
  // Get disk data stream
  Stream<DiskPerformanceData> get diskDataStream => _diskDataStream.stream;
  // Get network data stream
  Stream<NetworkPerformanceData> get networkDataStream =>
      _networkDataStream.stream;
  // Get GPU data stream
  Stream<GpuPerformanceData> get gpuDataStream => _gpuDataStream.stream;
  // Get CPU history
  List<CpuPerformanceData> getCpuHistory() {
    return List.from(_cpuHistory);
  }

  // Get memory history
  List<MemoryPerformanceData> getMemoryHistory() {
    return List.from(_memoryHistory);
  }

  // Get disk history
  List<DiskPerformanceData> getDiskHistory() {
    return List.from(_diskHistory);
  }

  // Get network history
  List<NetworkPerformanceData> getNetworkHistory() {
    return List.from(_networkHistory);
  }

  // Clear performance history
  Future<void> clearHistory() async {
    _cpuHistory.clear();
    _memoryHistory.clear();
    _diskHistory.clear();
    _networkHistory.clear();
    await _logManager.logInfo(
        'Performance history cleared', 'PerformanceMonitor');
  }

  // Set update interval
  Future<void> setUpdateInterval(int milliseconds) async {
    _updateInterval = milliseconds;
    _startMonitoring();
    await _logManager.logInfo(
        'Update interval set to $milliseconds ms', 'PerformanceMonitor');
  }

  // Stop monitoring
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
        'Closing performance monitor...', 'PerformanceMonitor');
    // Stop monitoring
    _updateTimer?.cancel();
    // Close streams
    await _cpuDataStream.close();
    await _memoryDataStream.close();
    await _diskDataStream.close();
    await _networkDataStream.close();
    await _gpuDataStream.close();
    await _logManager.logInfo(
        'Performance monitor closed successfully', 'PerformanceMonitor');
  }
}
