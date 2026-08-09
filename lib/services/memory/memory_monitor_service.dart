// lib/services/memory/memory_monitor_service.dart v1.5.0

import 'dart:async';
import 'dart:io';
import '../../models/memory_models.dart';
import '../../utils/command_executor.dart';

/// Memory monitor service
class MemoryMonitorService {
  final StreamController<MemoryUsage> _memoryUsageStreamController =
      StreamController<MemoryUsage>.broadcast();
  Timer? _monitorTimer;

  /// Get memory usage status
  Future<MemoryUsage> getMemoryUsage({bool simulate = false}) async {
    if (simulate) {
      // Return simulated memory usage
      return MemoryUsage(
        totalMemory: 16 * 1024 * 1024 * 1024, // 16GB
        availableMemory: 8 * 1024 * 1024 * 1024, // 8GB
        usedMemory: 8 * 1024 * 1024 * 1024, // 8GB
        cachedMemory: 2 * 1024 * 1024 * 1024, // 2GB
        bufferMemory: 512 * 1024 * 1024, // 512MB
        swapTotal: 4 * 1024 * 1024 * 1024, // 4GB
        swapUsed: 1 * 1024 * 1024 * 1024, // 1GB
        memoryUsagePercent: 50.0,
        swapUsagePercent: 25.0,
      );
    }
    try {
      // Use WMI query to get memory usage
      final result = await CommandExecutor.run(
        'wmic',
        [
          'OS',
          'get',
          'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',
          '/format:list'
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        final stats = <String, String>{};

        for (final line in lines) {
          final parts = line.split('=');
          if (parts.length == 2) {
            stats[parts[0].trim()] = parts[1].trim();
          }
        }

        // Convert to byte units
        final totalPhysical =
            int.parse(stats['TotalVisibleMemorySize'] ?? '0') * 1024;
        final availablePhysical =
            int.parse(stats['FreePhysicalMemory'] ?? '0') * 1024;
        final usedMemory = totalPhysical - availablePhysical;
        final totalVirtual =
            int.parse(stats['TotalVirtualMemorySize'] ?? '0') * 1024;
        final freeVirtual = int.parse(stats['FreeVirtualMemory'] ?? '0') * 1024;
        final usedVirtual = totalVirtual - freeVirtual;

        // Calculate usage percentage
        final memoryUsagePercent =
            totalPhysical > 0 ? (usedMemory / totalPhysical) * 100 : 0.0;
        final swapUsagePercent =
            totalVirtual > 0 ? (usedVirtual / totalVirtual) * 100 : 0.0;

        // Get cached and buffer memory (using systeminfo command)
        final systemInfoResult = await CommandExecutor.run(
          'systeminfo',
          [],
          timeout: Duration(seconds: 10),
          runInShell: false,
        );

        int cachedMemory = 0;
        int bufferMemory = 0;

        if (systemInfoResult.exitCode == 0) {
          final systemInfoOutput = systemInfoResult.stdout.toString();
          // Extract cached memory info
          final cachedMatch =
              RegExp(r'Cached Memory:\s+(\d+) MB').firstMatch(systemInfoOutput);
          if (cachedMatch != null) {
            cachedMemory = int.parse(cachedMatch.group(1) ?? '0') * 1024 * 1024;
          }

          // Buffer memory usually included in cache, simplified here
          bufferMemory = 0;
        }

        return MemoryUsage(
          totalMemory: totalPhysical,
          availableMemory: availablePhysical,
          usedMemory: usedMemory,
          cachedMemory: cachedMemory,
          bufferMemory: bufferMemory,
          swapTotal: totalVirtual,
          swapUsed: usedVirtual,
          memoryUsagePercent: memoryUsagePercent,
          swapUsagePercent: swapUsagePercent,
        );
      }
    } catch (e, stackTrace) {
      // Handle exception
      print('Failed to get memory usage: $e - $stackTrace');
    }

    // Return default values
    return MemoryUsage(
      totalMemory: 0,
      availableMemory: 0,
      usedMemory: 0,
      cachedMemory: 0,
      bufferMemory: 0,
      swapTotal: 0,
      swapUsed: 0,
      memoryUsagePercent: 0.0,
      swapUsagePercent: 0.0,
    );
  }

  /// Get memory details information
  Future<MemoryDetails> getMemoryDetails({bool simulate = false}) async {
    if (simulate) {
      // Return simulated memory details, use constants to reduce object creation
      return MemoryDetails(
        modules: [
          MemoryModule(
            manufacturer: 'Kingston',
            partNumber: 'KVR2666D4/8G',
            serialNumber: '123456789',
            capacity: 8589934592, // 8GB
            speed: 2666,
            type: 'DDR4',
            formFactor: 'DIMM',
          ),
          MemoryModule(
            manufacturer: 'Kingston',
            partNumber: 'KVR2666D4/8G',
            serialNumber: '987654321',
            capacity: 8589934592, // 8GB
            speed: 2666,
            type: 'DDR4',
            formFactor: 'DIMM',
          ),
        ],
        pageFileSettings: PageFileSettings(
          driveLetter: 'C:',
          initialSize: 2048,
          maximumSize: 4096,
          isSystemManaged: false,
          isAutomatic: true,
        ),
        performanceCounters: MemoryPerformanceCounters(
          pageFaultsPerSec: 0.5,
          availableBytes: 8589934592.0, // 8GB
          committedBytes: 8589934592.0, // 8GB
          committedBytesInUse: 50.0,
          cacheBytes: 2147483648.0, // 2GB
          poolNonpagedBytes: 268435456.0, // 256MB
          poolPagedBytes: 536870912.0, // 512MB
        ),
        physicalMemory: 17179869184, // 16GB
        virtualMemory: 4294967296, // 4GB
      );
    }
    // Pre-create default values to avoid repeated object creation
    final defaultPageFileSettings = PageFileSettings(
      driveLetter: 'C:',
      initialSize: 0,
      maximumSize: 0,
      isSystemManaged: true,
      isAutomatic: true,
    );

    final defaultPerfCounters = MemoryPerformanceCounters(
      pageFaultsPerSec: 0.0,
      availableBytes: 0.0,
      committedBytes: 0.0,
      committedBytesInUse: 0.0,
      cacheBytes: 0.0,
      poolNonpagedBytes: 0.0,
      poolPagedBytes: 0.0,
    );

    try {
      // Get memory module info
      final modules = <MemoryModule>[];
      final memoryModuleResult = await CommandExecutor.run(
        'wmic',
        [
          'memorychip',
          'get',
          'Manufacturer,PartNumber,SerialNumber,Capacity,Speed,MemoryType,FormFactor',
          '/format:csv'
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      if (memoryModuleResult.exitCode == 0) {
        final moduleOutput = memoryModuleResult.stdout.toString();
        final moduleLines = moduleOutput.split('\n');

        // Skip header row
        for (int i = 1; i < moduleLines.length; i++) {
          final line = moduleLines[i].trim();
          if (line.isEmpty) continue;

          final parts = line.split(',');
          if (parts.length >= 7) {
            try {
              final manufacturer = parts[1];
              final partNumber = parts[2];
              final serialNumber = parts[3];
              final capacity = int.tryParse(parts[4]) ?? 0;
              final speed = int.tryParse(parts[5]) ?? 0;
              final type = parts[6];
              final formFactor = parts.length > 7 ? parts[7] : '';

              modules.add(MemoryModule(
                manufacturer: manufacturer,
                partNumber: partNumber,
                serialNumber: serialNumber,
                capacity: capacity,
                speed: speed,
                type: type,
                formFactor: formFactor,
              ));
            } catch (e, stackTrace) {
              // Skip failed memory module parsing
              continue;
            }
          }
        }
      }

      // Get page file settings
      PageFileSettings pageFileSettings = defaultPageFileSettings;
      final pageFileResult = await CommandExecutor.run(
        'wmic',
        [
          'pagefileset',
          'get',
          'Drive,InitialSize,MaximumSize,Name',
          '/format:csv'
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      if (pageFileResult.exitCode == 0) {
        final pageFileOutput = pageFileResult.stdout.toString();
        final pageFileLines = pageFileOutput.split('\n');

        for (int i = 1; i < pageFileLines.length; i++) {
          final line = pageFileLines[i].trim();
          if (line.isEmpty) continue;

          final parts = line.split(',');
          if (parts.length >= 4) {
            try {
              final driveLetter = parts[1];
              final initialSize = int.tryParse(parts[2]) ?? 0;
              final maximumSize = int.tryParse(parts[3]) ?? 0;

              pageFileSettings = PageFileSettings(
                driveLetter: driveLetter,
                initialSize: initialSize,
                maximumSize: maximumSize,
                isSystemManaged: initialSize == 0 && maximumSize == 0,
                isAutomatic: true, // Simplified handling
              );
              // Only take first page file setting
              break;
            } catch (e, stackTrace) {
              // Skip failed page file parsing
              continue;
            }
          }
        }
      }

      // Get physical and virtual memory total
      final memoryUsage = await getMemoryUsage(simulate: simulate);

      // Use default performance counters (simplified implementation)
      final perfCounters = MemoryPerformanceCounters(
        pageFaultsPerSec: 0.0,
        availableBytes: memoryUsage.availableMemory.toDouble(),
        committedBytes: memoryUsage.usedMemory.toDouble(),
        committedBytesInUse: memoryUsage.memoryUsagePercent,
        cacheBytes: memoryUsage.cachedMemory.toDouble(),
        poolNonpagedBytes: 0.0,
        poolPagedBytes: 0.0,
      );

      return MemoryDetails(
        modules: modules,
        pageFileSettings: pageFileSettings,
        performanceCounters: perfCounters,
        physicalMemory: memoryUsage.totalMemory,
        virtualMemory: memoryUsage.swapTotal,
      );
    } catch (e, stackTrace) {
      // Handle exception
      print('Failed to get memory details: $e - $stackTrace');

      // Return default values, use pre-created objects
      return MemoryDetails(
        modules: [],
        pageFileSettings: defaultPageFileSettings,
        performanceCounters: defaultPerfCounters,
        physicalMemory: 0,
        virtualMemory: 0,
      );
    }
  }

  /// Get process memory usage list
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage(
      {bool simulate = false}) async {
    if (simulate) {
      // Return simulated process memory usage list
      return [
        ProcessMemoryUsage(
          pid: 1234,
          processName: 'test.exe',
          privateMemorySize: 1073741824, // 1GB
          workingSetSize: 536870912, // 512MB
          peakWorkingSetSize: 805306368, // 768MB
          pageFileSize: 268435456, // 256MB
          peakPageFileSize: 536870912, // 512MB
        ),
        ProcessMemoryUsage(
          pid: 5678,
          processName: 'explorer.exe',
          privateMemorySize: 268435456, // 256MB
          workingSetSize: 134217728, // 128MB
          peakWorkingSetSize: 201326592, // 192MB
          pageFileSize: 67108864, // 64MB
          peakPageFileSize: 134217728, // 128MB
        ),
      ];
    }

    try {
      // Use WMI query to get process memory usage list
      final result = await CommandExecutor.run(
        'wmic',
        [
          'process',
          'get',
          'ProcessId,Name,WorkingSetSize,PeakWorkingSetSize,PageFileUsage,PeakPageFileUsage,PrivatePageCount',
          '/format:csv'
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      final processMemoryList = <ProcessMemoryUsage>[];
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');

        // Skip header row
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;

          final parts = line.split(',');
          if (parts.length >= 7) {
            try {
              final pid = int.tryParse(parts[1]) ?? 0;
              // Skip invalid process ID
              if (pid <= 0) continue;

              final processName = parts[2];
              // Skip empty process name
              if (processName.isEmpty) continue;

              final workingSetSize = int.tryParse(parts[3]) ?? 0;
              final peakWorkingSetSize = int.tryParse(parts[4]) ?? 0;
              final pageFileSize = int.tryParse(parts[5]) ?? 0;
              final peakPageFileSize = int.tryParse(parts[6]) ?? 0;
              final privateMemorySize = int.tryParse(parts[7]) ?? 0;

              processMemoryList.add(ProcessMemoryUsage(
                pid: pid,
                processName: processName,
                privateMemorySize: privateMemorySize,
                workingSetSize: workingSetSize,
                peakWorkingSetSize: peakWorkingSetSize,
                pageFileSize: pageFileSize,
                peakPageFileSize: peakPageFileSize,
              ));
            } catch (e, stackTrace) {
              // Skip failed process parsing
              continue;
            }
          }
        }
      }
      return processMemoryList;
    } catch (e, stackTrace) {
      // Handle exception
      print('Failed to get process memory usage list: $e - $stackTrace');
      return [];
    }
  }

  /// Start memory monitoring
  void startMonitoring({int interval = 1000}) {
    stopMonitoring();
    _monitorTimer =
        Timer.periodic(Duration(milliseconds: interval), (timer) async {
      try {
        final usage = await getMemoryUsage();
        _memoryUsageStreamController.add(usage);
      } catch (e, stackTrace) {
        // Handle monitoring exception
        print('Memory monitoring error: $e - $stackTrace');
      }
    });
  }

  /// Stop memory monitoring
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  /// Get memory usage stream
  Stream<MemoryUsage> get memoryUsageStream {
    return _memoryUsageStreamController.stream;
  }

  /// Close stream controller
  void dispose() {
    stopMonitoring();
    _memoryUsageStreamController.close();
  }
}
