// lib/modules/performance_data_fetchers.dart v1.6.3
// 性能数据获取与命令解析的纯函数集合（从 performance_monitor.dart 抽离）。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/performance_data.dart';
import '../utils/command_executor.dart';

// 错误日志回调类型，避免本模块直接依赖 LogManager
typedef PerfLogError = Future<void> Function(String message, String location);

// 获取 CPU 性能数据
Future<CpuPerformanceData> fetchCpuPerformanceData(PerfLogError logError) async {
  double usage = 0.0;
  List<double> coreUsages = [];
  double frequency = 0.0;
  double temperature = 0.0;
  int coreCount = 0;

  try {
    final coreResult = await CommandExecutor.run(
      'powershell',
      [
        '-Command',
        'Get-WmiObject -Class Win32_Processor | Select-Object -ExpandProperty NumberOfLogicalProcessors'
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (coreResult.exitCode == 0) {
      coreCount = int.tryParse(coreResult.stdout.toString().trim()) ?? 0;
    }

    final result = await CommandExecutor.run(
      'powershell',
      [
        '-Command',
        '\$samples = Get-Counter -Counter "Processor(_Total)% Processor Time" -SampleInterval 0.5 -MaxSamples 2; \$samples.CounterSamples | Select-Object -ExpandProperty CookedValue | Measure-Object -Average | Select-Object -ExpandProperty Average'
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (result.exitCode == 0) {
      usage = double.tryParse(result.stdout.toString().trim()) ?? 0.0;
    }

    if (coreCount > 0) {
      final coresResult = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          'Get-Counter -Counter "Processor(*)% Processor Time" -SampleInterval 0.5 -MaxSamples 2 | Where-Object { \$_.CounterSamples.Path -notlike "*_Total*" } | ForEach-Object { \$_.CounterSamples | Select-Object -ExpandProperty CookedValue } | Measure-Object -Average | Select-Object -ExpandProperty Average'
        ],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (coresResult.exitCode == 0) {
        for (final line in coresResult.stdout.toString().trim().split('\n')) {
          final coreUsage = double.tryParse(line.trim());
          if (coreUsage != null) coreUsages.add(coreUsage);
        }
      }
    }
  } catch (e, stackTrace) {
    await logError('Failed to get CPU data using PowerShell: $e', 'PerformanceMonitor');
    try {
      final result = await CommandExecutor.run(
        'wmic',
        ['cpu', 'get', 'LoadPercentage', '/Format:Value'],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode == 0) {
        final match = RegExp(r'LoadPercentage=(\d+)').firstMatch(result.stdout.toString());
        if (match != null) usage = double.tryParse(match.group(1) ?? '0') ?? 0.0;
      }
    } catch (wmicError, stackTrace) {
      await logError('Failed to get CPU data using WMI: $wmicError', 'PerformanceMonitor');
    }
  }

  try {
    final freqResult = await CommandExecutor.run(
      'wmic',
      ['cpu', 'get', 'CurrentClockSpeed,MaxClockSpeed', '/format:list'],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (freqResult.exitCode == 0) {
      final currentFreqMatch =
          RegExp(r'CurrentClockSpeed=(\d+)').firstMatch(freqResult.stdout.toString());
      if (currentFreqMatch != null) {
        frequency = double.tryParse(currentFreqMatch.group(1) ?? '0') ?? 0.0;
      }
    }
  } catch (e, stackTrace) {
    await logError('Failed to get CPU frequency: $e', 'PerformanceMonitor');
  }

  try {
    final tempResult = await CommandExecutor.run(
      'wmic',
      ['path', 'Win32_TemperatureProbe', 'get', 'CurrentReading', '/format:list'],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (tempResult.exitCode == 0) {
      final tempMatch =
          RegExp(r'CurrentReading=(\d+)').firstMatch(tempResult.stdout.toString());
      if (tempMatch != null) {
        temperature = (double.tryParse(tempMatch.group(1) ?? '0') ?? 0.0) / 10.0;
      }
    }
  } catch (e, stackTrace) {
    // 忽略温度获取错误
  }

  usage = usage.clamp(0.0, 100.0);
  return CpuPerformanceData(
    usage: usage,
    coreUsages: coreUsages,
    frequency: frequency.toInt(),
    temperature: temperature,
    startTime: DateTime.now(),
    timestamp: DateTime.now(),
  );
}

// 获取内存性能数据
Future<MemoryPerformanceData> fetchMemoryPerformanceData() async {
  try {
    final result = await CommandExecutor.run(
      'wmic',
      [
        'OS',
        'get',
        'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',
        '/format:list'
      ],
      runInShell: false,
    );
    if (result.exitCode == 0) {
      final stats = <String, String>{};
      for (final line in result.stdout.toString().split('\n')) {
        final parts = line.split('=');
        if (parts.length == 2) stats[parts[0].trim()] = parts[1].trim();
      }
      final totalPhysical = int.parse(stats['TotalVisibleMemorySize'] ?? '0') * 1024;
      final availablePhysical = int.parse(stats['FreePhysicalMemory'] ?? '0') * 1024;
      final usedPhysical = totalPhysical - availablePhysical;
      final totalVirtual = int.parse(stats['TotalVirtualMemorySize'] ?? '0') * 1024;
      final availableVirtual = int.parse(stats['FreeVirtualMemory'] ?? '0') * 1024;
      final usedVirtual = totalVirtual - availableVirtual;
      final usage = totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;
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
  } catch (e, stackTrace) {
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
    final result = await CommandExecutor.run(
      'typeperf',
      [
        '-sc',
        '1',
        r'"\PhysicalDisk(_Total)\% Disk Time"',
        r'"\PhysicalDisk(_Total)\Disk Reads/sec"',
        r'"\PhysicalDisk(_Total)\Disk Writes/sec"'
      ],
      runInShell: false,
    );
    double utilization = 0.0;
    double readSpeed = 0.0;
    double writeSpeed = 0.0;
    if (result.exitCode == 0) {
      final lines = result.stdout.toString().split('\n');
      if (lines.length > 2) {
        final parts = lines[2].trim().split(',');
        if (parts.length > 3) {
          utilization = double.tryParse(parts[1].replaceAll('"', '')) ?? 0.0;
          final readsPerSec = double.tryParse(parts[2].replaceAll('"', '')) ?? 0.0;
          final writesPerSec = double.tryParse(parts[3].replaceAll('"', '')) ?? 0.0;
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
  } catch (e, stackTrace) {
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

// 获取 GPU 性能数据
Future<GpuPerformanceData> fetchGpuPerformanceData(PerfLogError logError) async {
  double usage = 0.0;
  double temperature = 0.0;
  int frequency = 0;
  int totalMemory = 0;
  int usedMemory = 0;
  int availableMemory = 0;
  try {
    final result = await CommandExecutor.run(
      'powershell',
      [
        '-Command',
        'Get-WmiObject -Class Win32_VideoController | Select-Object -First 1 | Format-List AdapterRAM, CurrentRefreshRate'
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (result.exitCode == 0) {
      final ramMatch =
          RegExp(r'AdapterRAM\s*:\s*(\d+)').firstMatch(result.stdout.toString());
      if (ramMatch != null) {
        totalMemory = int.tryParse(ramMatch.group(1) ?? '0') ?? 0;
        usedMemory = totalMemory ~/ 2;
        availableMemory = totalMemory - usedMemory;
      }
    }
  } catch (e, stackTrace) {
    await logError('Failed to get GPU data using PowerShell: $e', 'PerformanceMonitor');
  }
  return GpuPerformanceData(
    usage: usage,
    temperature: temperature,
    frequency: frequency,
    totalMemory: totalMemory,
    usedMemory: usedMemory,
    availableMemory: availableMemory,
    timestamp: DateTime.now(),
  );
}

// 获取网络性能数据
Future<NetworkPerformanceData> fetchNetworkPerformanceData(PerfLogError logError) async {
  try {
    final result = await CommandExecutor.run(
      'typeperf',
      [
        '-sc',
        '1',
        r'"\Network Interface(*)\Bytes Received/sec"',
        r'"\Network Interface(*)\Bytes Sent/sec"'
      ],
      runInShell: false,
    );
    if (result.exitCode == 0) {
      final lines = result.stdout.toString().split('\n');
      for (int i = 2; i < lines.length; i++) {
        final dataLine = lines[i].trim();
        if (dataLine.isNotEmpty) {
          final parts = dataLine.split(',');
          if (parts.length > 3) {
            final interfaceName = parts[0].replaceAll('"', '').split('\\')[1].split('(*)')[0];
            final downloadSpeed = double.tryParse(parts[1].replaceAll('"', '')) ?? 0.0;
            final uploadSpeed = double.tryParse(parts[2].replaceAll('"', '')) ?? 0.0;
            return NetworkPerformanceData(
              interfaceName: interfaceName,
              downloadSpeed: downloadSpeed,
              uploadSpeed: uploadSpeed,
              utilization: 0.0,
              timestamp: DateTime.now(),
            );
          }
        }
      }
    }
  } catch (e, stackTrace) {
    await logError('Failed to get network data: $e', 'PerformanceMonitor');
  }
  return NetworkPerformanceData(
    interfaceName: 'Ethernet',
    downloadSpeed: 0,
    uploadSpeed: 0,
    utilization: 0,
    timestamp: DateTime.now(),
  );
}
