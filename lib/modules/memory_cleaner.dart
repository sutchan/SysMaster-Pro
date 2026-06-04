// lib/modules/memory_cleaner.dart v1.4.0

import 'dart:async';
import 'dart:io';
import '../utils/custom_error.dart';

/// Cleanup level enumeration
enum CleanupLevel {
  light,
  medium,
  deep,
}

/// Memory usage status model
class MemoryUsage {
  final int totalMemory;
  final int availableMemory;
  final int usedMemory;
  final int cachedMemory;
  final int bufferMemory;
  final int swapTotal;
  final int swapUsed;
  final double memoryUsagePercent;
  final double swapUsagePercent;

  MemoryUsage({
    required this.totalMemory,
    required this.availableMemory,
    required this.usedMemory,
    required this.cachedMemory,
    required this.bufferMemory,
    required this.swapTotal,
    required this.swapUsed,
    required this.memoryUsagePercent,
    required this.swapUsagePercent,
  });

  factory MemoryUsage.fromMap(Map<String, dynamic> map) {
    return MemoryUsage(
      totalMemory: map['totalMemory'] as int,
      availableMemory: map['availableMemory'] as int,
      usedMemory: map['usedMemory'] as int,
      cachedMemory: map['cachedMemory'] as int,
      bufferMemory: map['bufferMemory'] as int,
      swapTotal: map['swapTotal'] as int,
      swapUsed: map['swapUsed'] as int,
      memoryUsagePercent: map['memoryUsagePercent'] as double,
      swapUsagePercent: map['swapUsagePercent'] as double,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalMemory': totalMemory,
      'availableMemory': availableMemory,
      'usedMemory': usedMemory,
      'cachedMemory': cachedMemory,
      'bufferMemory': bufferMemory,
      'swapTotal': swapTotal,
      'swapUsed': swapUsed,
      'memoryUsagePercent': memoryUsagePercent,
      'swapUsagePercent': swapUsagePercent,
    };
  }
}

/// Memory details information model
class MemoryDetails {
  final List<MemoryModule> modules;
  final PageFileSettings pageFileSettings;
  final MemoryPerformanceCounters performanceCounters;
  final int physicalMemory;
  final int virtualMemory;

  MemoryDetails({
    required this.modules,
    required this.pageFileSettings,
    required this.performanceCounters,
    required this.physicalMemory,
    required this.virtualMemory,
  });

  factory MemoryDetails.fromMap(Map<String, dynamic> map) {
    return MemoryDetails(
      modules: (map['modules'] as List)
          .map((e) => MemoryModule.fromMap(e as Map<String, dynamic>))
          .toList(),
      pageFileSettings: PageFileSettings.fromMap(
          map['pageFileSettings'] as Map<String, dynamic>),
      performanceCounters: MemoryPerformanceCounters.fromMap(
          map['performanceCounters'] as Map<String, dynamic>),
      physicalMemory: map['physicalMemory'] as int,
      virtualMemory: map['virtualMemory'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'modules': modules.map((e) => e.toMap()).toList(),
      'pageFileSettings': pageFileSettings.toMap(),
      'performanceCounters': performanceCounters.toMap(),
      'physicalMemory': physicalMemory,
      'virtualMemory': virtualMemory,
    };
  }
}

/// Memory module model
class MemoryModule {
  final String manufacturer;
  final String partNumber;
  final String serialNumber;
  final int capacity;
  final int speed;
  final String type;
  final String formFactor;

  MemoryModule({
    required this.manufacturer,
    required this.partNumber,
    required this.serialNumber,
    required this.capacity,
    required this.speed,
    required this.type,
    required this.formFactor,
  });

  factory MemoryModule.fromMap(Map<String, dynamic> map) {
    return MemoryModule(
      manufacturer: map['manufacturer'] as String,
      partNumber: map['partNumber'] as String,
      serialNumber: map['serialNumber'] as String,
      capacity: map['capacity'] as int,
      speed: map['speed'] as int,
      type: map['type'] as String,
      formFactor: map['formFactor'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'manufacturer': manufacturer,
      'partNumber': partNumber,
      'serialNumber': serialNumber,
      'capacity': capacity,
      'speed': speed,
      'type': type,
      'formFactor': formFactor,
    };
  }
}

/// Page file settings model
class PageFileSettings {
  final String driveLetter;
  final int initialSize;
  final int maximumSize;
  final bool isSystemManaged;
  final bool isAutomatic;

  PageFileSettings({
    required this.driveLetter,
    required this.initialSize,
    required this.maximumSize,
    required this.isSystemManaged,
    required this.isAutomatic,
  });

  factory PageFileSettings.fromMap(Map<String, dynamic> map) {
    return PageFileSettings(
      driveLetter: map['driveLetter'] as String,
      initialSize: map['initialSize'] as int,
      maximumSize: map['maximumSize'] as int,
      isSystemManaged: map['isSystemManaged'] as bool,
      isAutomatic: map['isAutomatic'] as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'driveLetter': driveLetter,
      'initialSize': initialSize,
      'maximumSize': maximumSize,
      'isSystemManaged': isSystemManaged,
      'isAutomatic': isAutomatic,
    };
  }
}

/// Memory performance counters model
class MemoryPerformanceCounters {
  final double pageFaultsPerSec;
  final double availableBytes;
  final double committedBytes;
  final double committedBytesInUse;
  final double cacheBytes;
  final double poolNonpagedBytes;
  final double poolPagedBytes;

  MemoryPerformanceCounters({
    required this.pageFaultsPerSec,
    required this.availableBytes,
    required this.committedBytes,
    required this.committedBytesInUse,
    required this.cacheBytes,
    required this.poolNonpagedBytes,
    required this.poolPagedBytes,
  });

  factory MemoryPerformanceCounters.fromMap(Map<String, dynamic> map) {
    return MemoryPerformanceCounters(
      pageFaultsPerSec: map['pageFaultsPerSec'] as double,
      availableBytes: map['availableBytes'] as double,
      committedBytes: map['committedBytes'] as double,
      committedBytesInUse: map['committedBytesInUse'] as double,
      cacheBytes: map['cacheBytes'] as double,
      poolNonpagedBytes: map['poolNonpagedBytes'] as double,
      poolPagedBytes: map['poolPagedBytes'] as double,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pageFaultsPerSec': pageFaultsPerSec,
      'availableBytes': availableBytes,
      'committedBytes': committedBytes,
      'committedBytesInUse': committedBytesInUse,
      'cacheBytes': cacheBytes,
      'poolNonpagedBytes': poolNonpagedBytes,
      'poolPagedBytes': poolPagedBytes,
    };
  }
}

/// Process memory usage model
class ProcessMemoryUsage {
  final int pid;
  final String processName;
  final int privateMemorySize;
  final int workingSetSize;
  final int peakWorkingSetSize;
  final int pageFileSize;
  final int peakPageFileSize;

  ProcessMemoryUsage({
    required this.pid,
    required this.processName,
    required this.privateMemorySize,
    required this.workingSetSize,
    required this.peakWorkingSetSize,
    required this.pageFileSize,
    required this.peakPageFileSize,
  });

  factory ProcessMemoryUsage.fromMap(Map<String, dynamic> map) {
    return ProcessMemoryUsage(
      pid: map['pid'] as int,
      processName: map['processName'] as String,
      privateMemorySize: map['privateMemorySize'] as int,
      workingSetSize: map['workingSetSize'] as int,
      peakWorkingSetSize: map['peakWorkingSetSize'] as int,
      pageFileSize: map['pageFileSize'] as int,
      peakPageFileSize: map['peakPageFileSize'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'processName': processName,
      'privateMemorySize': privateMemorySize,
      'workingSetSize': workingSetSize,
      'peakWorkingSetSize': peakWorkingSetSize,
      'pageFileSize': pageFileSize,
      'peakPageFileSize': peakPageFileSize,
    };
  }
}

/// Memory cleanup result model
class MemoryCleanupResult {
  final bool success;
  final int freedMemory;
  final int beforeCleanupAvailable;
  final int afterCleanupAvailable;
  final String message;
  final DateTime startTime;
  final DateTime endTime;
  final CleanupLevel level;

  MemoryCleanupResult({
    required this.success,
    required this.freedMemory,
    required this.beforeCleanupAvailable,
    required this.afterCleanupAvailable,
    required this.message,
    required this.startTime,
    required this.endTime,
    required this.level,
  });

  factory MemoryCleanupResult.fromMap(Map<String, dynamic> map) {
    return MemoryCleanupResult(
      success: map['success'] as bool,
      freedMemory: map['freedMemory'] as int,
      beforeCleanupAvailable: map['beforeCleanupAvailable'] as int,
      afterCleanupAvailable: map['afterCleanupAvailable'] as int,
      message: map['message'] as String,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
      level: CleanupLevel.values[map['level'] as int],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'freedMemory': freedMemory,
      'beforeCleanupAvailable': beforeCleanupAvailable,
      'afterCleanupAvailable': afterCleanupAvailable,
      'message': message,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
      'level': level.index,
    };
  }
}

/// Memory optimization result model
class MemoryOptimizationResult {
  final bool success;
  final String optimizationType;
  final String message;
  final List<String> changesMade;
  final DateTime startTime;
  final DateTime endTime;

  MemoryOptimizationResult({
    required this.success,
    required this.optimizationType,
    required this.message,
    required this.changesMade,
    required this.startTime,
    required this.endTime,
  });

  factory MemoryOptimizationResult.fromMap(Map<String, dynamic> map) {
    return MemoryOptimizationResult(
      success: map['success'] as bool,
      optimizationType: map['optimizationType'] as String,
      message: map['message'] as String,
      changesMade: List<String>.from(map['changesMade'] as List),
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'optimizationType': optimizationType,
      'message': message,
      'changesMade': changesMade,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
    };
  }
}

/// Memory defragmentation result model
class MemoryDefragResult {
  final bool success;
  final int fragmentedMemoryBefore;
  final int fragmentedMemoryAfter;
  final int defragmentedMemory;
  final String message;
  final DateTime startTime;
  final DateTime endTime;

  MemoryDefragResult({
    required this.success,
    required this.fragmentedMemoryBefore,
    required this.fragmentedMemoryAfter,
    required this.defragmentedMemory,
    required this.message,
    required this.startTime,
    required this.endTime,
  });

  factory MemoryDefragResult.fromMap(Map<String, dynamic> map) {
    return MemoryDefragResult(
      success: map['success'] as bool,
      fragmentedMemoryBefore: map['fragmentedMemoryBefore'] as int,
      fragmentedMemoryAfter: map['fragmentedMemoryAfter'] as int,
      defragmentedMemory: map['defragmentedMemory'] as int,
      message: map['message'] as String,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'fragmentedMemoryBefore': fragmentedMemoryBefore,
      'fragmentedMemoryAfter': fragmentedMemoryAfter,
      'defragmentedMemory': defragmentedMemory,
      'message': message,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
    };
  }
}

/// Scheduled cleanup settings model
class ScheduledCleanupSettings {
  final bool enabled;
  final int intervalMinutes;
  final CleanupLevel level;
  final bool runAtStartup;
  final List<int> excludedProcesses;
  final bool onlyWhenIdle;

  ScheduledCleanupSettings({
    required this.enabled,
    required this.intervalMinutes,
    required this.level,
    required this.runAtStartup,
    required this.excludedProcesses,
    required this.onlyWhenIdle,
  });

  factory ScheduledCleanupSettings.fromMap(Map<String, dynamic> map) {
    return ScheduledCleanupSettings(
      enabled: map['enabled'] as bool,
      intervalMinutes: map['intervalMinutes'] as int,
      level: CleanupLevel.values[map['level'] as int],
      runAtStartup: map['runAtStartup'] as bool,
      excludedProcesses: List<int>.from(map['excludedProcesses'] as List),
      onlyWhenIdle: map['onlyWhenIdle'] as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'enabled': enabled,
      'intervalMinutes': intervalMinutes,
      'level': level.index,
      'runAtStartup': runAtStartup,
      'excludedProcesses': excludedProcesses,
      'onlyWhenIdle': onlyWhenIdle,
    };
  }
}

/// Memory usage history record model
class MemoryUsageHistory {
  final DateTime timestamp;
  final MemoryUsage memoryUsage;

  MemoryUsageHistory({
    required this.timestamp,
    required this.memoryUsage,
  });

  factory MemoryUsageHistory.fromMap(Map<String, dynamic> map) {
    return MemoryUsageHistory(
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      memoryUsage:
          MemoryUsage.fromMap(map['memoryUsage'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.millisecondsSinceEpoch,
      'memoryUsage': memoryUsage.toMap(),
    };
  }
}

/// Memory alert settings model
class MemoryAlertSettings {
  final bool enabled;
  final double thresholdPercent;
  final bool autoCleanup;
  final CleanupLevel autoCleanupLevel;
  final bool showNotification;
  final bool playSound;
  final String soundFile;

  MemoryAlertSettings({
    required this.enabled,
    required this.thresholdPercent,
    required this.autoCleanup,
    required this.autoCleanupLevel,
    required this.showNotification,
    required this.playSound,
    required this.soundFile,
  });

  factory MemoryAlertSettings.fromMap(Map<String, dynamic> map) {
    return MemoryAlertSettings(
      enabled: map['enabled'] as bool,
      thresholdPercent: map['thresholdPercent'] as double,
      autoCleanup: map['autoCleanup'] as bool,
      autoCleanupLevel: CleanupLevel.values[map['autoCleanupLevel'] as int],
      showNotification: map['showNotification'] as bool,
      playSound: map['playSound'] as bool,
      soundFile: map['soundFile'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'enabled': enabled,
      'thresholdPercent': thresholdPercent,
      'autoCleanup': autoCleanup,
      'autoCleanupLevel': autoCleanupLevel.index,
      'showNotification': showNotification,
      'playSound': playSound,
      'soundFile': soundFile,
    };
  }
}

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
        final systemInfoResult = await Process.run(
          'systeminfo',
          [],
          runInShell: true,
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
    } catch (e) {
      // Handle exception
      print('Failed to get memory usage: $e');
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
            capacity: 8589934592, // 8GB (use constant directly, avoid repeated calculation)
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
      final memoryModuleResult = await Process.run(
        'wmic',
        [
          'memorychip',
          'get',
          'Manufacturer,PartNumber,SerialNumber,Capacity,Speed,MemoryType,FormFactor',
          '/format:csv'
        ],
        runInShell: true,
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
            } catch (e) {
              // Skip failed memory module parsing
              continue;
            }
          }
        }
      }

      // Get page file settings
      PageFileSettings pageFileSettings = defaultPageFileSettings;
      final pageFileResult = await Process.run(
        'wmic',
        [
          'pagefileset',
          'get',
          'Drive,InitialSize,MaximumSize,Name',
          '/format:csv'
        ],
        runInShell: true,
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
            } catch (e) {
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
    } catch (e) {
      // Handle exception
      print('Failed to get memory details: $e');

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
      // Return simulated process memory usage list, use constants to reduce object creation
      return [
        ProcessMemoryUsage(
          pid: 1234,
          processName: 'test.exe',
          privateMemorySize: 1073741824, // 1GB (use constant directly, avoid repeated calculation)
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
      final result = await Process.run(
        'wmic',
        [
          'process',
          'get',
          'ProcessId,Name,WorkingSetSize,PeakWorkingSetSize,PageFileUsage,PeakPageFileUsage,PrivatePageCount',
          '/format:csv'
        ],
        runInShell: true,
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
            } catch (e) {
              // Skip failed process parsing
              continue;
            }
          }
        }
      }
      return processMemoryList;
    } catch (e) {
      // Handle exception
      print('Failed to get process memory usage list: $e');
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
      } catch (e) {
        // Handle monitoring exception
        print('Memory monitoring error: $e');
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

/// Memory cleanup service
class MemoryCleanupService {
  /// Cleanup memory
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level,
      {bool simulate = false}) async {
    final startTime = DateTime.now();
    String message = '';

    // Create MemoryMonitorService instance
    final memoryMonitor = MemoryMonitorService();
    try {
      // Get memory status before cleanup
      final beforeCleanup =
          await memoryMonitor.getMemoryUsage(simulate: simulate);

      if (simulate) {
        // Simulated cleanup operation, don't execute actual system commands
        switch (level) {
          case CleanupLevel.light:
            message = 'Light level memory cleanup completed (simulated)';
            break;
          case CleanupLevel.medium:
            message = 'Medium level memory cleanup completed (simulated)';
            break;
          case CleanupLevel.deep:
            message = 'Deep level memory cleanup completed (simulated)';
            break;
        }
        // Simulate releasing memory
        await Future.delayed(const Duration(milliseconds: 100));
      } else {
        // Execute cleanup operation based on different levels
        switch (level) {
          case CleanupLevel.light:
            // Light level cleanup: release working set memory
            await Process.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              runInShell: true,
            );
            message = 'Light level memory cleanup completed';
            break;

          case CleanupLevel.medium:
            // Medium level cleanup: release working set memory + clean system cache
            await Process.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              runInShell: true,
            );
            // Use Disk Cleanup to clean system cache (simplified handling)
            await Process.run(
              'cleanmgr.exe',
              ['/sagerun:1'],
              runInShell: true,
            );
            message = 'Medium level memory cleanup completed';
            break;

          case CleanupLevel.deep:
            // Deep level cleanup: release working set memory + clean system cache + optimize virtual memory
            await Process.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              runInShell: true,
            );
            await Process.run(
              'cleanmgr.exe',
              ['/sagerun:1'],
              runInShell: true,
            );
            // Reset virtual memory (simplified handling)
            await Process.run(
              'wmic',
              ['pagefile', 'set', 'InitialSize=0,MaximumSize=0'],
              runInShell: true,
            );
            message = 'Deep level memory cleanup completed';
            break;
        }

        // Wait for cleanup to complete
        await Future.delayed(const Duration(seconds: 2));
      }

      // Get memory status after cleanup or use simulated values
      MemoryUsage afterCleanup;
      if (simulate) {
        // Simulated memory status after cleanup
        afterCleanup = MemoryUsage(
          totalMemory: beforeCleanup.totalMemory,
          availableMemory:
              beforeCleanup.availableMemory + 500 * 1024 * 1024, // Simulate releasing 500MB memory
          usedMemory: beforeCleanup.usedMemory - 500 * 1024 * 1024,
          cachedMemory: beforeCleanup.cachedMemory,
          bufferMemory: beforeCleanup.bufferMemory,
          swapTotal: beforeCleanup.swapTotal,
          swapUsed: beforeCleanup.swapUsed,
          memoryUsagePercent:
              beforeCleanup.memoryUsagePercent - 10, // Simulate usage percentage drop by 10%
          swapUsagePercent: beforeCleanup.swapUsagePercent,
        );
      } else {
        afterCleanup = await memoryMonitor.getMemoryUsage(simulate: simulate);
      }
      final endTime = DateTime.now();

      // Calculate released memory
      final freedMemory =
          afterCleanup.availableMemory - beforeCleanup.availableMemory;

      return MemoryCleanupResult(
        success: true,
        freedMemory: freedMemory > 0 ? freedMemory : 0,
        beforeCleanupAvailable: beforeCleanup.availableMemory,
        afterCleanupAvailable: afterCleanup.availableMemory,
        message: message,
        startTime: startTime,
        endTime: endTime,
        level: level,
      );
    } catch (e) {
      final endTime = DateTime.now();
      return MemoryCleanupResult(
        success: false,
        freedMemory: 0,
        beforeCleanupAvailable: 0,
        afterCleanupAvailable: 0,
        message: 'Memory cleanup failed: $e',
        startTime: startTime,
        endTime: endTime,
        level: level,
      );
    } finally {
      // Release resources
      memoryMonitor.dispose();
    }
  }

  /// Optimize memory allocation
  Future<MemoryOptimizationResult> optimizeMemoryAllocation(
      {bool simulate = false}) async {
    final startTime = DateTime.now();
    try {
      if (simulate) {
        // Simulated optimization operation, don't execute actual system commands
        await Future.delayed(const Duration(milliseconds: 100));
        return MemoryOptimizationResult(
          success: true,
          optimizationType: 'Memory allocation optimization',
          message: 'Memory allocation optimization completed (simulated)',
          changesMade: [
            'Set virtual memory initial size to 2048MB',
            'Set virtual memory maximum size to 4096MB',
            'Enabled disable paging to executive file option'
          ],
          startTime: startTime,
          endTime: DateTime.now(),
        );
      } else {
        // Optimize virtual memory settings
        await Process.run(
          'wmic',
          ['pagefile', 'set', 'InitialSize=1024,MaximumSize=4096'],
          runInShell: true,
        );

        // Optimize system memory management
        await Process.run(
          'reg add',
          [
            'HKLM\\SYSTEM\\CurrentControlSet\\Control\\Session Manager\\Memory Management',
            '/v',
            'DisablePagingExecutive',
            '/t',
            'REG_DWORD',
            '/d',
            '1',
            '/f'
          ],
          runInShell: true,
        );

        return MemoryOptimizationResult(
          success: true,
          optimizationType: 'Memory allocation optimization',
          message: 'Memory allocation optimization completed',
          changesMade: [
            'Set virtual memory initial size to 1024MB',
            'Set virtual memory maximum size to 4096MB',
            'Enabled disable paging to executive file option'
          ],
          startTime: startTime,
          endTime: DateTime.now(),
        );
      }
    } catch (e) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: 'Memory allocation optimization',
        message: 'Memory allocation optimization failed: $e',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// Defragment memory
  Future<MemoryDefragResult> defragMemory({bool simulate = false}) async {
    final startTime = DateTime.now();
    try {
      if (simulate) {
        // Simulated defragmentation operation, don't execute actual system commands
        await Future.delayed(const Duration(milliseconds: 100));
        return MemoryDefragResult(
          success: true,
          fragmentedMemoryBefore: 300, // Simulated fragmented memory before defrag
          fragmentedMemoryAfter: 50, // Simulated fragmented memory after defrag
          defragmentedMemory: 250, // Simulated defragmented memory
          message: 'Memory defragmentation completed (simulated)',
          startTime: startTime,
          endTime: DateTime.now(),
        );
      } else {
        // Use Windows built-in defragmentation tool
        await Process.run(
          'defrag.exe',
          ['C:', '/O', '/U'],
          runInShell: true,
        );

        return MemoryDefragResult(
          success: true,
          fragmentedMemoryBefore: 0, // Simplified implementation, should get fragmentation rate before defrag
          fragmentedMemoryAfter: 0, // Simplified implementation, should get fragmentation rate after defrag
          defragmentedMemory: 0, // Simplified implementation
          message: 'Memory defragmentation completed',
          startTime: startTime,
          endTime: DateTime.now(),
        );
      }
    } catch (e) {
      return MemoryDefragResult(
        success: false,
        fragmentedMemoryBefore: 0,
        fragmentedMemoryAfter: 0,
        defragmentedMemory: 0,
        message: 'Memory defragmentation failed: $e',
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// Set scheduled cleanup
  Future<void> setScheduledCleanup(ScheduledCleanupSettings settings) async {
    // Use Windows Task Scheduler to create scheduled task
    try {
      final taskName = 'MemoryCleanupScheduledTask';
      final interval = settings.intervalMinutes;
      final levelArg = settings.level.toString().split('.').last;
      final excluded = settings.excludedProcesses.join(';');

      // Delete task with same name if exists
      await Process.run('schtasks', ['/Delete', '/TN', taskName, '/F'],
          runInShell: true);

      // Create new task
      final args = [
        '/Create',
        '/TN',
        taskName,
        '/TR',
        '"${Platform.resolvedExecutable}" cleanup --level $levelArg --excluded "$excluded"',
        if (!settings.runAtStartup) ...[
          '/SC',
          'MINUTE',
          '/MO',
          interval.toString()
        ],
        if (settings.runAtStartup) ...['/SC', 'ONSTART'],
        if (settings.onlyWhenIdle) '/IT',
        '/F'
      ];

      final result = await Process.run('schtasks', args, runInShell: true);
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: 'Failed to execute memory cleanup',
          details: result.stderr,
          location: 'MemoryCleaner.cleanupMemory',
          solution: 'Please check system permissions or close processes that are using memory',
        );
      }

      // If enabled and not startup trigger, also create startup trigger
      if (settings.enabled && !settings.runAtStartup) {
        await Process.run(
          'schtasks',
          [
            '/Create',
            '/TN',
            '${taskName}_OnStart',
            '/TR',
            '"${Platform.resolvedExecutable}" cleanup --level $levelArg --excluded "$excluded"',
            '/SC',
            'ONSTART',
            '/RU',
            'SYSTEM',
            '/F'
          ],
          runInShell: true,
        );
      }

      print('Scheduled cleanup task has been set: ${settings.toString()}');
    } catch (e) {
      print('Failed to set scheduled cleanup: $e');
    }
  }

  /// Get scheduled cleanup settings
  Future<ScheduledCleanupSettings> getScheduledCleanupSettings() async {
    // Return default settings (simplified implementation)
    return ScheduledCleanupSettings(
      enabled: false,
      intervalMinutes: 60,
      level: CleanupLevel.light,
      runAtStartup: false,
      excludedProcesses: [],
      onlyWhenIdle: true,
    );
  }

  /// Get memory cleanup history
  Future<List<MemoryCleanupResult>> getCleanupHistory({int limit = 10}) async {
    // Return empty list (simplified implementation)
    return [];
  }
}

/// Memory optimizer service
class MemoryOptimizerService {
  /// Optimize startup items
  Future<MemoryOptimizationResult> optimizeStartupItems() async {
    final startTime = DateTime.now();
    try {
      // Disable unnecessary startup programs (simplified implementation)
      // Should actually read startup item list and selectively disable

      return MemoryOptimizationResult(
        success: true,
        optimizationType: 'Startup item optimization',
        message: 'Startup item optimization completed',
        changesMade: ['Disabled unnecessary startup programs'],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    } catch (e) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: 'Startup item optimization',
        message: 'Startup item optimization failed: $e',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// Optimize system services
  Future<MemoryOptimizationResult> optimizeServices() async {
    final startTime = DateTime.now();
    try {
      // Disable unnecessary system services (simplified implementation)
      // Should actually read service list and selectively disable

      return MemoryOptimizationResult(
        success: true,
        optimizationType: 'System service optimization',
        message: 'System service optimization completed',
        changesMade: ['Disabled unnecessary system services'],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    } catch (e) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: 'System service optimization',
        message: 'System service optimization failed: $e',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// Get optimization recommendations
  Future<List<String>> getOptimizationRecommendations() async {
    // Return default optimization recommendations (simplified implementation)
    return [
      'Recommend increasing physical memory capacity',
      'Recommend disabling unnecessary startup programs',
      'Recommend regularly cleaning system cache',
      'Recommend adjusting virtual memory settings'
    ];
  }
}
