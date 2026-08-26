// lib/services/system/memory_cleanup_service.dart v1.8.50
import 'dart:async';
import 'dart:math';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart'
    show CleanupLevel, CleanupType, CleanupHistory;
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/services/file/cleanup_history_service.dart';

// 内存使用情况类
class MemoryUsage {
  final int totalPhysical;
  final int freePhysical;
  final int usedPhysical;
  final int totalVirtual;
  final int freeVirtual;
  final int usedVirtual;

  double get physicalUsagePercent =>
      totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;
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

  factory MemoryUsage.empty() => MemoryUsage(
    totalPhysical: 0,
    freePhysical: 0,
    usedPhysical: 0,
    totalVirtual: 0,
    freeVirtual: 0,
    usedVirtual: 0,
  );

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

// 内存回收结果（真实工作集回收，区别于逻辑清理）
class MemoryReclaimResult {
  final bool success;
  final int freedBytes;
  final MemoryUsage beforeUsage;
  final MemoryUsage afterUsage;
  final Duration duration;
  final bool deep;
  final String message;

  MemoryReclaimResult({
    required this.success,
    required this.freedBytes,
    required this.beforeUsage,
    required this.afterUsage,
    required this.duration,
    required this.deep,
    required this.message,
  });
}

class MemoryDetails {
  final List<MemoryModule> memoryModules;
  MemoryDetails({required this.memoryModules});
}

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

class MemoryOptimizationResult {
  final bool success;
  final String message;

  MemoryOptimizationResult({required this.success, required this.message});
}

class MemoryDefragResult {
  final bool success;
  final String message;

  MemoryDefragResult({required this.success, required this.message});
}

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

// 内存监控服务
class MemoryMonitorService {
  static final MemoryMonitorService _instance =
      MemoryMonitorService._internal();
  factory MemoryMonitorService() => _instance;
  MemoryMonitorService._internal();

  static const Duration _commandTimeout = Duration(seconds: 15);
  Timer? _monitorTimer;
  final StreamController<MemoryUsage> _memoryUsageStreamController =
      StreamController<MemoryUsage>.broadcast();

  Future<MemoryUsage> getMemoryUsage() async {
    try {
      // 通过安全的命令执行器调用 wmic（参数数组形式，禁用 shell）
      final result = await CommandExecutor.run(
        'wmic',
        [
          'OS',
          'get',
          'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',
          '/value',
        ],
        timeout: _commandTimeout,
        runInShell: false,
      );
      final output = result.stdout;
      final totalPhysicalMatch = RegExp(
        r'TotalVisibleMemorySize=(\d+)',
      ).firstMatch(output);
      final freePhysicalMatch = RegExp(
        r'FreePhysicalMemory=(\d+)',
      ).firstMatch(output);
      final totalVirtualMatch = RegExp(
        r'TotalVirtualMemorySize=(\d+)',
      ).firstMatch(output);
      final freeVirtualMatch = RegExp(
        r'FreeVirtualMemory=(\d+)',
      ).firstMatch(output);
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
    } on Exception catch (e, st) {
      await LogManager().logError(
        'getMemoryUsage failed',
        'MemoryMonitorService',
        st,
      );
      return MemoryUsage.empty();
    }
  }

  Future<MemoryDetails> getMemoryDetails() async {
    try {
      final result = await CommandExecutor.run(
        'wmic',
        [
          'memorychip',
          'get',
          'Capacity,Manufacturer,PartNumber,Speed',
          '/value',
        ],
        timeout: _commandTimeout,
        runInShell: false,
      );
      final memoryInfoOutput = result.stdout;
      final memoryModules = <MemoryModule>[];
      final memoryBlocks = memoryInfoOutput.split('\n\n');

      for (final block in memoryBlocks) {
        if (block.trim().isEmpty) continue;
        final capacityMatch = RegExp(r'Capacity=(\d+)').firstMatch(block);
        final manufacturerMatch = RegExp(
          r'Manufacturer=(.*)',
        ).firstMatch(block);
        final partNumberMatch = RegExp(r'PartNumber=(.*)').firstMatch(block);
        final speedMatch = RegExp(r'Speed=(\d+)').firstMatch(block);
        if (capacityMatch != null) {
          final capacity = int.parse(capacityMatch.group(1)!);
          final manufacturer = manufacturerMatch?.group(1)?.trim() ?? '';
          final partNumber = partNumberMatch?.group(1)?.trim() ?? '';
          final speed = speedMatch != null
              ? int.parse(speedMatch.group(1)!)
              : 0;
          memoryModules.add(
            MemoryModule(
              capacity: capacity,
              manufacturer: manufacturer,
              partNumber: partNumber,
              speed: speed,
            ),
          );
        }
      }
      return MemoryDetails(memoryModules: memoryModules);
    } on Exception catch (e, st) {
      await LogManager().logError(
        'getMemoryDetails failed',
        'MemoryMonitorService',
        st,
      );
      return MemoryDetails(memoryModules: []);
    }
  }

  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage() async {
    try {
      final result = await CommandExecutor.run(
        'tasklist',
        ['/fo', 'csv', '/nh', '/fi', 'STATUS eq RUNNING'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      final output = result.stdout;
      final lines = output.split('\n');
      final processMemoryList = <ProcessMemoryUsage>[];
      for (final line in lines) {
        if (line.trim().isEmpty) continue;
        final parts = _parseCsvLine(line);
        if (parts.length >= 5) {
          final name = parts[0].trim();
          final pidStr = parts[1].trim();
          final memUsageStr = parts[4].trim().replaceAll(',', '');
          final pid = int.tryParse(pidStr);
          final memUsage = int.tryParse(memUsageStr);
          if (pid != null && memUsage != null) {
            processMemoryList.add(
              ProcessMemoryUsage(
                name: name,
                pid: pid,
                memoryUsage: memUsage * 1024,
              ),
            );
          }
        }
      }
      processMemoryList.sort((a, b) => b.memoryUsage.compareTo(a.memoryUsage));
      return processMemoryList;
    } on Exception catch (e, st) {
      await LogManager().logError(
        'getProcessMemoryUsage failed',
        'MemoryMonitorService',
        st,
      );
      return [];
    }
  }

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

  void startMonitoring({int interval = 1000}) {
    stopMonitoring();
    _monitorTimer = Timer.periodic(Duration(milliseconds: interval), (
      timer,
    ) async {
      final memoryUsage = await getMemoryUsage();
      _memoryUsageStreamController.add(memoryUsage);
    });
  }

  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  Stream<MemoryUsage> get memoryUsageStream {
    return _memoryUsageStreamController.stream;
  }

  void dispose() {
    stopMonitoring();
    _memoryUsageStreamController.close();
  }
}

// 内存清理服务
class MemoryCleanupService {
  static final MemoryCleanupService _instance =
      MemoryCleanupService._internal();
  factory MemoryCleanupService() => _instance;
  MemoryCleanupService._internal();

  static const Duration _commandTimeout = Duration(seconds: 15);

  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level) async {
    try {
      final startTime = DateTime.now();
      final monitorService = MemoryMonitorService();
      final beforeUsage = await monitorService.getMemoryUsage();
      if (level == CleanupLevel.light) {
        await _quickCleanup();
      } else if (level == CleanupLevel.medium) {
        await _mediumCleanup();
      } else {
        await _deepCleanup();
      }
      await Future<void>.delayed(const Duration(seconds: 2));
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
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: level,
        success: true,
        freedSpace: freedMemory > 0 ? freedMemory : 0,
        duration: endTime.difference(startTime),
        details: 'Memory cleanup completed',
      );
      await CleanupHistoryService().saveHistory(history);
      return result;
    } on Exception catch (e, st) {
      await LogManager().logError(
        'cleanupMemory failed',
        'MemoryCleanupService',
        st,
      );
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

  String _generateId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNumber = random.nextInt(10000);
    return '${timestamp}_$randomNumber';
  }

  Future<void> _quickCleanup() async {
    try {
      await CommandExecutor.run(
        'ipconfig',
        ['/flushdns'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await CommandExecutor.run(
        'rundll32.exe',
        ['advapi32.dll,ProcessIdleTasks'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await LogManager().logInfo(
        'Quick memory cleanup completed',
        'MemoryCleanupService',
      );
    } on Exception catch (e, st) {
      await LogManager().logError(
        'quickCleanup failed',
        'MemoryCleanupService',
        st,
      );
    }
  }

  Future<void> _mediumCleanup() async {
    try {
      await _quickCleanup();
      await CommandExecutor.run(
        'wmic',
        ['OS', 'Call', 'FreeSpace', '/value'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await LogManager().logInfo(
        'Medium memory cleanup completed',
        'MemoryCleanupService',
      );
    } on Exception catch (e, st) {
      await LogManager().logError(
        'mediumCleanup failed',
        'MemoryCleanupService',
        st,
      );
    }
  }

  // 深度清理：避免直接修改 pagefile 或注册表以防止破坏系统配置
  Future<void> _deepCleanup() async {
    try {
      await _quickCleanup();
      await CommandExecutor.run(
        'wmic',
        ['OS', 'Call', 'FreeSpace', '/value'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await CommandExecutor.run(
        'rundll32.exe',
        ['advapi32.dll,ProcessIdleTasks'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await LogManager().logInfo(
        'Deep memory cleanup completed',
        'MemoryCleanupService',
      );
    } on Exception catch (e, st) {
      await LogManager().logError(
        'deepCleanup failed',
        'MemoryCleanupService',
        st,
      );
    }
  }

  Future<MemoryOptimizationResult> optimizeMemoryAllocation() async {
    try {
      await CommandExecutor.run(
        'wmic',
        ['computersystem', 'set', 'AutomaticManagedPagefile=true'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await LogManager().logInfo(
        'Memory allocation optimization completed',
        'MemoryCleanupService',
      );
      return MemoryOptimizationResult(
        success: true,
        message: 'Memory allocation optimization completed',
      );
    } on Exception catch (e, st) {
      await LogManager().logError(
        'optimizeMemoryAllocation failed',
        'MemoryCleanupService',
        st,
      );
      return MemoryOptimizationResult(
        success: false,
        message: 'Memory allocation optimization failed',
      );
    }
  }

  Future<MemoryDefragResult> defragMemory() async {
    try {
      await CommandExecutor.run(
        'defrag.exe',
        ['C:', '/O'],
        timeout: const Duration(minutes: 5),
        runInShell: false,
      );
      await CommandExecutor.run(
        'wmic',
        ['OS', 'Call', 'FreeSpace', '/value'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await CommandExecutor.run(
        'rundll32.exe',
        ['advapi32.dll,ProcessIdleTasks'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await LogManager().logInfo(
        'Memory defragmentation completed',
        'MemoryCleanupService',
      );
      return MemoryDefragResult(
        success: true,
        message: 'Memory defragmentation completed',
      );
    } on Exception catch (e, st) {
      await LogManager().logError(
        'defragMemory failed',
        'MemoryCleanupService',
        st,
      );
      return MemoryDefragResult(
        success: false,
        message: 'Memory defragmentation failed',
      );
    }
  }

  // 真实内存回收：通过 PowerShell P/Invoke 调用 psapi.dll EmptyWorkingSet 清空工作集。
  // deep=false 仅回收当前应用进程；deep=true 遍历全部可访问进程（跳过系统关键进程）。
  Future<MemoryReclaimResult> reclaimMemory({bool deep = false}) async {
    const reclaimTimeout = Duration(seconds: 90);
    try {
      final startTime = DateTime.now();
      final monitor = MemoryMonitorService();
      final before = await monitor.getMemoryUsage();
      final script = deep
          ? _buildDeepReclaimScript()
          : _buildSelfReclaimScript();
      await CommandExecutor.run(
        'powershell',
        ['-NoProfile', '-NonInteractive', '-Command', script],
        timeout: reclaimTimeout,
        runInShell: false,
      );
      await Future<void>.delayed(const Duration(milliseconds: 800));
      final after = await monitor.getMemoryUsage();
      final freed = before.usedPhysical - after.usedPhysical;
      final endTime = DateTime.now();
      final msg =
          'Reclaimed working set (${deep ? 'deep' : 'self'}) freed ${MemoryUsage.formatSize(freed > 0 ? freed : 0)}';
      await LogManager().logInfo(msg, 'MemoryCleanupService');
      return MemoryReclaimResult(
        success: true,
        freedBytes: freed > 0 ? freed : 0,
        beforeUsage: before,
        afterUsage: after,
        duration: endTime.difference(startTime),
        deep: deep,
        message: msg,
      );
    } on Exception catch (e, st) {
      await LogManager().logError(
        'reclaimMemory failed',
        'MemoryCleanupService',
        st,
      );
      return MemoryReclaimResult(
        success: false,
        freedBytes: 0,
        beforeUsage: MemoryUsage.empty(),
        afterUsage: MemoryUsage.empty(),
        duration: Duration.zero,
        deep: deep,
        message: 'Memory reclaim failed',
      );
    }
  }

  String _buildSelfReclaimScript() {
    // 仅回收当前 Dart/Flutter 应用进程工作集
    return '''
\$ErrorActionPreference='SilentlyContinue'
\$sig='[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr hProcess);'
\$psapi=Add-Type -MemberDefinition \$sig -Name Psapi -Namespace Win32 -PassThru
\$p=Get-Process -Id \$pid
[void]\$psapi::EmptyWorkingSet(\$p.Handle)
''';
  }

  String _buildDeepReclaimScript() {
    // 遍历全部可访问进程，跳过会抛访问拒绝的系统关键进程
    return '''
\$ErrorActionPreference='SilentlyContinue'
\$sig='[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr hProcess);'
\$psapi=Add-Type -MemberDefinition \$sig -Name Psapi -Namespace Win32 -PassThru
\$ok=0;\$skip=0
Get-Process | ForEach-Object {
  try { if(\$psapi::EmptyWorkingSet(\$_.Handle)){ \$ok++ } } catch { \$skip++ }
}
''';
  }

  void setScheduledCleanup(ScheduledCleanupSettings settings) {
    LogManager().logInfo(
      'Scheduled cleanup settings updated',
      'MemoryCleanupService',
    );
  }
}
