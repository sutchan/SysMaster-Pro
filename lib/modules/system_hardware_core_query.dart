// CPU/内存硬件查询（从 system_info_queries.dart 抽离）。
import 'dart:async';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/modules/system_info_parts.dart';
import 'package:sysmaster_pro/modules/system_perf_query.dart';

// 获取CPU信息
Future<CpuInfo> fetchCpuInfo(LogManagerErrorSink logError) async {
  try {
    final cpuResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_Processor | ForEach-Object { "Name=$($_.Name)"; "Manufacturer=$($_.Manufacturer)"; "NumberOfCores=$($_.NumberOfCores)"; "NumberOfLogicalProcessors=$($_.NumberOfLogicalProcessors)"; "MaxClockSpeed=$($_.MaxClockSpeed)"; "L2CacheSize=$($_.L2CacheSize)"; "" }',
      ],
      runInShell: false,
    );
    final cpuOutput = cpuResult.stdout.toString();
    final cpuInfo = parseWmiList(cpuOutput);
    final cpuTemperature = await fetchCpuTemperature(logError);
    final maxClockSpeed = (int.tryParse(cpuInfo['MaxClockSpeed'] ?? '0') ?? 0)
        .toDouble();
    return CpuInfo(
      model: cpuInfo['Name'] ?? 'Unknown',
      manufacturer: cpuInfo['Manufacturer'] ?? 'Unknown',
      cores: int.tryParse(cpuInfo['NumberOfCores'] ?? '0') ?? 0,
      threads: int.tryParse(cpuInfo['NumberOfLogicalProcessors'] ?? '0') ?? 0,
      baseFrequency: maxClockSpeed,
      maxFrequency: maxClockSpeed,
      cacheSize: int.tryParse(cpuInfo['L2CacheSize'] ?? '0') ?? 0,
      temperature: cpuTemperature,
    );
  } on Object catch (e) {
    await logError('Failed to get CPU info: $e', 'SystemInfoMonitor');
    return CpuInfo(
      model: 'Unknown',
      manufacturer: 'Unknown',
      cores: 0,
      threads: 0,
      baseFrequency: 0.0,
      maxFrequency: 0.0,
      cacheSize: 0,
      temperature: 0.0,
    );
  }
}

// 获取内存信息
Future<MemoryInfo> fetchMemoryInfo(LogManagerErrorSink logError) async {
  try {
    final memResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_OperatingSystem | ForEach-Object { "TotalVisibleMemorySize=$($_.TotalVisibleMemorySize)"; "FreePhysicalMemory=$($_.FreePhysicalMemory)"; "TotalVirtualMemorySize=$($_.TotalVirtualMemorySize)"; "FreeVirtualMemory=$($_.FreeVirtualMemory)"; "" }',
      ],
      runInShell: false,
    );
    final memInfo = parseWmiList(memResult.stdout.toString());
    final totalMemory =
        int.tryParse(memInfo['TotalVisibleMemorySize'] ?? '0') ?? 0 * 1024;
    final availableMemory =
        int.tryParse(memInfo['FreePhysicalMemory'] ?? '0') ?? 0 * 1024;
    final virtualMemoryTotal =
        int.tryParse(memInfo['TotalVirtualMemorySize'] ?? '0') ?? 0 * 1024;
    final virtualMemoryAvailable =
        int.tryParse(memInfo['FreeVirtualMemory'] ?? '0') ?? 0 * 1024;
    final memDeviceResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_PhysicalMemory | ForEach-Object { "MemoryType=$($_.MemoryType)"; "Speed=$($_.Speed)"; "" }',
      ],
      runInShell: false,
    );
    final memDeviceOutput = memDeviceResult.stdout.toString();
    final memDeviceInfo = <String, String>{};
    int modulesCount = 0;
    for (final line in memDeviceOutput.split('\n')) {
      final parts = line.split('=');
      if (parts.length == 2) {
        memDeviceInfo[parts[0].trim()] = parts[1].trim();
        if (parts[0].trim() == 'Speed') modulesCount++;
      }
    }
    final memoryType = getMemoryTypeString(
      int.tryParse(memDeviceInfo['MemoryType'] ?? '0') ?? 0,
    );
    final frequency = int.tryParse(memDeviceInfo['Speed'] ?? '0') ?? 0;
    return MemoryInfo(
      totalMemory: totalMemory,
      availableMemory: availableMemory,
      memoryType: memoryType,
      frequency: frequency,
      modulesCount: modulesCount,
      virtualMemoryTotal: virtualMemoryTotal,
      virtualMemoryAvailable: virtualMemoryAvailable,
    );
  } on Object catch (e) {
    await logError('Failed to get memory info: $e', 'SystemInfoMonitor');
    return MemoryInfo(
      totalMemory: 0,
      availableMemory: 0,
      memoryType: 'Unknown',
      frequency: 0,
      modulesCount: 0,
      virtualMemoryTotal: 0,
      virtualMemoryAvailable: 0,
    );
  }
}
