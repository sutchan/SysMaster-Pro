// 日志归档 · Windows 原生实现（只读扫描，不做任何删除/移动）
// path: lib/services/log_archive_io.dart v1.8.155
//
// 对应任务 T-16 续。范围与安全约束：
// - **只读**：仅枚举文件元数据（LastWriteTime / Length），不删除、不移动、不改写；
// - 扫描范围限定在 `%TEMP%` 日志文件（*.log），**不递归**整盘，避免长尾超时；
// - 保留期由调用方传入（默认 30 天），仅统计**已过期**的文件数与体积；
// - 异常一律回退 ok=false，不把「扫不到」报成「无过期日志」。
import 'dart:io';

import 'log_archive.dart';

class LogArchiveService {
  /// 扫描早于保留期的日志文件并统计数量与体积。
  static Future<LogArchiveResult> scan({int retentionDays = 30}) async {
    if (!Platform.isWindows) {
      return const LogArchiveResult(
        ok: false,
        expiredFileCount: 0,
        expiredSizeMB: 0,
        message: '非 Windows 平台，日志归档巡检已跳过',
      );
    }
    // 保留期做入参兜底：<=0 会让所有文件都判为过期，语义错误。
    final int days = retentionDays > 0 ? retentionDays : 30;
    final String script = _script.replaceAll('__RETENTION_DAYS__', '$days');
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
      ).timeout(const Duration(seconds: 20));
      if (result.exitCode != 0) {
        final String err = (result.stderr as String? ?? '').trim();
        return LogArchiveResult(
          ok: false,
          expiredFileCount: 0,
          expiredSizeMB: 0,
          message: '日志归档巡检失败（退出码 ${result.exitCode}）'
              '${err.isEmpty ? '' : '：${_firstLine(err)}'}',
        );
      }
      final Map<String, String> kv = _parse((result.stdout as String? ?? '').trim());
      final int? count = int.tryParse(kv['EXPIRED_COUNT'] ?? '');
      final double? sizeMB = double.tryParse(kv['EXPIRED_MB'] ?? '');
      if (count == null || sizeMB == null) {
        return const LogArchiveResult(
          ok: false,
          expiredFileCount: 0,
          expiredSizeMB: 0,
          message: '日志归档巡检返回无法解析的结果',
        );
      }
      return LogArchiveResult(
        ok: true,
        expiredFileCount: count,
        expiredSizeMB: sizeMB,
        message: count == 0
            ? '已巡检临时目录日志，未发现超过 $days 天的待归档文件'
            : '已巡检临时目录日志，发现 $count 个超过 $days 天的待归档文件'
                '（合计 ${sizeMB.toStringAsFixed(2)} MB，尚未删除）',
      );
    } on Object catch (e) {
      return LogArchiveResult(
        ok: false,
        expiredFileCount: 0,
        expiredSizeMB: 0,
        message: '日志归档巡检异常：$e',
      );
    }
  }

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

  static String _firstLine(String s) {
    final List<String> lines = s.split(RegExp(r'\r?\n'));
    return lines.isEmpty ? s : lines.first.trim();
  }
}

/// PowerShell 脚本：只读统计过期日志文件数量与体积。
const String _script = r'''
$ErrorActionPreference = 'Continue'
$cutoff = (Get-Date).AddDays(-__RETENTION_DAYS__)
$files = @(Get-ChildItem -Path $env:TEMP -Filter *.log -File -ErrorAction SilentlyContinue |
           Where-Object { $_.LastWriteTime -lt $cutoff })
$count = $files.Count
$bytes = 0
foreach ($f in $files) { $bytes += $f.Length }
$mb = [math]::Round($bytes / 1MB, 2)
Write-Output ('EXPIRED_COUNT=' + $count)
Write-Output ('EXPIRED_MB=' + $mb)
''';
