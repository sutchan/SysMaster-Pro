// lib/models/memory_models.dart v1.5.1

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
