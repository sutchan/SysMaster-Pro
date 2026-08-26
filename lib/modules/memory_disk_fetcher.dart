// lib/modules/memory_disk_fetcher.dart v1.8.50
// 内存与磁盘性能数据采集（从 performance_data_fetchers.dart 抽离）。
import 'package:sysmaster_pro/models/performance_data.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

// 获取内存性能数据
Future<MemoryPerformanceData> fetchMemoryPerformanceData() async {
  try {
    final result = await CommandExecutor.run('wmic', [
      'OS',
      'get',
      'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',
      '/format:list',
    ], runInShell: false);
    if (result.exitCode == 0) {
      final stats = <String, String>{};
      for (final line in result.stdout.toString().split('\n')) {
        final parts = line.split('=');
        if (parts.length == 2) stats[parts[0].trim()] = parts[1].trim();
      }
      final totalPhysical =
          int.parse(stats['TotalVisibleMemorySize'] ?? '0') * 1024;
      final availablePhysical =
          int.parse(stats['FreePhysicalMemory'] ?? '0') * 1024;
      final usedPhysical = totalPhysical - availablePhysical;
      final totalVirtual =
          int.parse(stats['TotalVirtualMemorySize'] ?? '0') * 1024;
      final availableVirtual =
          int.parse(stats['FreeVirtualMemory'] ?? '0') * 1024;
      final usedVirtual = totalVirtual - availableVirtual;
      final usage = totalPhysical > 0
          ? (usedPhysical / totalPhysical) * 100
          : 0.0;
      return MemoryPerformanceData(
        totalPhysical: totalPhysical,
        usedPhysical: usedPhysical,
        availablePhysical: availablePhysical,
        totalVirtual: totalVirtual,
        usedVirtual: usedVirtual,
        availableVirtual: availableVirtual,
        usage: usage,
        timestamp: DateTime.now(),
      );
    }
  } on Exception catch (_) {
    // 错误由调用方记录
  }
  return MemoryPerformanceData(
    totalPhysical: 0,
    usedPhysical: 0,
    availablePhysical: 0,
    totalVirtual: 0,
    usedVirtual: 0,
    availableVirtual: 0,
    usage: 0,
    timestamp: DateTime.now(),
  );
}

// 获取磁盘性能数据
Future<DiskPerformanceData> fetchDiskPerformanceData() async {
  try {
    final result = await CommandExecutor.run('typeperf', [
      '-sc',
      '1',
      r'"\PhysicalDisk(_Total)\% Disk Time"',
      r'"\PhysicalDisk(_Total)\Disk Reads/sec"',
      r'"\PhysicalDisk(_Total)\Disk Writes/sec"',
    ], runInShell: false);
    double utilization = 0.0;
    double readSpeed = 0.0;
    double writeSpeed = 0.0;
    if (result.exitCode == 0) {
      final lines = result.stdout.toString().split('\n');
      if (lines.length > 2) {
        final parts = lines[2].trim().split(',');
        if (parts.length > 3) {
          utilization = double.tryParse(parts[1].replaceAll('"', '')) ?? 0.0;
          final readsPerSec =
              double.tryParse(parts[2].replaceAll('"', '')) ?? 0.0;
          final writesPerSec =
              double.tryParse(parts[3].replaceAll('"', '')) ?? 0.0;
          readSpeed = readsPerSec * 512;
          writeSpeed = writesPerSec * 512;
        }
      }
    }
    return DiskPerformanceData(
      driveLetter: 'C:',
      readSpeed: readSpeed,
      writeSpeed: writeSpeed,
      iops: 0,
      utilization: utilization,
      timestamp: DateTime.now(),
    );
  } on Exception catch (_) {
    // 错误由调用方记录
  }
  return DiskPerformanceData(
    driveLetter: 'C:',
    readSpeed: 0,
    writeSpeed: 0,
    iops: 0,
    utilization: 0,
    timestamp: DateTime.now(),
  );
}
