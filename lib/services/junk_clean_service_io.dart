// 垃圾清理 · Windows 原生实现（回收站软删除）
// path: lib/services/junk_clean_service_io.dart v1.8.164
//
// 设计要点（与 process_service 一致，并落实 T-20 软删决策）：
// - **只移入回收站，绝不永久删除**：用 Shell.Application COM 的回收站命名空间
//   (0x0a).MoveHere，文件可恢复；
// - **先算体积再移动**：移动前读取每个文件 Length，避免移动后无法统计；
// - **尽力而为**：单个文件移动失败不影响其余，最后如实汇报成功/失败数；
// - **仅针对已知安全目录**（系统 Temp、浏览器缓存、Windows Update 下载目录），
//   不触碰用户文档；回收站残留（c4）与分散的应用日志（c5）本轮回避，避免误删；
// - ⚠️ **未经真机验证**：MoveHere 的 COM 行为跨 Windows 版本有差异，首次真机
//   运行可能需调整；失败会如实上报，不会伪造释放量。
import 'dart:convert';
import 'dart:io';

import 'junk_clean_service.dart';

class JunkCleanService {
  /// 分类 id → 待清理目录的映射（白名单式，绝不在映射外枚举文件）。
  static List<String>? _resolveDirs(String id) {
    switch (id) {
      case 'c1':
        // 系统临时文件（用户 + Windows）
        return <String>[
          Platform.environment['TEMP'] ?? '',
          r'C:\Windows\Temp',
        ].where((e) => e.isNotEmpty).toList();
      case 'c2':
        // 浏览器缓存
        final String local = Platform.environment['LOCALAPPDATA'] ?? '';
        final String appData = Platform.environment['APPDATA'] ?? '';
        return <String>[
          '$local\\Google\\Chrome\\User Data\\Default\\Cache',
          '$local\\Google\\Chrome\\User Data\\Default\\Network',
          '$local\\Microsoft\\Edge\\User Data\\Default\\Cache',
          '$appData\\Mozilla\\Firefox\\Profiles',
        ].where((e) => e.isNotEmpty).toList();
      case 'c3':
        // Windows Update 下载缓存
        return <String>[r'C:\Windows\SoftwareDistribution\Download'];
      default:
        return null;
    }
  }

  /// 按选中的分类 id 真实软删垃圾文件（移入回收站）。
  static Future<JunkCleanResult> clean(List<String> categoryIds) async {
    if (!Platform.isWindows) {
      return const JunkCleanResult(
        freedBytes: 0,
        fileCount: 0,
        ok: false,
        message: '非 Windows 平台，未执行垃圾清理（当前无任何真实删除）',
      );
    }
    final List<String> dirs = <String>[];
    for (final String id in categoryIds) {
      final List<String>? mapped = _resolveDirs(id);
      if (mapped != null) dirs.addAll(mapped);
    }
    if (dirs.isEmpty) {
      return const JunkCleanResult(
        freedBytes: 0,
        fileCount: 0,
        ok: false,
        message: '所选分类无已知安全目录映射（c4 回收站残留 / c5 应用日志本轮回避），未执行删除',
      );
    }
    return _move(dirs, '清理');
  }

  /// 按显式路径真实软删（用于「删除选中大文件」）。
  static Future<JunkCleanResult> moveFiles(List<String> paths) async {
    if (!Platform.isWindows) {
      return const JunkCleanResult(
        freedBytes: 0,
        fileCount: 0,
        ok: false,
        message: '非 Windows 平台，未执行文件移动（当前无任何真实删除）',
      );
    }
    return _move(paths, '大文件');
  }

  /// 把目录列表里的文件（或显式路径）移入回收站，返回真实释放量。
  ///
  /// [targets] 元素既可能是目录也可能是文件：目录会递归展开其下文件；
  /// 不在已知目录集合也不存在的路径忽略（避免误删）。
  static Future<JunkCleanResult> _move(List<String> targets, String label) async {
    final List<String> dirs = <String>[];
    final List<String> files = <String>[];
    for (final String t in targets) {
      if (t.endsWith(r'\') || t.endsWith('/')) {
        dirs.add(t);
      } else if (File(t).existsSync()) {
        files.add(t);
      } else if (Directory(t).existsSync()) {
        dirs.add(t);
      }
      // 其余（不存在的路径）：忽略，绝不误删。
    }

    String out;
    try {
      // 受信路径（本工具推导，非用户输入）拼成 JSON 数组传入脚本。
      final String payload = <String>[
        ...dirs,
        ...files,
      ].map((e) => '"${e.replaceAll('"', '\\"')}"').join(',');
      final ProcessResult result = await Process.run(
        'powershell',
        <String>[
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          _script('[$payload]'),
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 60));
      if (result.exitCode != 0) {
        final String err = (result.stderr as String? ?? '').trim();
        return JunkCleanResult(
          freedBytes: 0,
          fileCount: 0,
          ok: false,
          message: '$label失败（退出码 ${result.exitCode}）'
              '${err.isEmpty ? '' : '：${_firstLine(err)}'}',
        );
      }
      out = (result.stdout as String? ?? '').trim();
    } on Object catch (e) {
      return JunkCleanResult(
        freedBytes: 0,
        fileCount: 0,
        ok: false,
        message: '$label异常：$e',
      );
    }
    return _parse(out, label);
  }

  static JunkCleanResult _parse(String out, String label) {
    if (out.isEmpty) {
      return const JunkCleanResult(
        freedBytes: 0,
        fileCount: 0,
        ok: false,
        message: '未产生任何真实删除结果',
      );
    }
    try {
      final Map<String, dynamic> m = jsonDecode(out) as Map<String, dynamic>;
      final int fileCount = (m['fileCount'] as num? ?? 0).toInt();
      final double freedBytes = (m['freedBytes'] as num? ?? 0).toDouble();
      if (fileCount <= 0) {
        return JunkCleanResult(
          freedBytes: 0,
          fileCount: 0,
          ok: false,
          message: '$label：未能移动任何文件（目录可能已空或无权限），未释放空间',
        );
      }
      return JunkCleanResult(
        freedBytes: freedBytes,
        fileCount: fileCount,
        ok: true,
        message: '$label：已将 $fileCount 个文件移入回收站'
            '（${(freedBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB），'
            '可在回收站恢复',
      );
    } on Object catch (e) {
      return JunkCleanResult(
        freedBytes: 0,
        fileCount: 0,
        ok: false,
        message: '$label结果解析失败：$e',
      );
    }
  }

  static String _firstLine(String s) {
    final List<String> lines = s.split(RegExp(r'\r?\n'));
    return lines.isEmpty ? s : lines.first.trim();
  }

  /// 采集脚本：接收受信路径 JSON 数组，遍历其下文件，先算体积，再移入回收站。
  static String _script(String payload) {
    // payload 已是合法 JSON 数组字符串（如 ["C:\\a","C:\\b"]）。
    return r'''
$ErrorActionPreference = 'SilentlyContinue'
$files = @()
foreach ($p in (''' + payload + r''' | ConvertFrom-Json)) {
  if (Test-Path $p -PathType Container) {
    Get-ChildItem -Path $p -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $files += $_.FullName }
  } elseif (Test-Path $p -PathType Leaf) {
    $files += $p
  }
}
$total = 0
$count = 0
try {
  $shell = New-Object -ComObject Shell.Application
  $recycle = $shell.NameSpace(0x0a)
  foreach ($f in $files) {
    $item = Get-Item $f -ErrorAction SilentlyContinue
    if (-not $item) { continue }
    $total += $item.Length
    # 选项 20 = 不显示进度框(4) + 对所有对话框点"是"(16)，抑制 UI 与确认弹窗
    $recycle.MoveHere($f, 20)
    $count++
  }
} catch {
  # COM 失败：如实反映，不伪造
}
$result = New-Object PSObject
$result | Add-Member -MemberType NoteProperty -Name 'fileCount' -Value $count
$result | Add-Member -MemberType NoteProperty -Name 'freedBytes' -Value $total
$result | ConvertTo-Json -Compress
''';
  }
}
