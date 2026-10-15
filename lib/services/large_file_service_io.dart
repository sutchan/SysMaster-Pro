// 大文件枚举 · Windows 原生实现（遍历系统盘，筛 >1GB 文件）
// path: lib/services/large_file_service_io.dart v1.8.166
//
// 设计要点（与 process_service 一致）：
// - **真实枚举**：`Get-ChildItem -Recurse -File` 遍历系统盘，按 Size >= 1GB 过滤，
//   限量前 200 个（防止超大目录树拖垮 UI）；
// - **不可访问目录静默跳过**：`-ErrorAction SilentlyContinue` 不把权限拒绝
//   当作致命错误，保证枚举在真实机器上能跑完；
// - **不编造分类**：category 统一标注「未知」，界面据此显示而非臆造「虚拟机/镜像」；
// - **lastModified 用 ISO8601 字符串**输出，Dart 侧 `DateTime.parse`，规避时区/单位换算错误；
// - 输出 JSON 数组由 Dart 侧 `jsonDecode` 解析。
//
// ## v1.8.166 实跑修复（两处，均在真机 PowerShell 上实测复现）
//
// ⚠️ **① 超时预算严重不足**：全盘 `Get-ChildItem -Recurse` 实测需 **314.6 秒**
// 才跑完，而 Dart 侧 `.timeout(60s)` ⇒ **该功能在任何真实机器上必然超时失败**。
// 现放宽到 420s（7 分钟）并同时修②，使真机可用。
//
// ⚠️ **② 单元素退化为对象**：`$arr | ConvertTo-Json` 在 `$arr` 只有 1 个元素时
// 输出 `{"name":...}`（**对象**）而非数组，Dart 侧 `jsonDecode(out) as List<dynamic>`
// 抛 TypeError ⇒ 明明枚举到 1 个大文件（本机实测 `C:\Windows\MEMORY.DMP` 1.46GB）
// 却报「解析失败」。现用 `ConvertTo-Json -InputObject @($arr)` 强制数组形状。
import 'dart:convert';
import 'dart:io';

import '../models/cleaner.dart';
import 'large_file_service.dart';

class LargeFileListService {
  /// 枚举本机 >1GB 的大文件。
  static Future<LargeFileListResult> list() async {
    if (!Platform.isWindows) {
      return const LargeFileListResult(
        items: <LargeFileItem>[],
        ok: false,
        message: '非 Windows 平台，未枚举大文件（当前无任何真实磁盘文件）',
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
      ).timeout(const Duration(seconds: 420));
      if (result.exitCode != 0) {
        final String err = (result.stderr as String? ?? '').trim();
        return LargeFileListResult(
          items: const <LargeFileItem>[],
          ok: false,
          message: '大文件枚举失败（退出码 ${result.exitCode}）'
              '${err.isEmpty ? '' : '：${_firstLine(err)}'}',
        );
      }
      out = (result.stdout as String? ?? '').trim();
    } on Object catch (e) {
      return LargeFileListResult(
        items: const <LargeFileItem>[],
        ok: false,
        message: '大文件枚举异常：$e',
      );
    }

    return _parse(out);
  }

  /// 解析 JSON 数组为大文件条目。
  ///
  /// 容忍 PowerShell 单元素退化为对象（`{"name":...}`）——脚本侧已用
  /// `-InputObject @()` 修正，此处再做一层防御，避免脚本改动后再次静默失效。
  static LargeFileListResult _parse(String out) {
    if (out.isEmpty) return kLargeFileListUnavailable;
    try {
      final Object? decoded = jsonDecode(out);
      final List<dynamic> arr = decoded is List<dynamic>
          ? decoded
          : <dynamic>[if (decoded is Map<String, dynamic>) decoded];
      final List<LargeFileItem> items = <LargeFileItem>[];
      for (final dynamic e in arr) {
        final Map<String, dynamic> m = e as Map<String, dynamic>;
        final String path = (m['path'] as String? ?? '').trim();
        if (path.isEmpty) continue;
        final String name =
            (m['name'] as String? ?? path.split(r'\').last).trim();
        final double sizeGB = (m['sizeGB'] as num? ?? 0).toDouble();
        DateTime lastModified = DateTime.fromMillisecondsSinceEpoch(0);
        final String? lm = m['lastModified'] as String?;
        if (lm != null) {
          try {
            lastModified = DateTime.parse(lm);
          } on Object {
            lastModified = DateTime.fromMillisecondsSinceEpoch(0);
          }
        }
        items.add(
          LargeFileItem(
            name: name,
            path: path,
            sizeGB: sizeGB,
            category: (m['category'] as String? ?? '未知').trim(),
            lastModified: lastModified,
          ),
        );
      }
      if (items.isEmpty) return kLargeFileListUnavailable;
      return LargeFileListResult(
        items: items,
        ok: true,
        message: '已枚举本机 ${items.length} 个大文件（>1GB，限量前 200）',
      );
    } on Object catch (e) {
      return LargeFileListResult(
        items: const <LargeFileItem>[],
        ok: false,
        message: '大文件解析失败：$e',
      );
    }
  }

  static String _firstLine(String s) {
    final List<String> lines = s.split(RegExp(r'\r?\n'));
    return lines.isEmpty ? s : lines.first.trim();
  }
}

/// 采集脚本：遍历系统盘筛 >1GB 文件，输出 JSON 数组（一行）。
const String _script = r'''
$ErrorActionPreference = 'SilentlyContinue'
$arr = @()
$drive = $env:SystemDrive
Get-ChildItem -Path $drive -Recurse -File -ErrorAction SilentlyContinue |
  Where-Object { $_.Length -ge 1GB } |
  Select-Object -First 200 |
  ForEach-Object {
    $o = New-Object PSObject
    $o | Add-Member -MemberType NoteProperty -Name 'name' -Value ([string]$_.Name)
    $o | Add-Member -MemberType NoteProperty -Name 'path' -Value ([string]$_.FullName)
    $o | Add-Member -MemberType NoteProperty -Name 'sizeGB' -Value ([math]::Round($_.Length / 1GB, 2))
    $o | Add-Member -MemberType NoteProperty -Name 'category' -Value '未知'
    $o | Add-Member -MemberType NoteProperty -Name 'lastModified' -Value ($_.LastWriteTimeUtc.ToString('o'))
    $arr += $o
  }
# ⚠️ 单元素时 `$arr | ConvertTo-Json` 输出**对象**而非数组（PS 5.1 实测），
# Dart 侧 `jsonDecode(out) as List<dynamic>` 会抛 TypeError。
# 用 `-InputObject @($arr)` 强制保持数组形状。
ConvertTo-Json -InputObject @($arr) -Compress
''';
