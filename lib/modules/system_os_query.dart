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
//
// 改用注册表卸载项查询，**废弃 `Win32_Product` CIM 类**：
// `Win32_Product` 查询会触发 MSI 提供程序的一致性检查（枚举所有 MSI 包并可能触发
// 重新配置），耗时 30s~数分钟，必然撞上 CommandExecutor 默认 30s 超时被截断 →
// 「已安装程序」恒为空（详见代码审查 §2）。注册表 `Uninstall` 项枚举快且覆盖 MSI 与
// 非 MSI 程序，输出沿用 `parseWmiBlocks` 的 `Key=Value` 块格式，解析逻辑复用。
Future<List<InstalledProgram>> fetchInstalledPrograms(
  LogManagerErrorSink logError,
) async {
  try {
    final programResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'''
$keys = @(
  'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
);
Get-ItemProperty -Path $keys -ErrorAction SilentlyContinue |
  Where-Object { $_.DisplayName } |
  ForEach-Object {
    "Name=$($_.DisplayName)";
    "Version=$($_.DisplayVersion)";
    "Vendor=$($_.Publisher)";
    "InstallDate=$($_.InstallDate)";
    "InstallLocation=$($_.InstallLocation)";
    ""
  }
''',
      ],
      runInShell: false,
      // 注册表项较多时本机实测约 12s，放宽超时避免被默认 30s 截断
      timeout: const Duration(seconds: 60),
    );
    final blocks = parseWmiBlocks(programResult.stdout.toString(), 'Name');
    final seen = <String>{};
    final programs = <InstalledProgram>[];
    for (final p in blocks) {
      final name = p['Name'] ?? 'Unknown';
      // 32 位与 64 位 Uninstall 键可能录入同一程序，按名称去重避免重复显示
      if (!seen.add(name)) continue;
      programs.add(
        InstalledProgram(
          name: name,
          version: p['Version'] ?? 'Unknown',
          publisher: p['Vendor'] ?? 'Unknown',
          installDate: formatWmiDate(p['InstallDate'] ?? ''),
          installLocation: p['InstallLocation'] ?? 'Unknown',
          size: 0,
          uninstallString: 'Unknown',
        ),
      );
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
    final blocks = parseWmiBlocks(serviceResult.stdout.toString(), 'Name');
    return [
      for (final s in blocks)
        SystemService(
          name: s['Name'] ?? 'Unknown',
          displayName: s['DisplayName'] ?? 'Unknown',
          description: s['Description'] ?? 'Unknown',
          status: s['State'] ?? 'Unknown',
          startType: s['StartMode'] ?? 'Unknown',
          pathName: s['PathName'] ?? 'Unknown',
          serviceType: 'Unknown',
        ),
    ];
  } on Object catch (e) {
    await logError('Failed to get system services: $e', 'SystemInfoMonitor');
    return [];
  }
}
