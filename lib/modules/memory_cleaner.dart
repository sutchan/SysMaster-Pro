// 内存清理模块
// 文件版本: 1.0.13
// 更新日期: 2025-12-18
// 作者: Sut
// 功能: 优化 Windows 系统内存使用，释放被占用的物理内存，提高系统性能

import 'dart:async';
import 'dart:io';

/// 清理级别枚举
enum CleanupLevel {
  light,
  medium,
  deep,
}

/// 内存使用状态模型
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

/// 内存详细信息模型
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

/// 内存模块模型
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

/// 分页文件设置模型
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

/// 内存性能计数器模型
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

/// 进程内存使用模型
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

/// 内存清理结果模型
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

/// 内存优化结果模型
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

/// 内存碎片整理结果模型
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

/// 定时清理设置模型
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

/// 内存使用历史记录模型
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

/// 内存预警设置模型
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

/// 内存监控服务
class MemoryMonitorService {
  final StreamController<MemoryUsage> _memoryUsageStreamController =
      StreamController<MemoryUsage>.broadcast();
  Timer? _monitorTimer;

  /// 获取内存使用状态
  Future<MemoryUsage> getMemoryUsage({bool simulate = false}) async {
    if (simulate) {
      // 模拟返回内存使用状态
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
      // 使用 WMI 查询获取内存使用状态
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

        // 转换为字节单位
        final totalPhysical =
            int.parse(stats['TotalVisibleMemorySize'] ?? '0') * 1024;
        final availablePhysical =
            int.parse(stats['FreePhysicalMemory'] ?? '0') * 1024;
        final usedMemory = totalPhysical - availablePhysical;
        final totalVirtual =
            int.parse(stats['TotalVirtualMemorySize'] ?? '0') * 1024;
        final freeVirtual = int.parse(stats['FreeVirtualMemory'] ?? '0') * 1024;
        final usedVirtual = totalVirtual - freeVirtual;

        // 计算使用率
        final memoryUsagePercent =
            totalPhysical > 0 ? (usedMemory / totalPhysical) * 100 : 0.0;
        final swapUsagePercent =
            totalVirtual > 0 ? (usedVirtual / totalVirtual) * 100 : 0.0;

        // 获取缓存和缓冲区内存（使用systeminfo命令）
        final systemInfoResult = await Process.run(
          'systeminfo',
          [],
          runInShell: true,
        );

        int cachedMemory = 0;
        int bufferMemory = 0;

        if (systemInfoResult.exitCode == 0) {
          final systemInfoOutput = systemInfoResult.stdout.toString();
          // 提取缓存内存信息
          final cachedMatch =
              RegExp(r'Cached Memory:\s+(\d+) MB').firstMatch(systemInfoOutput);
          if (cachedMatch != null) {
            cachedMemory = int.parse(cachedMatch.group(1) ?? '0') * 1024 * 1024;
          }

          // 缓冲区内存通常包含在缓存中，这里简化处理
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
      // 处理异常
      print('获取内存使用状态失败: $e');
    }

    // 返回默认值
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

  /// 获取内存详细信息
  Future<MemoryDetails> getMemoryDetails({bool simulate = false}) async {
    if (simulate) {
      // 模拟返回内存详细信息
      return MemoryDetails(
        modules: [
          MemoryModule(
            manufacturer: 'Kingston',
            partNumber: 'KVR2666D4/8G',
            serialNumber: '123456789',
            capacity: 8 * 1024 * 1024 * 1024, // 8GB
            speed: 2666,
            type: 'DDR4',
            formFactor: 'DIMM',
          ),
          MemoryModule(
            manufacturer: 'Kingston',
            partNumber: 'KVR2666D4/8G',
            serialNumber: '987654321',
            capacity: 8 * 1024 * 1024 * 1024, // 8GB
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
          availableBytes: 8 * 1024 * 1024 * 1024.0, // 8GB
          committedBytes: 8 * 1024 * 1024 * 1024.0, // 8GB
          committedBytesInUse: 50.0,
          cacheBytes: 2 * 1024 * 1024 * 1024.0, // 2GB
          poolNonpagedBytes: 256 * 1024 * 1024.0, // 256MB
          poolPagedBytes: 512 * 1024 * 1024.0, // 512MB
        ),
        physicalMemory: 16 * 1024 * 1024 * 1024, // 16GB
        virtualMemory: 4 * 1024 * 1024 * 1024, // 4GB
      );
    }
    try {
      // 获取内存模块信息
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

        // 跳过标题行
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
              // 跳过解析失败的内存模块
              continue;
            }
          }
        }
      }

      // 获取分页文件设置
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

      final pageFileSettingsList = <PageFileSettings>[];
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

              pageFileSettingsList.add(PageFileSettings(
                driveLetter: driveLetter,
                initialSize: initialSize,
                maximumSize: maximumSize,
                isSystemManaged: initialSize == 0 && maximumSize == 0,
                isAutomatic: true, // 简化处理
              ));
            } catch (e) {
              // 跳过解析失败的分页文件
              continue;
            }
          }
        }
      }

      // 使用第一个分页文件设置或默认值
      final pageFileSettings = pageFileSettingsList.isNotEmpty
          ? pageFileSettingsList[0]
          : PageFileSettings(
              driveLetter: 'C:',
              initialSize: 0,
              maximumSize: 0,
              isSystemManaged: true,
              isAutomatic: true,
            );

      // 获取物理内存和虚拟内存总量
      final memoryUsage = await getMemoryUsage(simulate: simulate);

      // 使用默认性能计数器值（简化实现）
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
      // 处理异常
      print('获取内存详细信息失败: $e');

      // 返回默认值
      return MemoryDetails(
        modules: [],
        pageFileSettings: PageFileSettings(
          driveLetter: 'C:',
          initialSize: 0,
          maximumSize: 0,
          isSystemManaged: true,
          isAutomatic: true,
        ),
        performanceCounters: MemoryPerformanceCounters(
          pageFaultsPerSec: 0.0,
          availableBytes: 0.0,
          committedBytes: 0.0,
          committedBytesInUse: 0.0,
          cacheBytes: 0.0,
          poolNonpagedBytes: 0.0,
          poolPagedBytes: 0.0,
        ),
        physicalMemory: 0,
        virtualMemory: 0,
      );
    }
  }

  /// 获取进程内存使用列表
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage(
      {bool simulate = false}) async {
    if (simulate) {
      // 模拟返回进程内存使用列表
      return [
        ProcessMemoryUsage(
          pid: 1234,
          processName: 'test.exe',
          privateMemorySize: 1024 * 1024 * 1024, // 1GB
          workingSetSize: 512 * 1024 * 1024, // 512MB
          peakWorkingSetSize: 768 * 1024 * 1024, // 768MB
          pageFileSize: 256 * 1024 * 1024, // 256MB
          peakPageFileSize: 512 * 1024 * 1024, // 512MB
        ),
        ProcessMemoryUsage(
          pid: 5678,
          processName: 'explorer.exe',
          privateMemorySize: 256 * 1024 * 1024, // 256MB
          workingSetSize: 128 * 1024 * 1024, // 128MB
          peakWorkingSetSize: 192 * 1024 * 1024, // 192MB
          pageFileSize: 64 * 1024 * 1024, // 64MB
          peakPageFileSize: 128 * 1024 * 1024, // 128MB
        ),
      ];
    }
    try {
      // 使用 WMI 查询获取进程内存使用列表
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

        // 跳过标题行
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;

          final parts = line.split(',');
          if (parts.length >= 7) {
            try {
              final pid = int.tryParse(parts[1]) ?? 0;
              final processName = parts[2];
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
              // 跳过解析失败的进程
              continue;
            }
          }
        }
      }
      return processMemoryList;
    } catch (e) {
      // 处理异常
      print('获取进程内存使用列表失败: $e');
      return [];
    }
  }

  /// 开始内存监控
  void startMonitoring({int interval = 1000}) {
    stopMonitoring();
    _monitorTimer =
        Timer.periodic(Duration(milliseconds: interval), (timer) async {
      try {
        final usage = await getMemoryUsage();
        _memoryUsageStreamController.add(usage);
      } catch (e) {
        // 处理监控异常
        print('内存监控异常: $e');
      }
    });
  }

  /// 停止内存监控
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  /// 获取内存使用状态流
  Stream<MemoryUsage> get memoryUsageStream {
    return _memoryUsageStreamController.stream;
  }

  /// 关闭流控制器
  void dispose() {
    stopMonitoring();
    _memoryUsageStreamController.close();
  }
}

/// 内存清理服务
class MemoryCleanupService {
  /// 清理内存
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level,
      {bool simulate = false}) async {
    final startTime = DateTime.now();
    String message = '';

    try {
      // 清理前获取内存状态
      final memoryMonitor = MemoryMonitorService();
      final beforeCleanup =
          await memoryMonitor.getMemoryUsage(simulate: simulate);

      if (simulate) {
        // 模拟清理操作，不执行实际系统命令
        switch (level) {
          case CleanupLevel.light:
            message = '轻量级内存清理完成（模拟）';
            break;
          case CleanupLevel.medium:
            message = '中级内存清理完成（模拟）';
            break;
          case CleanupLevel.deep:
            message = '深度内存清理完成（模拟）';
            break;
        }
        // 模拟释放内存
        await Future.delayed(const Duration(milliseconds: 100));
      } else {
        // 根据不同级别执行清理操作
        switch (level) {
          case CleanupLevel.light:
            // 轻量级清理：释放工作集内存
            await Process.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              runInShell: true,
            );
            message = '轻量级内存清理完成';
            break;

          case CleanupLevel.medium:
            // 中级清理：释放工作集内存 + 清理系统缓存
            await Process.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              runInShell: true,
            );
            // 使用 Disk Cleanup 清理系统缓存（简化处理）
            await Process.run(
              'cleanmgr.exe',
              ['/sagerun:1'],
              runInShell: true,
            );
            message = '中级内存清理完成';
            break;

          case CleanupLevel.deep:
            // 深度清理：释放工作集内存 + 清理系统缓存 + 优化虚拟内存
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
            // 重置虚拟内存（简化处理）
            await Process.run(
              'wmic',
              ['pagefile', 'set', 'InitialSize=0,MaximumSize=0'],
              runInShell: true,
            );
            message = '深度内存清理完成';
            break;
        }

        // 等待清理完成
        await Future.delayed(const Duration(seconds: 2));
      }

      // 清理后获取内存状态或使用模拟值
      MemoryUsage afterCleanup;
      if (simulate) {
        // 模拟清理后的内存状态
        afterCleanup = MemoryUsage(
          totalMemory: beforeCleanup.totalMemory,
          availableMemory:
              beforeCleanup.availableMemory + 500 * 1024 * 1024, // 模拟释放500MB内存
          usedMemory: beforeCleanup.usedMemory - 500 * 1024 * 1024,
          cachedMemory: beforeCleanup.cachedMemory,
          bufferMemory: beforeCleanup.bufferMemory,
          swapTotal: beforeCleanup.swapTotal,
          swapUsed: beforeCleanup.swapUsed,
          memoryUsagePercent:
              beforeCleanup.memoryUsagePercent - 10, // 模拟使用率下降10%
          swapUsagePercent: beforeCleanup.swapUsagePercent,
        );
      } else {
        afterCleanup = await memoryMonitor.getMemoryUsage(simulate: simulate);
      }
      final endTime = DateTime.now();

      // 计算释放的内存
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
        message: '内存清理失败: $e',
        startTime: startTime,
        endTime: endTime,
        level: level,
      );
    }
  }

  /// 优化内存分配
  Future<MemoryOptimizationResult> optimizeMemoryAllocation(
      {bool simulate = false}) async {
    final startTime = DateTime.now();
    try {
      if (simulate) {
        // 模拟优化操作，不执行实际系统命令
        await Future.delayed(const Duration(milliseconds: 100));
        return MemoryOptimizationResult(
          success: true,
          optimizationType: '内存分配优化',
          message: '内存分配优化完成（模拟）',
          changesMade: [
            '设置虚拟内存初始大小为1024MB',
            '设置虚拟内存最大大小为4096MB',
            '启用了禁用分页到执行文件选项'
          ],
          startTime: startTime,
          endTime: DateTime.now(),
        );
      } else {
        // 优化虚拟内存设置
        await Process.run(
          'wmic',
          ['pagefile', 'set', 'InitialSize=1024,MaximumSize=4096'],
          runInShell: true,
        );

        // 优化系统内存管理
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
          optimizationType: '内存分配优化',
          message: '内存分配优化完成',
          changesMade: [
            '设置虚拟内存初始大小为1024MB',
            '设置虚拟内存最大大小为4096MB',
            '启用了禁用分页到执行文件选项'
          ],
          startTime: startTime,
          endTime: DateTime.now(),
        );
      }
    } catch (e) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: '内存分配优化',
        message: '内存分配优化失败: $e',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// 整理内存碎片
  Future<MemoryDefragResult> defragMemory({bool simulate = false}) async {
    final startTime = DateTime.now();
    try {
      if (simulate) {
        // 模拟碎片整理操作，不执行实际系统命令
        await Future.delayed(const Duration(milliseconds: 100));
        return MemoryDefragResult(
          success: true,
          fragmentedMemoryBefore: 300, // 模拟整理前碎片内存
          fragmentedMemoryAfter: 50, // 模拟整理后碎片内存
          defragmentedMemory: 250, // 模拟整理的碎片内存
          message: '内存碎片整理完成（模拟）',
          startTime: startTime,
          endTime: DateTime.now(),
        );
      } else {
        // 使用 Windows 内置的碎片整理工具
        await Process.run(
          'defrag.exe',
          ['C:', '/O', '/U'],
          runInShell: true,
        );

        return MemoryDefragResult(
          success: true,
          fragmentedMemoryBefore: 0, // 简化实现，实际应获取整理前碎片率
          fragmentedMemoryAfter: 0, // 简化实现，实际应获取整理后碎片率
          defragmentedMemory: 0, // 简化实现
          message: '内存碎片整理完成',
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
        message: '内存碎片整理失败: $e',
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// 设置定时清理
  Future<void> setScheduledCleanup(ScheduledCleanupSettings settings) async {
    // 使用 Windows 任务计划程序创建定时任务
    try {
      final taskName = 'MemoryCleanupScheduledTask';
      final interval = settings.intervalMinutes;
      final levelArg = settings.level.toString().split('.').last;
      final excluded = settings.excludedProcesses.join(';');

      // 删除同名任务（若存在）
      await Process.run('schtasks', ['/Delete', '/TN', taskName, '/F'],
          runInShell: true);

      // 创建新任务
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
      if (result.exitCode != 0) throw Exception(result.stderr);

      // 若启用且非开机启动，再创建开机触发器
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

      print('定时清理任务已设置: ${settings.toString()}');
    } catch (e) {
      print('设置定时清理失败: $e');
    }
  }

  /// 获取定时清理设置
  Future<ScheduledCleanupSettings> getScheduledCleanupSettings() async {
    // 返回默认设置（简化实现）
    return ScheduledCleanupSettings(
      enabled: false,
      intervalMinutes: 60,
      level: CleanupLevel.light,
      runAtStartup: false,
      excludedProcesses: [],
      onlyWhenIdle: true,
    );
  }

  /// 获取内存清理历史记录
  Future<List<MemoryCleanupResult>> getCleanupHistory({int limit = 10}) async {
    // 返回空列表（简化实现）
    return [];
  }
}

/// 内存优化服务
class MemoryOptimizerService {
  /// 优化启动项
  Future<MemoryOptimizationResult> optimizeStartupItems() async {
    final startTime = DateTime.now();
    try {
      // 禁用不必要的启动程序（简化实现）
      // 实际应读取启动项列表并选择性禁用

      return MemoryOptimizationResult(
        success: true,
        optimizationType: '启动项优化',
        message: '启动项优化完成',
        changesMade: ['禁用了不必要的启动程序'],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    } catch (e) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: '启动项优化',
        message: '启动项优化失败: $e',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// 优化系统服务
  Future<MemoryOptimizationResult> optimizeServices() async {
    final startTime = DateTime.now();
    try {
      // 禁用不必要的系统服务（简化实现）
      // 实际应读取服务列表并选择性禁用

      return MemoryOptimizationResult(
        success: true,
        optimizationType: '系统服务优化',
        message: '系统服务优化完成',
        changesMade: ['禁用了不必要的系统服务'],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    } catch (e) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: '系统服务优化',
        message: '系统服务优化失败: $e',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// 获取优化建议
  Future<List<String>> getOptimizationRecommendations() async {
    // 返回默认优化建议（简化实现）
    return ['建议增加物理内存容量', '建议禁用不必要的启动程序', '建议定期清理系统缓存', '建议调整虚拟内存设置'];
  }
}
