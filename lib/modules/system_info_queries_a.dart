// lib/modules/system_info_queries_a.dart v1.6.1
// 系统信息查询（概览/CPU/内存/CPU使用率）。从 system_info_queries.dart 拆分。
import '../models/system_info.dart';
import '../utils/command_executor.dart';
import 'system_info_parts.dart';

// 获取系统概览信息
Future<SystemOverview> fetchSystemOverview(LogManagerErrorSink logError) async {
  try {
    final osInfo = await fetchOsInfo(logError);
    final uptimeResult = await CommandExecutor.run('systeminfo', [], runInShell: false);
    final uptimeOutput = uptimeResult.stdout.toString();
    String uptime = '0h 0m';
    final uptimeRegex = RegExp(
        r'System Up Time:\s+([\d]+) Days,\s+([\d]+) Hours,\s+([\d]+) Minutes,\s+([\d]+) Seconds');
    final uptimeMatch = uptimeRegex.firstMatch(uptimeOutput);
    if (uptimeMatch != null) {
      final days = int.parse(uptimeMatch.group(1)!);
      final hours = int.parse(uptimeMatch.group(2)!);
      final minutes = int.parse(uptimeMatch.group(3)!);
      uptime = '${days * 24 + hours} h $minutes m';
    }
    final computerNameResult = await CommandExecutor.run('hostname', [], runInShell: false);
    final computerName = computerNameResult.stdout.toString().trim();
    final usernameResult = await CommandExecutor.run('whoami', [], runInShell: false);
    final username = usernameResult.stdout.toString().trim().split('\\').last;
    final batteryResult = await CommandExecutor.run(
        'wmic', ['path', 'Win32_Battery', 'get', 'DeviceID', '/format:list'], runInShell: false);
    final isLaptop = batteryResult.stdout.toString().contains('DeviceID');
    return SystemOverview(
      osName: osInfo.name, osVersion: osInfo.version, architecture: osInfo.architecture,
      uptime: uptime, computerName: computerName, currentUser: username,
      buildNumber: osInfo.buildNumber, isLaptop: isLaptop,
    );
  } catch (e, stackTrace) {
    await logError('Failed to get system overview: $e', 'SystemInfoMonitor');
    return SystemOverview(osName: 'Windows', osVersion: 'Unknown', architecture: 'x64',
        uptime: '0h 0m', computerName: 'Unknown', currentUser: 'Unknown',
        buildNumber: 'Unknown', isLaptop: false);
  }
}

// 获取CPU信息
Future<CpuInfo> fetchCpuInfo(LogManagerErrorSink logError) async {
  try {
    final cpuResult = await CommandExecutor.run('wmic',
        ['cpu', 'get', 'Name,Manufacturer,NumberOfCores,NumberOfLogicalProcessors,MaxClockSpeed,L2CacheSize', '/format:list'],
        runInShell: false);
    final cpuOutput = cpuResult.stdout.toString();
    final cpuInfo = parseWmiList(cpuOutput);
    final cpuTemperature = await fetchCpuTemperature(logError);
    return CpuInfo(
      model: cpuInfo['Name'] ?? 'Unknown', manufacturer: cpuInfo['Manufacturer'] ?? 'Unknown',
      cores: int.tryParse(cpuInfo['NumberOfCores'] ?? '0') ?? 0,
      threads: int.tryParse(cpuInfo['NumberOfLogicalProcessors'] ?? '0') ?? 0,
      baseFrequency: (int.tryParse(cpuInfo['MaxClockSpeed'] ?? '0') ?? 0).toDouble(),
      maxFrequency: (int.tryParse(cpuInfo['MaxClockSpeed'] ?? '0') ?? 0).toDouble(),
      cacheSize: int.tryParse(cpuInfo['L2CacheSize'] ?? '0') ?? 0, temperature: cpuTemperature,
    );
  } catch (e, stackTrace) {
    await logError('Failed to get CPU info: $e', 'SystemInfoMonitor');
    return CpuInfo(model: 'Unknown', manufacturer: 'Unknown', cores: 0, threads: 0,
        baseFrequency: 0.0, maxFrequency: 0.0, cacheSize: 0, temperature: 0.0);
  }
}

// 获取内存信息
Future<MemoryInfo> fetchMemoryInfo(LogManagerErrorSink logError) async {
  try {
    final memResult = await CommandExecutor.run('wmic',
        ['OS', 'get', 'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory', '/format:list'],
        runInShell: false);
    final memInfo = parseWmiList(memResult.stdout.toString());
    final totalMemory = int.tryParse(memInfo['TotalVisibleMemorySize'] ?? '0') ?? 0 * 1024;
    final availableMemory = int.tryParse(memInfo['FreePhysicalMemory'] ?? '0') ?? 0 * 1024;
    final virtualMemoryTotal = int.tryParse(memInfo['TotalVirtualMemorySize'] ?? '0') ?? 0 * 1024;
    final virtualMemoryAvailable = int.tryParse(memInfo['FreeVirtualMemory'] ?? '0') ?? 0 * 1024;
    final memDeviceResult = await CommandExecutor.run(
        'wmic', ['memorychip', 'get', 'MemoryType,Speed', '/format:list'], runInShell: false);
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
    return MemoryInfo(
      totalMemory: totalMemory, availableMemory: availableMemory,
      memoryType: getMemoryTypeString(int.tryParse(memDeviceInfo['MemoryType'] ?? '0') ?? 0),
      frequency: int.tryParse(memDeviceInfo['Speed'] ?? '0') ?? 0, modulesCount: modulesCount,
      virtualMemoryTotal: virtualMemoryTotal, virtualMemoryAvailable: virtualMemoryAvailable,
    );
  } catch (e, stackTrace) {
    await logError('Failed to get memory info: $e', 'SystemInfoMonitor');
    return MemoryInfo(totalMemory: 0, availableMemory: 0, memoryType: 'Unknown', frequency: 0,
        modulesCount: 0, virtualMemoryTotal: 0, virtualMemoryAvailable: 0);
  }
}

// 获取CPU使用率
Future<double> fetchCpuUsage(LogManagerErrorSink logError) async {
  try {
    final result = await CommandExecutor.run(
        'wmic', ['cpu', 'get', 'LoadPercentage', '/format:list'], runInShell: false);
    for (final line in result.stdout.toString().split('\n')) {
      if (line.startsWith('LoadPercentage')) {
        final parts = line.split('=');
        if (parts.length == 2) return double.tryParse(parts[1].trim()) ?? 0.0;
      }
    }
    return 0.0;
  } catch (e, stackTrace) {
    await logError('Failed to get CPU usage: $e', 'SystemInfoMonitor');
    return 0.0;
  }
}
