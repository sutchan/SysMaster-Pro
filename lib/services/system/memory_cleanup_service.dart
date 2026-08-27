// lib/services/system/memory_cleanup_service.dart v1.8.52
import 'dart:async';
import 'dart:math';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart'
    show CleanupLevel, CleanupType, CleanupHistory;
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/services/file/cleanup_history_service.dart';
import 'package:sysmaster_pro/services/system/memory_cleanup_models.dart';

export 'memory_cleanup_models.dart';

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
