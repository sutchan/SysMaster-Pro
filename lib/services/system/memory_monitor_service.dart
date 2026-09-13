// 内存监控服务：采集物理/虚拟内存信息、内存条详情与进程内存占用。
import 'dart:async';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/services/system/memory_cleanup_models.dart';

part 'memory_monitor_service_details.dart';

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
      // 通过安全的命令执行器调用 PowerShell Get-CimInstance（参数数组形式，禁用 shell）
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Get-CimInstance -ClassName Win32_OperatingSystem | ForEach-Object { "TotalVisibleMemorySize=$($_.TotalVisibleMemorySize)"; "FreePhysicalMemory=$($_.FreePhysicalMemory)"; "TotalVirtualMemorySize=$($_.TotalVirtualMemorySize)"; "FreeVirtualMemory=$($_.FreeVirtualMemory)"; "" }',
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
