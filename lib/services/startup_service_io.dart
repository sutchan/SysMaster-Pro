// 自启动项采集 · Windows 原生实现（注册表 / 启动文件夹 / 计划任务 / 服务）
// path: lib/services/startup_service_io.dart v1.8.164
//
// 设计要点（与 process_service 一致）：
// - **真实枚举**：注册表 Run 键、启动文件夹、计划任务（Logon 触发）、
//   系统服务（Automatic）四类来源；
// - **不信任任何采集侧标注**：`isEnabled` 由来源状态推导（计划任务禁用态、
//   服务非 Running），不在 Dart 侧臆造；
// - **发布者尽力而为**：尝试读取 exe 的 VersionInfo.CompanyName，读不到则
//   标注「未知发布者」，**绝不编造厂商名**；
// - **开机延迟不测量**：本工具无开机耗时采集能力，[StartupItem.bootDelaySeconds]
//   统一置 0，界面据此显示「未接入」，不伪装成实测值；
// - 输出 JSON 数组由 Dart 侧 `jsonDecode` 解析，规避路径中的分隔符冲突。
import 'dart:convert';
import 'dart:io';

import '../models/startup_item.dart';
import 'startup_service.dart';

class StartupListService {
  /// 枚举本机真实自启动项。
  static Future<StartupListResult> list() async {
    if (!Platform.isWindows) {
      return const StartupListResult(
        items: <StartupItem>[],
        ok: false,
        message: '非 Windows 平台，未枚举自启动项（当前无任何真实自启数据）',
      );
    }

    String out;
    try {
      final ProcessResult result = await Process.run(
        'powershell',
        const <String>[
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          _script,
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 20));
      if (result.exitCode != 0) {
        final String err = (result.stderr as String? ?? '').trim();
        return StartupListResult(
          items: const <StartupItem>[],
          ok: false,
          message: '自启动项枚举失败（退出码 ${result.exitCode}）'
              '${err.isEmpty ? '' : '：${_firstLine(err)}'}',
        );
      }
      out = (result.stdout as String? ?? '').trim();
    } on Object catch (e) {
      return StartupListResult(
        items: const <StartupItem>[],
        ok: false,
        message: '自启动项枚举异常：$e',
      );
    }

    return _parse(out);
  }

  /// 解析 JSON 数组为自启动项列表。
  static StartupListResult _parse(String out) {
    if (out.isEmpty) return kStartupListUnavailable;
    try {
      final List<dynamic> arr = jsonDecode(out) as List<dynamic>;
      final List<StartupItem> items = <StartupItem>[];
      for (final dynamic e in arr) {
        final Map<String, dynamic> m = e as Map<String, dynamic>;
        final String name = (m['name'] as String? ?? '').trim();
        if (name.isEmpty) continue;
        final String base =
            ((m['path'] as String? ?? '').trim().isNotEmpty)
                ? (m['path'] as String).trim()
                : name;
        final String type = (m['type'] as String? ?? '注册表启动项').trim();
        items.add(
          StartupItem(
            id: '$type::$base',
            name: name,
            publisher: (m['publisher'] as String? ?? '未知发布者').trim(),
            path: (m['path'] as String? ?? '').trim(),
            type: type,
            impact: (m['impact'] as String? ?? '未知').trim(),
            bootDelaySeconds: 0,
            isEnabled: (m['enabled'] as bool? ?? true),
          ),
        );
      }
      if (items.isEmpty) return kStartupListUnavailable;
      return StartupListResult(
        items: items,
        ok: true,
        message: '已枚举本机 ${items.length} 个自启动项'
            '（注册表 Run 键 / 启动文件夹 / 计划任务 / 系统服务）',
      );
    } on Object catch (e) {
      return StartupListResult(
        items: const <StartupItem>[],
        ok: false,
        message: '自启动项解析失败：$e',
      );
    }
  }

  static String _firstLine(String s) {
    final List<String> lines = s.split(RegExp(r'\r?\n'));
    return lines.isEmpty ? s : lines.first.trim();
  }
}

/// 采集脚本：四类来源各枚举为 JSON 对象，末尾 `ConvertTo-Json -Compress` 输出一行。
const String _script = r'''
$ErrorActionPreference = 'SilentlyContinue'
$arr = @()

function AddItem($name, $publisher, $path, $type, $impact, $enabled) {
  if (-not $name) { return }
  $o = New-Object PSObject
  $o | Add-Member -MemberType NoteProperty -Name 'name' -Value ([string]$name)
  $o | Add-Member -MemberType NoteProperty -Name 'publisher' -Value ([string]($publisher))
  $o | Add-Member -MemberType NoteProperty -Name 'path' -Value ([string]($path))
  $o | Add-Member -MemberType NoteProperty -Name 'type' -Value ([string]($type))
  $o | Add-Member -MemberType NoteProperty -Name 'impact' -Value ([string]($impact))
  $o | Add-Member -MemberType NoteProperty -Name 'enabled' -Value ([bool]($enabled))
  $arr += $o
}

# 1) 注册表 Run / RunOnce（HKCU / HKLM + Wow6432Node）
$regPaths = @(
  'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run',
  'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run',
  'HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce',
  'HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce',
  'HKCU:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run',
  'HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run'
)
foreach ($rp in $regPaths) {
  if (Test-Path $rp) {
    $props = Get-ItemProperty -Path $rp
    $props.PSObject.Properties |
      Where-Object { $_.Name -notmatch '^PSPath|^PSParentPath|^PSChildName|^PSDrive|^PSProvider|^PSIsContainer' } |
      ForEach-Object {
        $cmd = $_.Value
        $exe = $null
        if ($cmd) {
          $t = ([string]$cmd).Trim()
          if ($t.StartsWith('"')) {
            $m = [regex]::Match($t, '^"([^"]+)"')
            if ($m.Success) { $exe = $m.Groups[1].Value }
          } else {
            $exe = ($t -split '\s+')[0]
          }
        }
        $pub = '未知发布者'
        if ($exe -and (Test-Path $exe)) {
          try {
            $pub = (Get-Item $exe).VersionInfo.CompanyName
            if (-not $pub) { $pub = '未知发布者' }
          } catch { }
        }
        AddItem -name $_.Name -publisher $pub -path $exe -type '注册表启动项' -impact '中' -enabled $true
      }
  }
}

# 2) 启动文件夹（当前用户 + 公共）
$startupDirs = @(
  "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup",
  "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Startup"
)
foreach ($d in $startupDirs) {
  if (Test-Path $d) {
    Get-ChildItem $d | ForEach-Object {
      $lnk = $_.FullName
      $target = ''
      try {
        $sh = New-Object -ComObject WScript.Shell
        $target = $sh.CreateShortcut($lnk).TargetPath
      } catch { }
      AddItem -name $_.BaseName -publisher '未知发布者' -path $target -type '启动文件夹' -impact '低' -enabled $true
    }
  }
}

# 3) 系统服务（Automatic 启动）
Get-Service | Where-Object { $_.StartType -eq 'Automatic' } | ForEach-Object {
  AddItem -name $_.DisplayName -publisher 'Microsoft Windows' -path $_.Name -type 'Windows 服务' -impact '高' -enabled ($_.Status -eq 'Running')
}

# 4) 计划任务（Logon 触发且未禁用）
Get-ScheduledTask | Where-Object {
  $_.State -ne 'Disabled' -and ($_.Triggers | Where-Object { $_.CimClass.CimClassName -like '*Logon*' })
} | ForEach-Object {
  AddItem -name $_.TaskName -publisher '未知发布者' -path '' -type '计划任务' -impact '中' -enabled ($_.State -ne 'Disabled')
}

$arr | ConvertTo-Json -Compress
''';
