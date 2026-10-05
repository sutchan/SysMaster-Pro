// 自启巡检 · Windows 原生实现（注册表 Run 键 + 启动文件夹，只读）
// path: lib/services/startup_inspection_io.dart v1.8.155
//
// 设计要点（对应 T-16 续）：
// - **纯只读**：仅 Test-Path / Get-ItemProperty / Get-ChildItem，
//   不写注册表、不移动文件、不禁用任何自启项；
// - 巡检范围与「启动项管理」页的三类来源对齐：注册表（HKLM / WOW6432Node /
//   HKCU 的 Run 键）+ 启动文件夹快捷方式；
// - 输出约定：前三行为 `KEY=VALUE` 计数对，**不输出自启项明细**——明细可能
//   含用户路径，落进审计日志属敏感信息泄露，仅保留聚合计数；
// - 任何异常回退 ok=false，不以0 冒充"巡检通过且无自启项"。
import 'dart:io';

import 'startup_inspection.dart';

class StartupInspectionService {
  /// 巡检系统自启动项数量。
  static Future<StartupInspectionResult> inspect() async {
    if (!Platform.isWindows) {
      return const StartupInspectionResult(
        ok: false,
        runKeyCount: 0,
        startupLinkCount: 0,
        message: '非Windows 平台，自启巡检已跳过',
      );
    }
    try {
      final ProcessResult result = await Process.run(
        'powershell',
        <String>[
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          _script,
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 12));
      if (result.exitCode != 0) {
        final String err = (result.stderr as String? ?? '').trim();
        return StartupInspectionResult(
          ok: false,
          runKeyCount: 0,
          startupLinkCount: 0,
          message: '自启巡检执行失败（退出码 ${result.exitCode}）'
              '${err.isEmpty ? '' : '：${_firstLine(err)}'}',
        );
      }
      final Map<String, String> kv = _parse((result.stdout as String? ?? '').trim());
      final int? runKeyCount = int.tryParse(kv['RUNKEY_COUNT'] ?? '');
      final int? linkCount = int.tryParse(kv['STARTUP_LNK'] ?? '');
      if (runKeyCount == null || linkCount == null) {
        return const StartupInspectionResult(
          ok: false,
          runKeyCount: 0,
          startupLinkCount: 0,
          message: '自启巡检返回无法解析的结果',
        );
      }
      return StartupInspectionResult(
        ok: true,
        runKeyCount: runKeyCount,
        startupLinkCount: linkCount,
        message: '已巡检注册表 Run 键 $runKeyCount 项与启动文件夹 $linkCount 项'
            '${runKeyCount == 0 ? '，未发现自启动项' : ''}',
      );
    } on Object catch (e) {
      return StartupInspectionResult(
        ok: false,
        runKeyCount: 0,
        startupLinkCount: 0,
        message: '自启巡检异常：$e',
      );
    }
  }

  /// 解析 `KEY=VALUE` 行。
  static Map<String, String> _parse(String out) {
    final Map<String, String> map = <String, String>{};
    for (final String line in out.split(RegExp(r'\r?\n'))) {
      final String t = line.trim();
      if (t.isEmpty) continue;
      final int idx = t.indexOf('=');
      if (idx > 0) map[t.substring(0, idx)] = t.substring(idx + 1).trim();
    }
    return map;
  }

  /// 错误信息取首行，避免整段堆栈刷屏。
  static String _firstLine(String s) {
    final List<String> lines = s.split(RegExp(r'\r?\n'));
    return lines.isEmpty ? s : lines.first.trim();
  }
}

/// PowerShell 脚本：只读统计自启动项数量。
const String _script = r'''
$ErrorActionPreference = 'Continue'
$runKeys = @(
  'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
  'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run',
  'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
)
$count = 0
foreach ($k in $runKeys) {
  if (Test-Path $k) {
    $props = Get-ItemProperty -Path $k -ErrorAction SilentlyContinue
    if ($props) {
      foreach ($p in $props.PSObject.Properties) {
        if ($p.Name -notmatch '^PS') { $count++ }
      }
    }
  }
}
$startupDirs = @(
  (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\StartUp'),
  (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup')
)
$lnk = 0
foreach ($d in $startupDirs) {
  if (Test-Path $d) { $lnk += @(Get-ChildItem -Path $d -Filter *.lnk -ErrorAction SilentlyContinue).Count }
}
Write-Output ('RUNKEY_COUNT=' + $count)
Write-Output ('STARTUP_LNK=' + $lnk)
''';
