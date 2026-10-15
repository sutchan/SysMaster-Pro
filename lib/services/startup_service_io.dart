// 自启动项采集 · Windows 原生实现（注册表 / 启动文件夹 / 计划任务 / 服务）
// path: lib/services/startup_service_io.dart v1.8.166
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
import 'startup_service_script.dart';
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
          kStartupEnumerationScript,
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
  ///
  /// 容忍 PowerShell 单元素退化为对象（`{"name":...}`）——脚本侧已用
  /// `-InputObject @()` 修正，此处再做一层防御。
  static StartupListResult _parse(String out) {
    if (out.isEmpty) return kStartupListUnavailable;
    try {
      final Object? decoded = jsonDecode(out);
      final List<dynamic> arr = decoded is List<dynamic>
          ? decoded
          : <dynamic>[if (decoded is Map<String, dynamic>) decoded];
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
