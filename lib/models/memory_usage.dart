// lib/models/memory_usage.dart v1.6.1
// 内存使用与详情相关模型（从 memory_models.dart 抽离）。

// 清理级别枚举
enum CleanupLevel {
  light,
  medium,
  deep,
}

// 内存使用情况模型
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

// 内存模块模型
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

// 页面文件设置模型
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

// 内存性能计数器模型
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

// 内存详情信息模型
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

// 进程内存使用模型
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

// 内存使用历史记录模型
class MemoryUsageHistory {
  final DateTime timestamp;
  final MemoryUsage memoryUsage;

  MemoryUsageHistory({required this.timestamp, required this.memoryUsage});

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
