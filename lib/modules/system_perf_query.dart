// CPU/内存/磁盘/网络/温度性能查询（从 system_info_queries.dart 抽离）。
import 'dart:async';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/modules/system_info_parts.dart';

// 获取CPU使用率
Future<double> fetchCpuUsage(LogManagerErrorSink logError) async {
  try {
    final result = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_Processor | ForEach-Object { "LoadPercentage=$($_.LoadPercentage)"; "" }',
      ],
      runInShell: false,
    );
    final output = result.stdout.toString();
    for (final line in output.split('\n')) {
      if (line.startsWith('LoadPercentage')) {
        final parts = line.split('=');
        if (parts.length == 2) return double.tryParse(parts[1].trim()) ?? 0.0;
      }
    }
    return 0.0;
  } on Object catch (e) {
    await logError('Failed to get CPU usage: $e', 'SystemInfoMonitor');
    return 0.0;
  }
}

// 获取内存使用率
Future<double> fetchMemoryUsage(LogManagerErrorSink logError) async {
  try {
    final result = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_OperatingSystem | ForEach-Object { "TotalVisibleMemorySize=$($_.TotalVisibleMemorySize)"; "FreePhysicalMemory=$($_.FreePhysicalMemory)"; "" }',
      ],
      runInShell: false,
    );
    final output = result.stdout.toString();
    final memInfo = <String, int>{};
    for (final line in output.split('\n')) {
      final parts = line.split('=');
      if (parts.length == 2) {
        memInfo[parts[0].trim()] = (int.tryParse(parts[1].trim()) ?? 0);
      }
    }
    final totalMemory = (memInfo['TotalVisibleMemorySize'] ?? 0);
    final freeMemory = (memInfo['FreePhysicalMemory'] ?? 0);
    if (totalMemory > 0) {
      final usedMemory = totalMemory - freeMemory;
      return (usedMemory / totalMemory) * 100;
    }
    return 0.0;
  } on Object catch (e) {
    await logError('Failed to get memory usage: $e', 'SystemInfoMonitor');
    return 0.0;
  }
}

// 获取磁盘使用率
Future<Map<String, double>> fetchDiskUsage(LogManagerErrorSink logError) async {
  try {
    final diskUsage = <String, double>{};
    final result = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Write-Output "DeviceID,Size,FreeSpace"; Get-CimInstance -ClassName Win32_LogicalDisk | ForEach-Object { "$($_.DeviceID),$($_.Size),$($_.FreeSpace)" }',
      ],
      runInShell: false,
    );
    final output = result.stdout.toString();
    final lines = output.split('\n');
    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      final parts = line.split(',');
      if (parts.length >= 4) {
        final deviceId = parts[1].trim();
        final totalSize = int.tryParse(parts[2].trim()) ?? 0;
        final freeSize = int.tryParse(parts[3].trim()) ?? 0;
        if (deviceId.isEmpty || deviceId == 'DeviceID') continue;
        if (totalSize > 0) {
          final usedSize = totalSize - freeSize;
          diskUsage[deviceId] = ((usedSize / totalSize) * 100)
              .clamp(0, 100)
              .toDouble();
        }
      }
    }
    return diskUsage;
  } on Object catch (e) {
    await logError('Failed to get disk usage: $e', 'SystemInfoMonitor');
    return {};
  }
}

// 获取网络速度（简化实现）
Future<SystemNetworkSpeed> fetchNetworkSpeed(LogManagerErrorSink logError) async {
  try {
    return SystemNetworkSpeed(
      uploadSpeed: 0,
      downloadSpeed: 0,
      uploadTotal: 0,
      downloadTotal: 0,
    );
  } on Object catch (e) {
    await logError('Failed to get network speed: $e', 'SystemInfoMonitor');
    return SystemNetworkSpeed(
      uploadSpeed: 0,
      downloadSpeed: 0,
      uploadTotal: 0,
      downloadTotal: 0,
    );
  }
}

// 获取CPU温度
Future<double> fetchCpuTemperature(LogManagerErrorSink logError) async {
  try {
    final tempResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_TemperatureProbe | ForEach-Object { "CurrentReading=$($_.CurrentReading)"; "" }',
      ],
      runInShell: false,
    );
    final tempOutput = tempResult.stdout.toString();
    for (final line in tempOutput.split('\n')) {
      if (line.startsWith('CurrentReading')) {
        final temp = int.tryParse(line.split('=')[1].trim()) ?? 0;
        return temp / 10.0;
      }
    }
    final acpiResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName MSAcpi_ThermalZoneTemperature | ForEach-Object { "CurrentTemperature=$($_.CurrentTemperature)"; "" }',
      ],
      runInShell: false,
    );
    final acpiOutput = acpiResult.stdout.toString();
    for (final line in acpiOutput.split('\n')) {
      if (line.startsWith('CurrentTemperature')) {
        final temp = int.tryParse(line.split('=')[1].trim()) ?? 0;
        return temp / 10.0 - 273.15;
      }
    }
    return 0.0;
  } on Object catch (e) {
    await logError('Failed to get CPU temperature: $e', 'SystemInfoMonitor');
    return 0.0;
  }
}
