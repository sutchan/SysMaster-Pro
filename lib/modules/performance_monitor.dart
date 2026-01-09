// 鎬ц兘鐩戞帶妯″潡
// 鏂囦欢鐗堟湰: 1.0.15
// 鏇存柊鏃ユ湡: 2026-01-05
// 浣滆€? Sut
// 鍔熻兘: 瀹炴椂鐩戞帶绯荤粺鎬ц兘鏁版嵁锛屼慨澶嶄簡CPU浣跨敤鐜囩洃鎺т笉鍑嗙‘鐨勯棶棰橈紝鏀硅繘浜咰PU浣跨敤鐜囬噰鏍风畻娉?
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/performance_data.dart';
import '../modules/log_manager.dart';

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
    } catch (e) {
      await _logManager.logError(
          'Failed to update performance data: $e', 'PerformanceMonitor');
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

    // 鏀硅繘鏂规硶1锛氫娇鐢≒owerShell鑾峰彇CPU浣跨敤鐜囧拰姣忎釜鏍稿績鐨勪娇鐢ㄧ巼锛屼娇鐢ㄦ洿鐭殑閲囨牱闂撮殧
    try {
      // 棣栧厛鑾峰彇CPU鏍稿績鏁帮紝鐢ㄤ簬鍚庣画璁＄畻
      final coreResult = await Process.run(
        'powershell',
        [
          '-Command',
          'Get-WmiObject -Class Win32_Processor | Select-Object -ExpandProperty NumberOfLogicalProcessors'
        ],
        runInShell: true,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );

      if (coreResult.exitCode == 0) {
        final coreOutput = coreResult.stdout.toString().trim();
        coreCount = int.tryParse(coreOutput) ?? 0;
      }

      // 浣跨敤鏇村彲闈犵殑鏂瑰紡鑾峰彇CPU浣跨敤鐜囷紝閲囨牱闂撮殧璁句负0.5绉掞紝鑾峰彇2涓牱鏈?
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          '\$samples = Get-Counter -Counter "\Processor(_Total)\% Processor Time" -SampleInterval 0.5 -MaxSamples 2; \$samples.CounterSamples | Select-Object -ExpandProperty CookedValue | Measure-Object -Average | Select-Object -ExpandProperty Average'
        ],
        runInShell: true,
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

      // 鍚屾椂鑾峰彇姣忎釜鏍稿績鐨勪娇鐢ㄧ巼
      if (coreCount > 0) {
        final coresResult = await Process.run(
          'powershell',
          [
            '-Command',
            'Get-Counter -Counter "\Processor(*)\% Processor Time" -SampleInterval 0.5 -MaxSamples 2 | Where-Object { \$_.CounterSamples.Path -notlike "*_Total*" } | ForEach-Object { \$_.CounterSamples | Select-Object -ExpandProperty CookedValue } | Measure-Object -Average | Select-Object -ExpandProperty Average'
          ],
          runInShell: true,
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
    } catch (e) {
      await _logManager.logError(
          'Failed to get CPU data using PowerShell: $e', 'PerformanceMonitor');

      // 鏂规硶2锛氫娇鐢╳mic鑾峰彇CPU浣跨敤鐜囷紙澶囬€夋柟妗堬級
      try {
        final result = await Process.run(
          'wmic',
          ['cpu', 'get', 'LoadPercentage', '/Format:Value'],
          runInShell: true,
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
      } catch (wmicError) {
        await _logManager.logError(
            'Failed to get CPU data using WMI: $wmicError',
            'PerformanceMonitor');

        // 鏂规硶3锛氫娇鐢╰ypeperf鑾峰彇CPU浣跨敤鐜囷紙鏈€鍚庡閫夛級
        try {
          final result = await Process.run(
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
            runInShell: true,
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
            // 璁＄畻骞冲潎鍊?
            if (values.isNotEmpty) {
              usage = values.reduce((a, b) => a + b) / values.length;
            }
          }
        } catch (typeperfError) {
          await _logManager.logError(
              'Failed to get CPU data using typeperf: $typeperfError',
              'PerformanceMonitor');
        }
      }
    }

    // 鑾峰彇CPU棰戠巼
    try {
      final freqResult = await Process.run(
        'wmic',
        ['cpu', 'get', 'CurrentClockSpeed,MaxClockSpeed', '/format:list'],
        runInShell: true,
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
    } catch (e) {
      await _logManager.logError(
          'Failed to get CPU frequency: $e', 'PerformanceMonitor');
    }

    // 鑾峰彇CPU娓╁害锛堝鏋滃彲鐢級
    try {
      final tempResult = await Process.run(
        'wmic',
        [
          'path',
          'Win32_TemperatureProbe',
          'get',
          'CurrentReading',
          '/format:list'
        ],
        runInShell: true,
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
      // 蹇界暐娓╁害鑾峰彇閿欒锛屽洜涓轰笉鏄墍鏈夌郴缁熼兘鏀寔
    }

    // 纭繚浣跨敤鐜囧湪鍚堢悊鑼冨洿鍐咃紙0-100%锛?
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

  // Get disk performance data
  Future<DiskPerformanceData> _getDiskData() async {
    try {
      // Use typeperf to get disk performance counters
      final result = await Process.run(
        'typeperf',
        [
          '-sc',
          '1',
          r'"\PhysicalDisk(_Total)\% Disk Time"',
          r'"\PhysicalDisk(_Total)\Disk Reads/sec"',
          r'"\PhysicalDisk(_Total)\Disk Writes/sec"'
        ],
        runInShell: true,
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

  // Get GPU performance data
  Future<GpuPerformanceData> _getGpuData() async {
    try {
      // 鑾峰彇GPU浣跨敤鐜囷紝鐩墠Windows娌℃湁鐩存帴鐨勫懡浠ゅ彲浠ヨ幏鍙栵紝浣跨敤妯℃嫙鏁版嵁
      // 瀹為檯椤圭洰涓彲浠ヤ娇鐢ㄦ洿澶嶆潅鐨勬柟娉曡幏鍙朑PU浣跨敤鐜?
      double usage = 0.0;
      double temperature = 0.0;
      int frequency = 0;
      int totalMemory = 0;
      int usedMemory = 0;
      int availableMemory = 0;

      // 灏濊瘯浣跨敤PowerShell鑾峰彇GPU鍩烘湰淇℃伅
      try {
        final result = await Process.run(
          'powershell',
          [
            '-Command',
            'Get-WmiObject -Class Win32_VideoController | Select-Object -First 1 | Format-List AdapterRAM, CurrentRefreshRate'
          ],
          runInShell: true,
          stdoutEncoding: utf8,
          stderrEncoding: utf8,
        );

        if (result.exitCode == 0) {
          final output = result.stdout.toString().trim();
          // 瑙ｆ瀽鎬绘樉瀛樺ぇ灏?
          final ramMatch = RegExp(r'AdapterRAM\s*:\s*(\d+)').firstMatch(output);
          if (ramMatch != null) {
            totalMemory = int.tryParse(ramMatch.group(1) ?? '0') ?? 0;
            // 妯℃嫙浣跨敤鎯呭喌锛?0%浣跨敤鐜囷級
            usedMemory = totalMemory ~/ 2;
            availableMemory = totalMemory - usedMemory;
          }
        }
      } catch (e) {
        await _logManager.logError(
            'Failed to get GPU data using PowerShell: $e',
            'PerformanceMonitor');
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
    } catch (e) {
      await _logManager.logError(
          'Failed to get GPU data: $e', 'PerformanceMonitor');
      // 杩斿洖榛樿鍊?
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
      final result = await Process.run(
        'typeperf',
        [
          '-sc',
          '1',
          r'"\Network Interface(*)\Bytes Received/sec"',
          r'"\Network Interface(*)\Bytes Sent/sec"'
        ],
        runInShell: true,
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

