// 内存监控服务：采集物理/虚拟内存信息、内存条详情与进程内存占用。
import 'dart:async';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/services/system/memory_cleanup_models.dart';

// 内存监控服务（单例）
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
    } on Object catch (e, st) {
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
    } on Object catch (e, st) {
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
    } on Object catch (e, st) {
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