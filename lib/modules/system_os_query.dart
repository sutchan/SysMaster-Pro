// 操作系统/程序/服务查询（从 system_info_queries.dart 抽离）。
import 'dart:async';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/modules/system_info_parts.dart';

// 获取操作系统信息
Future<OsInfo> fetchOsInfo(LogManagerErrorSink logError) async {
  try {
    final osResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_OperatingSystem | ForEach-Object { "Caption=$($_.Caption)"; "Version=$($_.Version)"; "BuildNumber=$($_.BuildNumber)"; "OSArchitecture=$($_.OSArchitecture)"; "InstallDate=$($_.InstallDate)"; "ProductID=$($_.ProductID)"; "SerialNumber=$($_.SerialNumber)"; "" }',
      ],
      runInShell: false,
    );
    final osInfo = parseWmiList(osResult.stdout.toString());
    return OsInfo(
      name: osInfo['Caption'] ?? 'Windows',
      version: osInfo['Version'] ?? 'Unknown',
      buildNumber: osInfo['BuildNumber'] ?? 'Unknown',
      architecture: osInfo['OSArchitecture'] ?? 'x64',
      installDate: formatWmiDate(osInfo['InstallDate'] ?? ''),
      productId: osInfo['ProductID'] ?? 'Unknown',
      serialNumber: osInfo['SerialNumber'] ?? 'Unknown',
    );
  } on Object catch (e) {
    await logError('Failed to get OS info: $e', 'SystemInfoMonitor');
    return OsInfo(
      name: 'Windows',
      version: 'Unknown',
      buildNumber: 'Unknown',
      architecture: 'x64',
      installDate: 'Unknown',
      productId: 'Unknown',
      serialNumber: 'Unknown',
    );
  }
}

// 获取已安装程序列表
Future<List<InstalledProgram>> fetchInstalledPrograms(
  LogManagerErrorSink logError,
) async {
  try {
    final programs = <InstalledProgram>[];
    final programResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_Product | ForEach-Object { "Name=$($_.Name)"; "Version=$($_.Version)"; "Vendor=$($_.Vendor)"; "InstallDate=$($_.InstallDate)"; "InstallLocation=$($_.InstallLocation)"; "" }',
      ],
      runInShell: false,
    );
    final programOutput = programResult.stdout.toString();
    Map<String, String>? currentProgram;
    for (final line in programOutput.split('\n')) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentProgram != null && currentProgram.containsKey('Name')) {
          programs.add(
            InstalledProgram(
              name: currentProgram['Name'] ?? 'Unknown',
              version: currentProgram['Version'] ?? 'Unknown',
              publisher: currentProgram['Vendor'] ?? 'Unknown',
              installDate: formatWmiDate(currentProgram['InstallDate'] ?? ''),
              installLocation: currentProgram['InstallLocation'] ?? 'Unknown',
              size: 0,
              uninstallString: 'Unknown',
            ),
          );
        }
        currentProgram = null;
      } else {
        currentProgram ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentProgram[parts[0]] = parts[1];
      }
    }
    return programs;
  } on Object catch (e) {
    await logError('Failed to get installed programs: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取系统服务列表
Future<List<SystemService>> fetchSystemServices(
  LogManagerErrorSink logError,
) async {
  try {
    final services = <SystemService>[];
    final serviceResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_Service | ForEach-Object { "Name=$($_.Name)"; "DisplayName=$($_.DisplayName)"; "Description=$($_.Description)"; "State=$($_.State)"; "StartMode=$($_.StartMode)"; "PathName=$($_.PathName)"; "" }',
      ],
      runInShell: false,
    );
    final serviceOutput = serviceResult.stdout.toString();
    Map<String, String>? currentService;
    for (final line in serviceOutput.split('\n')) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentService != null && currentService.containsKey('Name')) {
          services.add(
            SystemService(
              name: currentService['Name'] ?? 'Unknown',
              displayName: currentService['DisplayName'] ?? 'Unknown',
              description: currentService['Description'] ?? 'Unknown',
              status: currentService['State'] ?? 'Unknown',
              startType: currentService['StartMode'] ?? 'Unknown',
              pathName: currentService['PathName'] ?? 'Unknown',
              serviceType: 'Unknown',
            ),
          );
        }
        currentService = null;
      } else {
        currentService ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentService[parts[0]] = parts[1];
      }
    }
    return services;
  } on Object catch (e) {
    await logError('Failed to get system services: $e', 'SystemInfoMonitor');
    return [];
  }
}
