// lib/utils/duplicate_type_scanner.dart
//
// 跨文件顶层类型重名检测核心逻辑（Q15 防复发护栏的可测内核）。
// 供 scripts/check_duplicate_types.dart 与对应单元测试（Q8）复用；
// 本文件只做纯扫描与判定，不触发任何进程退出 / 打印副作用。
import 'dart:io';

/// 顶层类型声明匹配：abstract/sealed 修饰符可选，class/enum/mixin/extension 后跟名称；
/// 同时兼容 `extension type X`（Dart 3 扩展类型）与 `extension X on Y`。
final _declRe = RegExp(
  r'^\s*(?:abstract\s+|sealed\s+)?'
  r'(?:class|enum|mixin|extension)(?:\s+type)?\s+([A-Za-z_]\w*)',
);

/// 默认白名单：跨文件重名但暂未处理的类型名集合。
///
/// 当前含 Q11 审计补全后发现、待专项（Q16）收敛的 5 组同名不同义类型：
///   OptimizationSuggestion / LogLevel / LogEntry / MemoryUsage / MemoryCleanupResult
/// 它们与 disk_info / NetworkAdapter 同类，属历史 split-brain 重复声明
/// （声明于不同目录、字段/语义不完全一致）。收敛前列入白名单仅告警不阻断；
/// 专项修复后从此处移除，即可恢复对它们的硬门禁。
const _defaultAllowlist = {
  'OptimizationSuggestion',
  'LogLevel',
  'LogEntry',
  'MemoryUsage',
  'MemoryCleanupResult',
};

/// 扫描 [rootPath] 下所有 .dart 文件的顶层类型声明，返回 `类型名 -> 位置列表`。
///
/// 位置格式为 `相对路径:行号`（已统一为正斜杠）。代码生成产物
/// （`*.g.dart` / `*.freezed.dart`）会被跳过，避免误报。
Map<String, List<String>> scanTopLevelTypes(String rootPath) {
  final dir = Directory(rootPath);
  final byName = <String, List<String>>{};
  if (!dir.existsSync()) return byName;

  final files = dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  for (final f in files) {
    final path = f.path.replaceAll(r'\', '/');
    if (path.endsWith('.g.dart') || path.endsWith('.freezed.dart')) continue;
    final lines = f.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      final m = _declRe.firstMatch(lines[i]);
      if (m != null) {
        final name = m.group(1)!;
        byName.putIfAbsent(name, () => []).add('$path:${i + 1}');
      }
    }
  }
  return byName;
}

/// 返回 [rootPath] 中跨文件重复且不在 [allowlist] 的顶层类型名 -> 位置列表。
///
/// 判定规则：
/// - 仅单文件声明的类型不计入（同名但只一处声明属正常）；
/// - 命中 [allowlist] 的类型不计入（仅告警、不阻断，留给专项处理）。
Map<String, List<String>> findCrossFileDuplicates(
  String rootPath, {
  Set<String> allowlist = _defaultAllowlist,
}) {
  final byName = scanTopLevelTypes(rootPath);
  final result = <String, List<String>>{};
  byName.forEach((name, locs) {
    if (locs.length < 2) return;
    if (allowlist.contains(name)) return;
    result[name] = locs;
  });
  return result;
}
