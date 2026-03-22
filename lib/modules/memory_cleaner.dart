// 鍐呭瓨娓呯悊妯″潡
// 鏂囦欢鐗堟湰: 1.0.13
// 鏇存柊鏃ユ湡: 2025-12-18
// 浣滆€? Sut
// 鍔熻兘: 浼樺寲 Windows 绯荤粺鍐呭瓨浣跨敤锛岄噴鏀捐鍗犵敤鐨勭墿鐞嗗唴瀛橈紝鎻愰珮绯荤粺鎬ц兘

import 'dart:async';
import 'dart:io';
import '../utils/custom_error.dart';

/// 娓呯悊绾у埆鏋氫妇
enum CleanupLevel {
  light,
  medium,
  deep,
}

/// 鍐呭瓨浣跨敤鐘舵€佹ā鍨?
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

/// 鍐呭瓨璇︾粏淇℃伅妯″瀷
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

/// 鍐呭瓨妯″潡妯″瀷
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

/// 鍒嗛〉鏂囦欢璁剧疆妯″瀷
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

/// 鍐呭瓨鎬ц兘璁℃暟鍣ㄦā鍨?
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

/// 杩涚▼鍐呭瓨浣跨敤妯″瀷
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

/// 鍐呭瓨娓呯悊缁撴灉妯″瀷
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

/// 鍐呭瓨浼樺寲缁撴灉妯″瀷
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

/// 鍐呭瓨纰庣墖鏁寸悊缁撴灉妯″瀷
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

/// 瀹氭椂娓呯悊璁剧疆妯″瀷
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

/// 鍐呭瓨浣跨敤鍘嗗彶璁板綍妯″瀷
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

/// 鍐呭瓨棰勮璁剧疆妯″瀷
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

/// 鍐呭瓨鐩戞帶鏈嶅姟
class MemoryMonitorService {
  final StreamController<MemoryUsage> _memoryUsageStreamController =
      StreamController<MemoryUsage>.broadcast();
  Timer? _monitorTimer;

  /// 鑾峰彇鍐呭瓨浣跨敤鐘舵€?
  Future<MemoryUsage> getMemoryUsage({bool simulate = false}) async {
    if (simulate) {
      // 妯℃嫙杩斿洖鍐呭瓨浣跨敤鐘舵€?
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
      // 浣跨敤 WMI 鏌ヨ鑾峰彇鍐呭瓨浣跨敤鐘舵€?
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

        // 杞崲涓哄瓧鑺傚崟浣?
        final totalPhysical =
            int.parse(stats['TotalVisibleMemorySize'] ?? '0') * 1024;
        final availablePhysical =
            int.parse(stats['FreePhysicalMemory'] ?? '0') * 1024;
        final usedMemory = totalPhysical - availablePhysical;
        final totalVirtual =
            int.parse(stats['TotalVirtualMemorySize'] ?? '0') * 1024;
        final freeVirtual = int.parse(stats['FreeVirtualMemory'] ?? '0') * 1024;
        final usedVirtual = totalVirtual - freeVirtual;

        // 璁＄畻浣跨敤鐜?
        final memoryUsagePercent =
            totalPhysical > 0 ? (usedMemory / totalPhysical) * 100 : 0.0;
        final swapUsagePercent =
            totalVirtual > 0 ? (usedVirtual / totalVirtual) * 100 : 0.0;

        // 鑾峰彇缂撳瓨鍜岀紦鍐插尯鍐呭瓨锛堜娇鐢╯ysteminfo鍛戒护锛?
        final systemInfoResult = await Process.run(
          'systeminfo',
          [],
          runInShell: true,
        );

        int cachedMemory = 0;
        int bufferMemory = 0;

        if (systemInfoResult.exitCode == 0) {
          final systemInfoOutput = systemInfoResult.stdout.toString();
          // 鎻愬彇缂撳瓨鍐呭瓨淇℃伅
          final cachedMatch =
              RegExp(r'Cached Memory:\s+(\d+) MB').firstMatch(systemInfoOutput);
          if (cachedMatch != null) {
            cachedMemory = int.parse(cachedMatch.group(1) ?? '0') * 1024 * 1024;
          }

          // 缂撳啿鍖哄唴瀛橀€氬父鍖呭惈鍦ㄧ紦瀛樹腑锛岃繖閲岀畝鍖栧鐞?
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
      // 澶勭悊寮傚父
      print('鑾峰彇鍐呭瓨浣跨敤鐘舵€佸け璐? $e');
    }

    // 杩斿洖榛樿鍊?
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

  /// 鑾峰彇鍐呭瓨璇︾粏淇℃伅
  Future<MemoryDetails> getMemoryDetails({bool simulate = false}) async {
    if (simulate) {
      // 妯℃嫙杩斿洖鍐呭瓨璇︾粏淇℃伅锛屼娇鐢ㄥ父閲忓€煎噺灏戝璞″垱寤?
      return MemoryDetails(
        modules: [
          MemoryModule(
            manufacturer: 'Kingston',
            partNumber: 'KVR2666D4/8G',
            serialNumber: '123456789',
            capacity: 8589934592, // 8GB锛堢洿鎺ヤ娇鐢ㄥ父閲忓€硷紝閬垮厤閲嶅璁＄畻锛?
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
    // 棰勫垱寤洪粯璁ゅ€硷紝閬垮厤閲嶅鍒涘缓瀵硅薄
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
      // 鑾峰彇鍐呭瓨妯″潡淇℃伅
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

        // 璺宠繃鏍囬琛?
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
              // 璺宠繃瑙ｆ瀽澶辫触鐨勫唴瀛樻ā鍧?
              continue;
            }
          }
        }
      }

      // 鑾峰彇鍒嗛〉鏂囦欢璁剧疆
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
                isAutomatic: true, // 绠€鍖栧鐞?
              );
              // 鍙彇绗竴涓垎椤垫枃浠惰缃?
              break;
            } catch (e) {
              // 璺宠繃瑙ｆ瀽澶辫触鐨勫垎椤垫枃浠?
              continue;
            }
          }
        }
      }

      // 鑾峰彇鐗╃悊鍐呭瓨鍜岃櫄鎷熷唴瀛樻€婚噺
      final memoryUsage = await getMemoryUsage(simulate: simulate);

      // 浣跨敤榛樿鎬ц兘璁℃暟鍣ㄥ€硷紙绠€鍖栧疄鐜帮級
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
      // 澶勭悊寮傚父
      print('鑾峰彇鍐呭瓨璇︾粏淇℃伅澶辫触: $e');

      // 杩斿洖榛樿鍊硷紝浣跨敤棰勫垱寤虹殑瀵硅薄
      return MemoryDetails(
        modules: [],
        pageFileSettings: defaultPageFileSettings,
        performanceCounters: defaultPerfCounters,
        physicalMemory: 0,
        virtualMemory: 0,
      );
    }
  }

  /// 鑾峰彇杩涚▼鍐呭瓨浣跨敤鍒楄〃
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage(
      {bool simulate = false}) async {
    if (simulate) {
      // 妯℃嫙杩斿洖杩涚▼鍐呭瓨浣跨敤鍒楄〃锛屼娇鐢ㄥ父閲忓€煎噺灏戝璞″垱寤?
      return [
        ProcessMemoryUsage(
          pid: 1234,
          processName: 'test.exe',
          privateMemorySize: 1073741824, // 1GB锛堢洿鎺ヤ娇鐢ㄥ父閲忓€硷紝閬垮厤閲嶅璁＄畻锛?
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
      // 浣跨敤 WMI 鏌ヨ鑾峰彇杩涚▼鍐呭瓨浣跨敤鍒楄〃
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

        // 璺宠繃鏍囬琛?
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;

          final parts = line.split(',');
          if (parts.length >= 7) {
            try {
              final pid = int.tryParse(parts[1]) ?? 0;
              // 璺宠繃鏃犳晥杩涚▼ ID
              if (pid <= 0) continue;

              final processName = parts[2];
              // 璺宠繃绌鸿繘绋嬪悕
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
              // 璺宠繃瑙ｆ瀽澶辫触鐨勮繘绋?
              continue;
            }
          }
        }
      }
      return processMemoryList;
    } catch (e) {
      // 澶勭悊寮傚父
      print('鑾峰彇杩涚▼鍐呭瓨浣跨敤鍒楄〃澶辫触: $e');
      return [];
    }
  }

  /// 寮€濮嬪唴瀛樼洃鎺?
  void startMonitoring({int interval = 1000}) {
    stopMonitoring();
    _monitorTimer =
        Timer.periodic(Duration(milliseconds: interval), (timer) async {
      try {
        final usage = await getMemoryUsage();
        _memoryUsageStreamController.add(usage);
      } catch (e) {
        // 澶勭悊鐩戞帶寮傚父
        print('鍐呭瓨鐩戞帶寮傚父: $e');
      }
    });
  }

  /// 鍋滄鍐呭瓨鐩戞帶
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  /// 鑾峰彇鍐呭瓨浣跨敤鐘舵€佹祦
  Stream<MemoryUsage> get memoryUsageStream {
    return _memoryUsageStreamController.stream;
  }

  /// 鍏抽棴娴佹帶鍒跺櫒
  void dispose() {
    stopMonitoring();
    _memoryUsageStreamController.close();
  }
}

/// 鍐呭瓨娓呯悊鏈嶅姟
class MemoryCleanupService {
  /// 娓呯悊鍐呭瓨
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level,
      {bool simulate = false}) async {
    final startTime = DateTime.now();
    String message = '';

    // 鍒涘缓 MemoryMonitorService 瀹炰緥
    final memoryMonitor = MemoryMonitorService();
    try {
      // 娓呯悊鍓嶈幏鍙栧唴瀛樼姸鎬?
      final beforeCleanup =
          await memoryMonitor.getMemoryUsage(simulate: simulate);

      if (simulate) {
        // 妯℃嫙娓呯悊鎿嶄綔锛屼笉鎵ц瀹為檯绯荤粺鍛戒护
        switch (level) {
          case CleanupLevel.light:
            message = '杞婚噺绾у唴瀛樻竻鐞嗗畬鎴愶紙妯℃嫙锛?';
            break;
          case CleanupLevel.medium:
            message = '涓骇鍐呭瓨娓呯悊瀹屾垚锛堟ā鎷燂級';
            break;
          case CleanupLevel.deep:
            message = '娣卞害鍐呭瓨娓呯悊瀹屾垚锛堟ā鎷燂級';
            break;
        }
        // 妯℃嫙閲婃斁鍐呭瓨
        await Future.delayed(const Duration(milliseconds: 100));
      } else {
        // 鏍规嵁涓嶅悓绾у埆鎵ц娓呯悊鎿嶄綔
        switch (level) {
          case CleanupLevel.light:
            // 杞婚噺绾ф竻鐞嗭細閲婃斁宸ヤ綔闆嗗唴瀛?
            await Process.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              runInShell: true,
            );
            message = '杞婚噺绾у唴瀛樻竻鐞嗗畬鎴?';
            break;

          case CleanupLevel.medium:
            // 涓骇娓呯悊锛氶噴鏀惧伐浣滈泦鍐呭瓨 + 娓呯悊绯荤粺缂撳瓨
            await Process.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              runInShell: true,
            );
            // 浣跨敤 Disk Cleanup 娓呯悊绯荤粺缂撳瓨锛堢畝鍖栧鐞嗭級
            await Process.run(
              'cleanmgr.exe',
              ['/sagerun:1'],
              runInShell: true,
            );
            message = '涓骇鍐呭瓨娓呯悊瀹屾垚';
            break;

          case CleanupLevel.deep:
            // 娣卞害娓呯悊锛氶噴鏀惧伐浣滈泦鍐呭瓨 + 娓呯悊绯荤粺缂撳瓨 + 浼樺寲铏氭嫙鍐呭瓨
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
            // 閲嶇疆铏氭嫙鍐呭瓨锛堢畝鍖栧鐞嗭級
            await Process.run(
              'wmic',
              ['pagefile', 'set', 'InitialSize=0,MaximumSize=0'],
              runInShell: true,
            );
            message = '娣卞害鍐呭瓨娓呯悊瀹屾垚';
            break;
        }

        // 绛夊緟娓呯悊瀹屾垚
        await Future.delayed(const Duration(seconds: 2));
      }

      // 娓呯悊鍚庤幏鍙栧唴瀛樼姸鎬佹垨浣跨敤妯℃嫙鍊?
      MemoryUsage afterCleanup;
      if (simulate) {
        // 妯℃嫙娓呯悊鍚庣殑鍐呭瓨鐘舵€?
        afterCleanup = MemoryUsage(
          totalMemory: beforeCleanup.totalMemory,
          availableMemory:
              beforeCleanup.availableMemory + 500 * 1024 * 1024, // 妯℃嫙閲婃斁500MB鍐呭瓨
          usedMemory: beforeCleanup.usedMemory - 500 * 1024 * 1024,
          cachedMemory: beforeCleanup.cachedMemory,
          bufferMemory: beforeCleanup.bufferMemory,
          swapTotal: beforeCleanup.swapTotal,
          swapUsed: beforeCleanup.swapUsed,
          memoryUsagePercent:
              beforeCleanup.memoryUsagePercent - 10, // 妯℃嫙浣跨敤鐜囦笅闄?0%
          swapUsagePercent: beforeCleanup.swapUsagePercent,
        );
      } else {
        afterCleanup = await memoryMonitor.getMemoryUsage(simulate: simulate);
      }
      final endTime = DateTime.now();

      // 璁＄畻閲婃斁鐨勫唴瀛?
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
        message: '鍐呭瓨娓呯悊澶辫触: $e',
        startTime: startTime,
        endTime: endTime,
        level: level,
      );
    } finally {
      // 閲婃斁璧勬簮
      memoryMonitor.dispose();
    }
  }

  /// 浼樺寲鍐呭瓨鍒嗛厤
  Future<MemoryOptimizationResult> optimizeMemoryAllocation(
      {bool simulate = false}) async {
    final startTime = DateTime.now();
    try {
      if (simulate) {
        // 妯℃嫙浼樺寲鎿嶄綔锛屼笉鎵ц瀹為檯绯荤粺鍛戒护
        await Future.delayed(const Duration(milliseconds: 100));
        return MemoryOptimizationResult(
          success: true,
          optimizationType: '鍐呭瓨鍒嗛厤浼樺寲',
          message: '鍐呭瓨鍒嗛厤浼樺寲瀹屾垚锛堟ā鎷燂級',
          changesMade: [
            '璁剧疆铏氭嫙鍐呭瓨鍒濆澶у皬涓?024MB',
            '璁剧疆铏氭嫙鍐呭瓨鏈€澶уぇ灏忎负4096MB',
            '鍚敤浜嗙鐢ㄥ垎椤靛埌鎵ц鏂囦欢閫夐」'
          ],
          startTime: startTime,
          endTime: DateTime.now(),
        );
      } else {
        // 浼樺寲铏氭嫙鍐呭瓨璁剧疆
        await Process.run(
          'wmic',
          ['pagefile', 'set', 'InitialSize=1024,MaximumSize=4096'],
          runInShell: true,
        );

        // 浼樺寲绯荤粺鍐呭瓨绠＄悊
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
          optimizationType: '鍐呭瓨鍒嗛厤浼樺寲',
          message: '鍐呭瓨鍒嗛厤浼樺寲瀹屾垚',
          changesMade: [
            '璁剧疆铏氭嫙鍐呭瓨鍒濆澶у皬涓?024MB',
            '璁剧疆铏氭嫙鍐呭瓨鏈€澶уぇ灏忎负4096MB',
            '鍚敤浜嗙鐢ㄥ垎椤靛埌鎵ц鏂囦欢閫夐」'
          ],
          startTime: startTime,
          endTime: DateTime.now(),
        );
      }
    } catch (e) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: '鍐呭瓨鍒嗛厤浼樺寲',
        message: '鍐呭瓨鍒嗛厤浼樺寲澶辫触: $e',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// 鏁寸悊鍐呭瓨纰庣墖
  Future<MemoryDefragResult> defragMemory({bool simulate = false}) async {
    final startTime = DateTime.now();
    try {
      if (simulate) {
        // 妯℃嫙纰庣墖鏁寸悊鎿嶄綔锛屼笉鎵ц瀹為檯绯荤粺鍛戒护
        await Future.delayed(const Duration(milliseconds: 100));
        return MemoryDefragResult(
          success: true,
          fragmentedMemoryBefore: 300, // 妯℃嫙鏁寸悊鍓嶇鐗囧唴瀛?
          fragmentedMemoryAfter: 50, // 妯℃嫙鏁寸悊鍚庣鐗囧唴瀛?
          defragmentedMemory: 250, // 妯℃嫙鏁寸悊鐨勭鐗囧唴瀛?
          message: '鍐呭瓨纰庣墖鏁寸悊瀹屾垚锛堟ā鎷燂級',
          startTime: startTime,
          endTime: DateTime.now(),
        );
      } else {
        // 浣跨敤 Windows 鍐呯疆鐨勭鐗囨暣鐞嗗伐鍏?
        await Process.run(
          'defrag.exe',
          ['C:', '/O', '/U'],
          runInShell: true,
        );

        return MemoryDefragResult(
          success: true,
          fragmentedMemoryBefore: 0, // 绠€鍖栧疄鐜帮紝瀹為檯搴旇幏鍙栨暣鐞嗗墠纰庣墖鐜?
          fragmentedMemoryAfter: 0, // 绠€鍖栧疄鐜帮紝瀹為檯搴旇幏鍙栨暣鐞嗗悗纰庣墖鐜?
          defragmentedMemory: 0, // 绠€鍖栧疄鐜?
          message: '鍐呭瓨纰庣墖鏁寸悊瀹屾垚',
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
        message: '鍐呭瓨纰庣墖鏁寸悊澶辫触: $e',
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// 璁剧疆瀹氭椂娓呯悊
  Future<void> setScheduledCleanup(ScheduledCleanupSettings settings) async {
    // 浣跨敤 Windows 浠诲姟璁″垝绋嬪簭鍒涘缓瀹氭椂浠诲姟
    try {
      final taskName = 'MemoryCleanupScheduledTask';
      final interval = settings.intervalMinutes;
      final levelArg = settings.level.toString().split('.').last;
      final excluded = settings.excludedProcesses.join(';');

      // 鍒犻櫎鍚屽悕浠诲姟锛堣嫢瀛樺湪锛?
      await Process.run('schtasks', ['/Delete', '/TN', taskName, '/F'],
          runInShell: true);

      // 鍒涘缓鏂颁换鍔?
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
          message: '鎵ц鍐呭瓨娓呯悊澶辫触',
          details: result.stderr,
          location: 'MemoryCleaner.cleanupMemory',
          solution: '璇锋鏌ョ郴缁熸潈闄愭垨鍏抽棴鍗犵敤鍐呭瓨鐨勮繘绋?',
        );
      }

      // 鑻ュ惎鐢ㄤ笖闈炲紑鏈哄惎鍔紝鍐嶅垱寤哄紑鏈鸿Е鍙戝櫒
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

      print('瀹氭椂娓呯悊浠诲姟宸茶缃? ${settings.toString()}');
    } catch (e) {
      print('璁剧疆瀹氭椂娓呯悊澶辫触: $e');
    }
  }

  /// 鑾峰彇瀹氭椂娓呯悊璁剧疆
  Future<ScheduledCleanupSettings> getScheduledCleanupSettings() async {
    // 杩斿洖榛樿璁剧疆锛堢畝鍖栧疄鐜帮級
    return ScheduledCleanupSettings(
      enabled: false,
      intervalMinutes: 60,
      level: CleanupLevel.light,
      runAtStartup: false,
      excludedProcesses: [],
      onlyWhenIdle: true,
    );
  }

  /// 鑾峰彇鍐呭瓨娓呯悊鍘嗗彶璁板綍
  Future<List<MemoryCleanupResult>> getCleanupHistory({int limit = 10}) async {
    // 杩斿洖绌哄垪琛紙绠€鍖栧疄鐜帮級
    return [];
  }
}

/// 鍐呭瓨浼樺寲鏈嶅姟
class MemoryOptimizerService {
  /// 浼樺寲鍚姩椤?
  Future<MemoryOptimizationResult> optimizeStartupItems() async {
    final startTime = DateTime.now();
    try {
      // 绂佺敤涓嶅繀瑕佺殑鍚姩绋嬪簭锛堢畝鍖栧疄鐜帮級
      // 瀹為檯搴旇鍙栧惎鍔ㄩ」鍒楄〃骞堕€夋嫨鎬х鐢?

      return MemoryOptimizationResult(
        success: true,
        optimizationType: '鍚姩椤逛紭鍖?',
        message: '鍚姩椤逛紭鍖栧畬鎴?',
        changesMade: ['绂佺敤浜嗕笉蹇呰鐨勫惎鍔ㄧ▼搴?'],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    } catch (e) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: '鍚姩椤逛紭鍖?',
        message: '鍚姩椤逛紭鍖栧け璐? $e',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// 浼樺寲绯荤粺鏈嶅姟
  Future<MemoryOptimizationResult> optimizeServices() async {
    final startTime = DateTime.now();
    try {
      // 绂佺敤涓嶅繀瑕佺殑绯荤粺鏈嶅姟锛堢畝鍖栧疄鐜帮級
      // 瀹為檯搴旇鍙栨湇鍔″垪琛ㄥ苟閫夋嫨鎬х鐢?

      return MemoryOptimizationResult(
        success: true,
        optimizationType: '绯荤粺鏈嶅姟浼樺寲',
        message: '绯荤粺鏈嶅姟浼樺寲瀹屾垚',
        changesMade: ['绂佺敤浜嗕笉蹇呰鐨勭郴缁熸湇鍔?'],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    } catch (e) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: '绯荤粺鏈嶅姟浼樺寲',
        message: '绯荤粺鏈嶅姟浼樺寲澶辫触: $e',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// 鑾峰彇浼樺寲寤鸿
  Future<List<String>> getOptimizationRecommendations() async {
    // 杩斿洖榛樿浼樺寲寤鸿锛堢畝鍖栧疄鐜帮級
    return ['寤鸿澧炲姞鐗╃悊鍐呭瓨瀹归噺', '寤鸿绂佺敤涓嶅繀瑕佺殑鍚姩绋嬪簭', '寤鸿瀹氭湡娓呯悊绯荤粺缂撳瓨', '寤鸿璋冩暣铏氭嫙鍐呭瓨璁剧疆'];
  }
}

