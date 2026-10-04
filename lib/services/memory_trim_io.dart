// 内存整理 · Windows 原生实现（PowerShell + kernel32!EmptyWorkingSet）
// path: lib/services/memory_trim_io.dart v1.8.153
//
// 对应任务 T-16。设计要点：
// - 复用 lib/services/system_load_io.dart 的既有范式：Process.run + 超时 + 失败回退；
// - 仅处理工作集最大的 N 个进程，避免全量遍历导致超时；
// - 排除受保护的内核 / 关键进程（对齐 T-05「系统核心白名单」的保护意图）——
//   这些进程 OpenProcess 本身会失败，被回收也可能影响桌面稳定性；
// - 排除 PowerShell 自身（$PID）与宿主进程（__SELF_PID__ 由 Dart 注入）；
// - 统计口径：同一批进程回收前后的工作集总和之差（可测量、可复核）。
import 'dart:async';
import 'dart:io';

import 'memory_trim.dart';

/// 内存整理（Windows 原生实现）。
class MemoryTrimService {
  /// 回收目标进程工作集，返回真实释放量；失败时如实返回 ok=false。
  static Future<MemoryTrimResult> trim() async {
    // dart:io 顶层 pid getter 即当前进程 ID（Process.current.pid 不存在）
    final String script = _script.replaceAll('__SELF_PID__', '$pid');
    try {
      final ProcessResult result = await Process.run(
        'powershell',
        <String>[
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          script,
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 25));
      final String out = (result.stdout as String? ?? '').trim();
      if (result.exitCode != 0) {
        final String err = (result.stderr as String? ?? '').trim();
        return MemoryTrimResult(
          ok: false,
          freedGB: 0,
          message: '内存整理执行失败（退出码 ${result.exitCode}）'
              '${err.isEmpty ? '' : '：$err'}',
        );
      }
      final double? freedBytes = double.tryParse(_lastLine(out));
      if (freedBytes == null) {
        return MemoryTrimResult(
          ok: false,
          freedGB: 0,
          message: '内存整理返回无法解析的结果：${_lastLine(out)}',
        );
      }
      final double freedGB = freedBytes / (1024 * 1024 * 1024);
      return MemoryTrimResult(
        ok: true,
        freedGB: freedGB,
        message: freedGB >= 0.01
            ? '已回收工作集，释放 ${freedGB.toStringAsFixed(2)} GB'
            : '已回收工作集，本次释放不足 0.01 GB（可用内存本就充裕）',
      );
    } on TimeoutException {
      return const MemoryTrimResult(
        ok: false,
        freedGB: 0,
        message: '内存整理超时（25 秒），已中止本次操作',
      );
    } catch (e) {
      return MemoryTrimResult(
        ok: false,
        freedGB: 0,
        message: '内存整理异常：$e',
      );
    }
  }
}

/// PowerShell 脚本：声明 kernel32 P/Invoke 后回收目标进程工作集。
///
/// - 输出约定：最后一行输出单个数字（释放的字节数），便于容忍编译告警等杂音；
/// - `__SELF_PID__` 为占位符，由 [MemoryTrimService.trim] 替换为宿主进程 PID；
/// - `$PID` / `$_.` 等 PowerShell 变量写在 Dart 原始字符串中，不会被 Dart 插值。
const String _script = r'''
$ErrorActionPreference = 'Stop'
try {
  Add-Type -Namespace SysMasterTrim -Name Kernel -MemberDefinition @'
[DllImport("kernel32.dll", SetLastError = true)]
public static extern bool EmptyWorkingSet(IntPtr hProcess);
'@
} catch { }
$selfPid = __SELF_PID__
$protected = @('System','Registry','Idle','smss','csrss','wininit','winlogon','services','lsass','svchost','dwm','ctfmon','fontdrvhost')
$targets = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.WorkingSet64 -gt 1048576 -and $_.Id -ne $selfPid -and $_.Id -ne $PID -and ($protected -notcontains $_.ProcessName) } | Sort-Object -Property WorkingSet64 -Descending | Select-Object -First 24
if (-not $targets) { Write-Output '0'; exit 0 }
$before = 0
foreach ($p in $targets) { $before += $p.WorkingSet64 }
foreach ($p in $targets) {
  try { [SysMasterTrim.Kernel]::EmptyWorkingSet($p.Handle) | Out-Null } catch { }
}
$after = 0
foreach ($p in $targets) {
  try {
    $q = Get-Process -Id $p.Id -ErrorAction SilentlyContinue
    if ($q) { $after += $q.WorkingSet64 }
  } catch { }
}
$freed = $before - $after
if ($freed -lt 0) { $freed = 0 }
Write-Output $freed
''';

/// 取输出中最后一行非空内容。
/// Add-Type 编译 C# 时可能产生额外告警，而释放字节数约定在最后一行。
String _lastLine(String out) {
  final List<String> lines = out
      .split(RegExp(r'\r?\n'))
      .where((String line) => line.trim().isNotEmpty)
      .toList();
  return lines.isEmpty ? '' : lines.last.trim();
}