// 系统概览查询（从 system_info_queries.dart 抽离）。
import 'dart:async';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/modules/system_info_parts.dart';
import 'package:sysmaster_pro/modules/system_os_query.dart';

// 获取系统概览信息
Future<SystemOverview> fetchSystemOverview(LogManagerErrorSink logError) async {
  try {
    final osInfo = await fetchOsInfo(logError);
    final uptimeResult = await CommandExecutor.run(
      'systeminfo',
      [],
      runInShell: false,
    );
    final uptimeOutput = uptimeResult.stdout.toString();
    String uptime = '0h 0m';
    final uptimeRegex = RegExp(
      r'System Up Time:\s+([\d]+) Days,\s+([\d]+) Hours,\s+([\d]+) Minutes,\s+([\d]+) Seconds',
    );
    final uptimeMatch = uptimeRegex.firstMatch(uptimeOutput);
    if (uptimeMatch != null) {
      final days = int.tryParse(uptimeMatch.group(1) ?? '0') ?? 0;
      final hours = int.tryParse(uptimeMatch.group(2) ?? '0') ?? 0;
      final minutes = int.tryParse(uptimeMatch.group(3) ?? '0') ?? 0;
      final totalHours = days * 24 + hours;
      uptime = '$totalHours h $minutes m';
    }
    final computerNameResult = await CommandExecutor.run(
      'hostname',
      [],
      runInShell: false,
    );
    final computerName = computerNameResult.stdout.toString().trim();
    final usernameResult = await CommandExecutor.run(
      'whoami',
      [],
      runInShell: false,
    );
    final username = usernameResult.stdout.toString().trim().split('\\').last;
    final batteryResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_Battery | ForEach-Object { "DeviceID=$($_.DeviceID)"; "" }',
      ],
      runInShell: false,
    );
    final isLaptop = batteryResult.stdout.toString().contains('DeviceID');
    return SystemOverview(
      osName: osInfo.name,
      osVersion: osInfo.version,
      architecture: osInfo.architecture,
      uptime: uptime,
      computerName: computerName,
      currentUser: username,
      buildNumber: osInfo.buildNumber,
      isLaptop: isLaptop,
    );
  } on Object catch (e) {
    await logError('Failed to get system overview: $e', 'SystemInfoMonitor');
    return SystemOverview(
      osName: 'Windows',
      osVersion: 'Unknown',
      architecture: 'x64',
      uptime: '0h 0m',
      computerName: 'Unknown',
      currentUser: 'Unknown',
      buildNumber: 'Unknown',
      isLaptop: false,
    );
  }
}
