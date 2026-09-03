// 内存与磁盘性能数据采集（从 performance_data_fetchers.dart 抽离）。
import 'dart:convert';
import 'package:sysmaster_pro/models/performance_data.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

// 获取内存性能数据
Future<MemoryPerformanceData> fetchMemoryPerformanceData() async {
  try {
    // wmic 已在 Windows 11 移除，改用 PowerShell Get-CimInstance（Win10/11 均可用）
    final result = await CommandExecutor.run('powershell', [
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      'Get-CimInstance -ClassName Win32_OperatingSystem | '
          'Select-Object TotalVisibleMemorySize,FreePhysicalMemory,'
          'TotalVirtualMemorySize,FreeVirtualMemory | ConvertTo-Json',
    ],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
        timeout: const Duration(seconds: 15));
    if (result.exitCode == 0) {
      final text = result.stdout.toString().trim();
      if (text.isNotEmpty) {
        final json = jsonDecode(text) as Map<String, dynamic>;
        final totalKb = (json['TotalVisibleMemorySize'] as num?)?.toDouble() ?? 0;
        final freeKb = (json['FreePhysicalMemory'] as num?)?.toDouble() ?? 0;
        final totalVirtualKb =
            (json['TotalVirtualMemorySize'] as num?)?.toDouble() ?? 0;
        final freeVirtualKb =
            (json['FreeVirtualMemory'] as num?)?.toDouble() ?? 0;
        final totalPhysical = (totalKb * 1024).toInt();
        final availablePhysical = (freeKb * 1024).toInt();
        final usedPhysical = totalPhysical - availablePhysical;
        final totalVirtual = (totalVirtualKb * 1024).toInt();
        final availableVirtual = (freeVirtualKb * 1024).toInt();
        final usedVirtual = totalVirtual - availableVirtual;
        final usage =
            totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;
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
    }
  } on Object catch (_) {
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
    // 注意：typeperf 计数器路径不要带外层引号（runInShell:false 时引号会作为路径一部分）
    final result = await CommandExecutor.run('typeperf', [
      '-sc',
      '1',
      r'\PhysicalDisk(_Total)\% Disk Time',
      r'\PhysicalDisk(_Total)\Disk Reads/sec',
      r'\PhysicalDisk(_Total)\Disk Writes/sec',
    ], runInShell: false);
    double utilization = 0.0;
    double readSpeed = 0.0;
    double writeSpeed = 0.0;
    if (result.exitCode == 0) {
      // typeperf -sc 1 输出：第 0 行为 header，第 1 行为采样数据
      for (final line in result.stdout.toString().split('\n')) {
        final dataLine = line.trim();
        if (dataLine.isEmpty) continue;
        // 跳过 header 行（含反斜杠计数器路径）
        if (dataLine.contains('(PDH-CSV') || dataLine.contains('\\')) continue;
        final parts = dataLine.split(',');
        if (parts.length > 3) {
          utilization = double.tryParse(parts[1].replaceAll('"', '')) ?? 0.0;
          final readsPerSec =
              double.tryParse(parts[2].replaceAll('"', '')) ?? 0.0;
          final writesPerSec =
              double.tryParse(parts[3].replaceAll('"', '')) ?? 0.0;
          readSpeed = readsPerSec * 512;
          writeSpeed = writesPerSec * 512;
          break;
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
  } on Object catch (_) {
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
