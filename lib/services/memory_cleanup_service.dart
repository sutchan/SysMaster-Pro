// 文件名:memory_cleanup_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-03
// 作者: Sut
// 描述: 内存清理鍜岀洃鎺湇鍔, 鐢簬监控内存使用鎯呭喌鍜屾墽琛屽唴瀛樻竻鐞嗘搷浣
import 'dart:async';
import 'dart:math';
import '../modules/log_manager.dart';
import '../models/cleanup_history.dart'
    show CleanupLevel, CleanupType, CleanupHistory;
import 'cleanup_history_service.dart';
import 'package:process_run/process_run.dart';

// 内存使用鎯呭喌类
class MemoryUsage {
  final int totalPhysical;
  final int freePhysical;
  final int usedPhysical;
  final int totalVirtual;
  final int freeVirtual;
  final int usedVirtual;
  // 鐗悊内存使用鐜囩櫨鍒嗘瘮
  double get physicalUsagePercent =>
      totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;
  // 铏氭嫙内存使用鐜囩櫨鍒嗘瘮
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
  // 创建绌虹殑 MemoryUsage 瀵硅薄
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
  // 鏍煎紡鍖栧瓧鑺傚灏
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

// 内存璇儏类
class MemoryDetails {
  final List<MemoryModule> memoryModules;
  MemoryDetails({required this.memoryModules});
  // 鎬荤墿鐞嗗唴瀛樺灏
  int get totalPhysicalMemory {
    return memoryModules.fold(0, (sum, module) => sum + module.capacity);
  }
}

// 内存模块类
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

// 进程内存鍗犵敤类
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

// 内存清理结果类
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

// 内存优化结果类
class MemoryOptimizationResult {
  final bool success;
  final String message;
  MemoryOptimizationResult({
    required this.success,
    required this.message,
  });
}

// 内存纰庣墖鏁寸悊结果类
class MemoryDefragResult {
  final bool success;
  final String message;
  MemoryDefragResult({
    required this.success,
    required this.message,
  });
}

// 瀹氭椂清理设置类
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

// 内存监控服务类
class MemoryMonitorService {
  static final MemoryMonitorService _instance =
      MemoryMonitorService._internal();
  // 宸巶鏋勯犲嚱鏁帮, 返回鍗曚緥实例
  factory MemoryMonitorService() {
    return _instance;
  }
  // 绉佹湁鏋勯犲嚱鏁
  MemoryMonitorService._internal();
  Timer? _monitorTimer;
  final StreamController<MemoryUsage> _memoryUsageStreamController =
      StreamController<MemoryUsage>.broadcast();
  // 鑾峰彇内存使用鎯呭喌
  Future<MemoryUsage> getMemoryUsage() async {
    try {
      // 使用 wmic 鍛戒护鑾峰彇内存信息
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
      LogManager().logError('鑾峰彇内存使用鎯呭喌错误: $e', 'MemoryMonitorService');
      return MemoryUsage.empty();
    }
  }

  // 鑾峰彇内存璇儏
  Future<MemoryDetails> getMemoryDetails() async {
    try {
      // 使用 wmic 鍛戒护鑾峰彇内存模块信息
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
      // 瑙瀽内存模块信息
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
      LogManager().logError('鑾峰彇内存璇儏错误: $e', 'MemoryMonitorService');
      return MemoryDetails(memoryModules: []);
    }
  }

  // 鑾峰彇进程内存鍗犵敤鍒楄
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage() async {
    try {
      // 使用 tasklist 鍛戒护鑾峰彇进程信息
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
        // 瑙瀽 CSV 琛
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
      // 鎸夊唴瀛樹娇鐢噺闄嶅簭鎺掑簭
      processMemoryList.sort((a, b) => b.memoryUsage.compareTo(a.memoryUsage));
      return processMemoryList;
    } catch (e) {
      LogManager().logError('鑾峰彇进程内存鍗犵敤错误: $e', 'MemoryMonitorService');
      return [];
    }
  }

  // 瑙瀽 CSV 琛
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

  // 寮濮嬬洃鎺唴瀛樹娇鐢儏鍐
  void startMonitoring({int interval = 1000}) {
    stopMonitoring();
    _monitorTimer =
        Timer.periodic(Duration(milliseconds: interval), (timer) async {
      final memoryUsage = await getMemoryUsage();
      _memoryUsageStreamController.add(memoryUsage);
    });
  }

  // 停止监控内存使用鎯呭喌
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  // 鑾峰彇内存使用鎯呭喌娴
  Stream<MemoryUsage> get memoryUsageStream {
    return _memoryUsageStreamController.stream;
  }

  // 释放璧勬簮
  void dispose() {
    stopMonitoring();
    _memoryUsageStreamController.close();
  }
}

// 内存清理服务类
class MemoryCleanupService {
  static final MemoryCleanupService _instance =
      MemoryCleanupService._internal();
  // 宸巶鏋勯犲嚱鏁帮, 返回鍗曚緥实例
  factory MemoryCleanupService() {
    return _instance;
  }
  // 绉佹湁鏋勯犲嚱鏁
  MemoryCleanupService._internal();
  // 清理内存
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level) async {
    try {
      final startTime = DateTime.now();
      final monitorService = MemoryMonitorService();
      final beforeUsage = await monitorService.getMemoryUsage();
      // 鏍规嵁清理级别鎵涓嶅悓鐨勬竻鐞嗘搷浣
      if (level == CleanupLevel.light) {
        // 蹇熸竻鐞
        await _quickCleanup();
      } else if (level == CleanupLevel.medium) {
        // 鏍囧噯清理
        await _mediumCleanup();
      } else {
        // 深度清理
        await _deepCleanup();
      }
      // 绛夊緟清理操作瀹屾垚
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
      // 保存清理历史记录
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: level,
        success: true,
        freedSpace: result.freedMemory,
        duration: result.duration,
        details:
            '清理鍓 ${MemoryUsage.formatSize(beforeUsage.usedPhysical)}, 清理 ${MemoryUsage.formatSize(afterUsage.usedPhysical)}',
      );
      await CleanupHistoryService().saveHistory(history);
      return result;
    } catch (e) {
      LogManager().logError('清理内存错误: $e', 'MemoryCleanupService');
      // 保存清理历史记录
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: level,
        success: false,
        freedSpace: 0,
        duration: Duration.zero,
        details: '清理错误: $e',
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

  // 生成鍞竴ID
  String _generateId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNumber = random.nextInt(10000);
    return '${timestamp}_$randomNumber';
  }

  // 蹇熸竻鐞嗗唴瀛
  Future<void> _quickCleanup() async {
    try {
      // 刷新DNS缂撳瓨
      await runExecutableArguments(
        'cmd',
        ['/c', 'ipconfig', '/flushdns'],
        runInShell: true,
      );
      // 鎵绌洪棽任务
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      LogManager().logInfo('蹇熸竻鐞嗗畬鎴', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('蹇熸竻鐞嗗璐熻 $e', 'MemoryCleanupService');
    }
  }

  // 鏍囧噯清理内存
  Future<void> _mediumCleanup() async {
    try {
      // 鍏堟墽琛屽揩閫熸竻鐞
      await _quickCleanup();
      // 释放系统璧勬簮
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      LogManager().logInfo('鏍囧噯清理瀹屾垚', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('鏍囧噯清理错误: $e', 'MemoryCleanupService');
    }
  }

  // 深度清理内存
  Future<void> _deepCleanup() async {
    try {
      // 鍏堟墽琛屽揩閫熸竻鐞
      await _quickCleanup();
      // 释放系统璧勬簮
      await runExecutableArguments(
        'wmic',
        ['OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      // 鎵绌洪棽任务
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      LogManager().logInfo('深度清理瀹屾垚', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('深度清理错误: $e', 'MemoryCleanupService');
    }
  }

  // 优化内存鍒嗛厤
  Future<MemoryOptimizationResult> optimizeMemoryAllocation() async {
    try {
      // 鍚敤鑷姩页面文件绠悊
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
      LogManager().logInfo('内存鍒嗛厤优化瀹屾垚', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: true,
        message: '内存鍒嗛厤优化鎴愬姛',
      );
    } catch (e) {
      LogManager().logError('内存鍒嗛厤优化错误: $e', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: false,
        message: '内存鍒嗛厤优化错误: $e',
      );
    }
  }

  // 内存纰庣墖鏁寸悊
  Future<MemoryDefragResult> defragMemory() async {
    try {
      // 杩愯磁盘纰庣墖鏁寸悊
      await runExecutableArguments(
        'cmd',
        ['/c', 'defrag', 'C:', '/O'],
        runInShell: true,
      );
      // 释放系统璧勬簮
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      // 鎵绌洪棽任务
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      LogManager().logInfo('内存纰庣墖鏁寸悊瀹屾垚', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: true,
        message: '内存纰庣墖鏁寸悊鎴愬姛',
      );
    } catch (e) {
      LogManager().logError('内存纰庣墖鏁寸悊错误: $e', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: false,
        message: '内存纰庣墖鏁寸悊错误: $e',
      );
    }
  }

  // 设置瀹氭椂清理
  void setScheduledCleanup(ScheduledCleanupSettings settings) {
    // 瀹氭椂清理设置实现
    LogManager().logInfo('瀹氭椂清理设置宸叉洿鏂 $settings', 'MemoryCleanupService');
  }
}
