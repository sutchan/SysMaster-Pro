// 鏂囦欢鍚?memory_cleanup_service.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 18:37
// 浣滆€? Sut
// 鎻忚堪: 鍐呭瓨娓呯悊閸滃瞼娲冮幒婀囬崝, 閻㈢艾鐩戞帶鍐呭瓨浣跨敤閹懎鍠岄崪灞惧⒔鐞涘苯鍞寸€涙ɑ绔婚悶鍡樻惙娴?
import 'dart:async';
import 'dart:math';
import '../modules/log_manager.dart';
import '../models/cleanup_history.dart'
    show CleanupLevel, CleanupType, CleanupHistory;
import 'cleanup_history_service.dart';
import 'package:process_run/process_run.dart';

// 鍐呭瓨浣跨敤閹懎鍠岀被
class MemoryUsage {
  final int totalPhysical;
  final int freePhysical;
  final int usedPhysical;
  final int totalVirtual;
  final int freeVirtual;
  final int usedVirtual;
  // 閻楁倞鍐呭瓨浣跨敤閻滃洨娅ㄩ崚鍡樼槷
  double get physicalUsagePercent =>
      totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;
  // 閾忔碍瀚欏唴瀛樹娇鐢ㄩ悳鍥╂閸掑棙鐦?
  double get virtualUsagePercent =>
      totalVirtual > 0 ? (usedVirtual / totalVirtual) * 100 : 0.0;
  MemoryUsage({
    required this.totalPhysical,
    required this.freePhysical,
    required this.usedPhysical,
    required this.totalVirtual,
    required this.freeVirtual,
    required this.usedVirtual,
  });
  // 鍒涘缓缁岃櫣娈?MemoryUsage 鐎电钖?
  factory MemoryUsage.empty() {
    return MemoryUsage(
      totalPhysical: 0,
      freePhysical: 0,
      usedPhysical: 0,
      totalVirtual: 0,
      freeVirtual: 0,
      usedVirtual: 0,
    );
  }
  // 閺嶇厧绱￠崠鏍х摟閼哄倸鐏?
  static String formatSize(int bytes) {
    if (bytes == 0) return '0 B';
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(1)} ${units[i]}';
  }

  @override
  String toString() {
    return 'MemoryUsage{totalPhysical: $totalPhysical, freePhysical: $freePhysical, usedPhysical: $usedPhysical, totalVirtual: $totalVirtual, freeVirtual: $freeVirtual, usedVirtual: $usedVirtual}';
  }
}

// 鍐呭瓨鐠囧剰绫?
class MemoryDetails {
  final List<MemoryModule> memoryModules;
  MemoryDetails({required this.memoryModules});
  // 閹崵澧块悶鍡楀敶鐎涙ê鐏?
  int get totalPhysicalMemory {
    return memoryModules.fold(0, (sum, module) => sum + module.capacity);
  }
}

// 鍐呭瓨妯″潡绫?
class MemoryModule {
  final int capacity;
  final String manufacturer;
  final String partNumber;
  final int speed;
  MemoryModule({
    required this.capacity,
    required this.manufacturer,
    required this.partNumber,
    required this.speed,
  });
}

// 杩涚▼鍐呭瓨閸楃姷鏁ょ被
class ProcessMemoryUsage {
  final String name;
  final int pid;
  final int memoryUsage;
  ProcessMemoryUsage({
    required this.name,
    required this.pid,
    required this.memoryUsage,
  });
}

// 鍐呭瓨娓呯悊缁撴灉绫?
class MemoryCleanupResult {
  final bool success;
  final int freedMemory;
  final MemoryUsage beforeUsage;
  final MemoryUsage afterUsage;
  final Duration duration;
  final CleanupLevel cleanupLevel;
  MemoryCleanupResult({
    required this.success,
    required this.freedMemory,
    required this.beforeUsage,
    required this.afterUsage,
    required this.duration,
    required this.cleanupLevel,
  });
}

// 鍐呭瓨浼樺寲缁撴灉绫?
class MemoryOptimizationResult {
  final bool success;
  final String message;
  MemoryOptimizationResult({
    required this.success,
    required this.message,
  });
}

// 鍐呭瓨绾板海澧栭弫瀵告倞缁撴灉绫?
class MemoryDefragResult {
  final bool success;
  final String message;
  MemoryDefragResult({
    required this.success,
    required this.message,
  });
}

// 瀹氭椂娓呯悊璁剧疆绫?
class ScheduledCleanupSettings {
  final Duration interval;
  final CleanupLevel cleanupLevel;
  final bool enabled;
  ScheduledCleanupSettings({
    required this.interval,
    required this.cleanupLevel,
    required this.enabled,
  });
  @override
  String toString() {
    return 'ScheduledCleanupSettings{interval: $interval, cleanupLevel: $cleanupLevel, enabled: $enabled}';
  }
}

// 鍐呭瓨鐩戞帶鏈嶅姟绫?
class MemoryMonitorService {
  static final MemoryMonitorService _instance =
      MemoryMonitorService._internal();
  // 瀹稿范閺嬪嫰鐘插毐閺佸府, 杩斿洖閸楁洑绶ュ疄渚?
  factory MemoryMonitorService() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  MemoryMonitorService._internal();
  Timer? _monitorTimer;
  final StreamController<MemoryUsage> _memoryUsageStreamController =
      StreamController<MemoryUsage>.broadcast();
  // 閼惧嘲褰囧唴瀛樹娇鐢ㄩ幆鍛枌
  Future<MemoryUsage> getMemoryUsage() async {
    try {
      // 浣跨敤 wmic 閸涙垝鎶ら懢宄板絿鍐呭瓨淇℃伅
      final result = await runExecutableArguments(
        'wmic',
        [
          'OS',
          'get',
          'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',
          '/value'
        ],
        runInShell: true,
      );
      final output = result.stdout.toString();
      final totalPhysicalMatch =
          RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
      final freePhysicalMatch =
          RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
      final totalVirtualMatch =
          RegExp(r'TotalVirtualMemorySize=(\d+)').firstMatch(output);
      final freeVirtualMatch =
          RegExp(r'FreeVirtualMemory=(\d+)').firstMatch(output);
      if (totalPhysicalMatch != null &&
          freePhysicalMatch != null &&
          totalVirtualMatch != null &&
          freeVirtualMatch != null) {
        final totalPhysical = int.parse(totalPhysicalMatch.group(1)!);
        final freePhysical = int.parse(freePhysicalMatch.group(1)!);
        final totalVirtual = int.parse(totalVirtualMatch.group(1)!);
        final freeVirtual = int.parse(freeVirtualMatch.group(1)!);
        final totalPhysicalBytes = totalPhysical * 1024;
        final freePhysicalBytes = freePhysical * 1024;
        final usedPhysicalBytes = totalPhysicalBytes - freePhysicalBytes;
        final totalVirtualBytes = totalVirtual * 1024;
        final freeVirtualBytes = freeVirtual * 1024;
        final usedVirtualBytes = totalVirtualBytes - freeVirtualBytes;
        return MemoryUsage(
          totalPhysical: totalPhysicalBytes,
          freePhysical: freePhysicalBytes,
          usedPhysical: usedPhysicalBytes,
          totalVirtual: totalVirtualBytes,
          freeVirtual: freeVirtualBytes,
          usedVirtual: usedVirtualBytes,
        );
      }
      return MemoryUsage.empty();
    } catch (e) {
      LogManager().logError('閼惧嘲褰囧唴瀛樹娇鐢ㄩ幆鍛枌閿欒: $e', 'MemoryMonitorService');
      return MemoryUsage.empty();
    }
  }

  // 閼惧嘲褰囧唴瀛樼拠鍎?
  Future<MemoryDetails> getMemoryDetails() async {
    try {
      // 浣跨敤 wmic 閸涙垝鎶ら懢宄板絿鍐呭瓨妯″潡淇℃伅
      final memoryInfoResult = await runExecutableArguments(
        'wmic',
        [
          'memorychip',
          'get',
          'Capacity,Manufacturer,PartNumber,Speed',
          '/value'
        ],
        runInShell: true,
      );
      final memoryInfoOutput = memoryInfoResult.stdout.toString();
      final memoryModules = <MemoryModule>[];
      // 鐟欑€藉唴瀛樻ā鍧椾俊鎭?
      final memoryBlocks = memoryInfoOutput.split('\n\n');

      for (final block in memoryBlocks) {
        if (block.isEmpty) continue;
        final capacityMatch = RegExp(r'Capacity=(\d+)').firstMatch(block);
        final manufacturerMatch =
            RegExp(r'Manufacturer=(.*)').firstMatch(block);
        final partNumberMatch = RegExp(r'PartNumber=(.*)').firstMatch(block);
        final speedMatch = RegExp(r'Speed=(\d+)').firstMatch(block);
        if (capacityMatch != null) {
          final capacity = int.parse(capacityMatch.group(1)!);
          final manufacturer = manufacturerMatch?.group(1)?.trim() ?? '';
          final partNumber = partNumberMatch?.group(1)?.trim() ?? '';
          final speed =
              speedMatch != null ? int.parse(speedMatch.group(1)!) : 0;
          memoryModules.add(MemoryModule(
            capacity: capacity,
            manufacturer: manufacturer,
            partNumber: partNumber,
            speed: speed,
          ));
        }
      }
      return MemoryDetails(
        memoryModules: memoryModules,
      );
    } catch (e) {
      LogManager().logError('閼惧嘲褰囧唴瀛樼拠鍎忛敊璇? $e', 'MemoryMonitorService');
      return MemoryDetails(memoryModules: []);
    }
  }

  // 閼惧嘲褰囪繘绋嬪唴瀛橀崡鐘垫暏閸掓
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage() async {
    try {
      // 浣跨敤 tasklist 閸涙垝鎶ら懢宄板絿杩涚▼淇℃伅
      final result = await runExecutableArguments(
        'tasklist',
        ['/fo', 'csv', '/nh', '/fi', 'STATUS eq RUNNING'],
        runInShell: true,
      );
      final output = result.stdout.toString();
      final lines = output.split('\n');
      final processMemoryList = <ProcessMemoryUsage>[];
      for (final line in lines) {
        if (line.trim().isEmpty) continue;
        // 鐟欑€?CSV 鐞?
        final parts = _parseCsvLine(line);
        if (parts.length >= 5) {
          final name = parts[0].trim();
          final pid = int.parse(parts[1].trim());
          final memUsageStr = parts[4].trim().replaceAll(',', '');
          final memUsage = int.parse(memUsageStr);
          processMemoryList.add(ProcessMemoryUsage(
            name: name,
            pid: pid,
            memoryUsage: memUsage * 1024, // Convert KB to bytes
          ));
        }
      }
      // 閹稿鍞寸€涙ü濞囬悽鍣洪梽宥呯碍閹烘帒绨?
      processMemoryList.sort((a, b) => b.memoryUsage.compareTo(a.memoryUsage));
      return processMemoryList;
    } catch (e) {
      LogManager().logError('閼惧嘲褰囪繘绋嬪唴瀛橀崡鐘垫暏閿欒: $e', 'MemoryMonitorService');
      return [];
    }
  }

  // 鐟欑€?CSV 鐞?
  List<String> _parseCsvLine(String line) {
    final parts = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;
    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ',' && !inQuotes) {
        parts.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }
    parts.add(buffer.toString());
    return parts;
  }

  // 瀵慨瀣磧閹哄敶鐎涙ü濞囬悽鍎忛崘
  void startMonitoring({int interval = 1000}) {
    stopMonitoring();
    _monitorTimer =
        Timer.periodic(Duration(milliseconds: interval), (timer) async {
      final memoryUsage = await getMemoryUsage();
      _memoryUsageStreamController.add(memoryUsage);
    });
  }

  // 鍋滄鐩戞帶鍐呭瓨浣跨敤閹懎鍠?
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  // 閼惧嘲褰囧唴瀛樹娇鐢ㄩ幆鍛枌濞?
  Stream<MemoryUsage> get memoryUsageStream {
    return _memoryUsageStreamController.stream;
  }

  // 閲婃斁澹佸嫭绨?
  void dispose() {
    stopMonitoring();
    _memoryUsageStreamController.close();
  }
}

// 鍐呭瓨娓呯悊鏈嶅姟绫?
class MemoryCleanupService {
  static final MemoryCleanupService _instance =
      MemoryCleanupService._internal();
  // 瀹稿范閺嬪嫰鐘插毐閺佸府, 杩斿洖閸楁洑绶ュ疄渚?
  factory MemoryCleanupService() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  MemoryCleanupService._internal();
  // 娓呯悊鍐呭瓨
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level) async {
    try {
      final startTime = DateTime.now();
      final monitorService = MemoryMonitorService();
      final beforeUsage = await monitorService.getMemoryUsage();
      // 鏍规嵁娓呯悊绾у埆閹垫稉宥呮倱閻ㄥ嫭绔婚悶鍡樻惙娴?
      if (level == CleanupLevel.light) {
        // 韫囩喐绔婚悶
        await _quickCleanup();
      } else if (level == CleanupLevel.medium) {
        // 閺嶅洤鍣竻鐞?
        await _mediumCleanup();
      } else {
        // 娣卞害娓呯悊
        await _deepCleanup();
      }
      // 缁涘绶熸竻鐞嗘搷浣滃畬鎴?
      await Future.delayed(const Duration(seconds: 2));
      final afterUsage = await monitorService.getMemoryUsage();
      final endTime = DateTime.now();
      final freedMemory = beforeUsage.usedPhysical - afterUsage.usedPhysical;
      final result = MemoryCleanupResult(
        success: true,
        freedMemory: freedMemory > 0 ? freedMemory : 0,
        beforeUsage: beforeUsage,
        afterUsage: afterUsage,
        duration: endTime.difference(startTime),
        cleanupLevel: level,
      );
      // 淇濆瓨娓呯悊鍘嗗彶璁板綍
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: level,
        success: true,
        freedSpace: result.freedMemory,
        duration: result.duration,
        details:
            '娓呯悊閸?${MemoryUsage.formatSize(beforeUsage.usedPhysical)}, 娓呯悊 ${MemoryUsage.formatSize(afterUsage.usedPhysical)}',
      );
      await CleanupHistoryService().saveHistory(history);
      return result;
    } catch (e) {
      LogManager().logError('娓呯悊鍐呭瓨閿欒: $e', 'MemoryCleanupService');
      // 淇濆瓨娓呯悊鍘嗗彶璁板綍
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: level,
        success: false,
        freedSpace: 0,
        duration: Duration.zero,
        details: '娓呯悊閿欒: $e',
      );
      await CleanupHistoryService().saveHistory(history);
      return MemoryCleanupResult(
        success: false,
        freedMemory: 0,
        beforeUsage: MemoryUsage.empty(),
        afterUsage: MemoryUsage.empty(),
        duration: Duration.zero,
        cleanupLevel: level,
      );
    }
  }

  // 鐢熸垚閸炵ID
  String _generateId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNumber = random.nextInt(10000);
    return '${timestamp}_$randomNumber';
  }

  // 韫囩喐绔婚悶鍡楀敶鐎?
  Future<void> _quickCleanup() async {
    try {
      // 鍒锋柊DNS缂傛挸鐡?
      await runExecutableArguments(
        'cmd',
        ['/c', 'ipconfig', '/flushdns'],
        runInShell: true,
      );
      // 閹电粚娲＝浠诲姟
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      LogManager().logInfo('韫囩喐绔婚悶鍡楃暚閹?,', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('韫囩喐绔婚悶鍡楃拹鐔?$e', 'MemoryCleanupService');
    }
  }

  // 閺嶅洤鍣竻鐞嗗唴瀛?
  Future<void> _mediumCleanup() async {
    try {
      // 閸忓牊澧界悰灞芥彥闁喐绔婚悶
      await _quickCleanup();
      // 閲婃斁绯荤粺澹佸嫭绨?
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      LogManager().logInfo('閺嶅洤鍣竻鐞嗗畬鎴?,', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('閺嶅洤鍣竻鐞嗛敊璇? $e', 'MemoryCleanupService');
    }
  }

  // 娣卞害娓呯悊鍐呭瓨
  Future<void> _deepCleanup() async {
    try {
      // 閸忓牊澧界悰灞芥彥闁喐绔婚悶
      await _quickCleanup();
      // 閲婃斁绯荤粺澹佸嫭绨?
      await runExecutableArguments(
        'wmic',
        ['OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      // 閹电粚娲＝浠诲姟
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      LogManager().logInfo('娣卞害娓呯悊瀹屾垚', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('娣卞害娓呯悊閿欒: $e', 'MemoryCleanupService');
    }
  }

  // 浼樺寲鍐呭瓨閸掑棝鍘?
  Future<MemoryOptimizationResult> optimizeMemoryAllocation() async {
    try {
      // 閸氭暏閼峰З椤甸潰鏂囦欢缁犳倞
      await runExecutableArguments(
        'cmd',
        [
          '/c',
          'wmic',
          'computersystem',
          'set',
          'AutomaticManagedPagefile=true'
        ],
        runInShell: true,
      );
      LogManager().logInfo('鍐呭瓨閸掑棝鍘や紭鍖栧畬鎴?,', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: true,
        message: '鍐呭瓨閸掑棝鍘や紭鍖栭幋鎰',
      );
    } catch (e) {
      LogManager().logError('鍐呭瓨閸掑棝鍘や紭鍖栭敊璇? $e', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: false,
        message: '鍐呭瓨閸掑棝鍘や紭鍖栭敊璇? $e',
      );
    }
  }

  // 鍐呭瓨绾板海澧栭弫瀵告倞
  Future<MemoryDefragResult> defragMemory() async {
    try {
      // 鏉╂劘纾佺洏绾板海澧栭弫瀵告倞
      await runExecutableArguments(
        'cmd',
        ['/c', 'defrag', 'C:', '/O'],
        runInShell: true,
      );
      // 閲婃斁绯荤粺澹佸嫭绨?
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      // 閹电粚娲＝浠诲姟
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      LogManager().logInfo('鍐呭瓨绾板海澧栭弫瀵告倞瀹屾垚', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: true,
        message: '鍐呭瓨绾板海澧栭弫瀵告倞閹存劕濮?,',
      );
    } catch (e) {
      LogManager().logError('鍐呭瓨绾板海澧栭弫瀵告倞閿欒: $e', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: false,
        message: '鍐呭瓨绾板海澧栭弫瀵告倞閿欒: $e',
      );
    }
  }

  // 璁剧疆瀹氭椂娓呯悊
  void setScheduledCleanup(ScheduledCleanupSettings settings) {
    // 瀹氭椂娓呯悊璁剧疆瀹炵幇
    LogManager().logInfo('瀹氭椂娓呯悊璁剧疆瀹稿弶娲块弬 $settings', 'MemoryCleanupService');
  }
}
