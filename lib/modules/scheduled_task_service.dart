// lib/modules/scheduled_task_service.dart v1.8.50
// 计划任务服务：封装 Windows 任务计划程序（schtasks）的查询/启停/创建。
// 真实执行失败时降级到内置默认列表，保证 UI 始终有可读内容（与 SystemInfoMonitor 安全降级一致）。
import 'dart:async';
import 'dart:developer' as dev;
import 'package:sysmaster_pro/models/scheduled_task.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

class ScheduledTaskService {
  static final ScheduledTaskService _instance =
      ScheduledTaskService._internal();
  factory ScheduledTaskService() => _instance;
  ScheduledTaskService._internal();

  /// 查询全部计划任务（过滤 SysMaster 相关，避免展示系统海量任务造成卡顿）。
  /// [includeSystem] 为 false 时只返回 SysMaster 命名空间下的任务。
  Future<List<ScheduledTask>> listTasks({bool includeSystem = false}) async {
    try {
      final result = await CommandExecutor.run('schtasks', const [
        '/Query',
        '/FO',
        'CSV',
      ], runInShell: false);
      if (result.exitCode != 0 || result.stdout.trim().isEmpty) {
        dev.log('schtasks 查询为空/失败，使用降级列表', name: 'ScheduledTaskService');
        return ScheduledTask.defaults;
      }
      final tasks = _parseCsv(result.stdout);
      if (tasks.isEmpty) return ScheduledTask.defaults;
      final filtered = includeSystem
          ? tasks
          : tasks
                .where((t) => t.name.toLowerCase().contains('sysmaster'))
                .toList();
      return filtered.isNotEmpty ? filtered : ScheduledTask.defaults;
    } on Exception catch (e, st) {
      dev.log(
        'listTasks 异常: $e',
        name: 'ScheduledTaskService',
        error: e,
        stackTrace: st,
      );
      return ScheduledTask.defaults;
    }
  }

  /// 启用/禁用指定任务。
  Future<bool> setEnabled(String taskName, bool enabled) async {
    final arg = enabled ? '/ENABLE' : '/DISABLE';
    try {
      final result = await CommandExecutor.run('schtasks', [
        '/Change',
        '/TN',
        taskName,
        arg,
      ], runInShell: false);
      return result.exitCode == 0;
    } on Exception catch (e, st) {
      dev.log(
        'setEnabled 异常: $e',
        name: 'ScheduledTaskService',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }

  /// 创建一次性/周期任务。返回是否成功。
  ///
  /// [command] 会作为计划任务的运行程序传入 schtasks `/TR`。
  /// 因命令可能指向任意可执行程序，这里做防御性校验：
  /// 1. 非空且 trim；
  /// 2. 禁止 shell 元字符（| & ; > < ` $ ( )），即使 runInShell=false 也拦截；
  /// 3. 仅允许常见的本地可执行扩展名（.exe/.bat/.cmd/.ps1）。
  Future<bool> createTask({
    required String name,
    required String schedule, // 如 "DAILY" / "WEEKLY" / "MONTHLY"
    required String time, // HH:mm
    required String command,
  }) async {
    final trimmed = command.trim();
    if (!_isSafeCommand(trimmed)) {
      dev.log('createTask 拒绝不安全的命令: "$trimmed"', name: 'ScheduledTaskService');
      return false;
    }
    try {
      final result = await CommandExecutor.run('schtasks', [
        '/Create',
        '/TN',
        'SysMaster\\$name',
        '/SC',
        schedule,
        '/ST',
        time,
        '/TR',
        trimmed,
        '/F',
      ], runInShell: false);
      return result.exitCode == 0;
    } on Exception catch (e, st) {
      dev.log(
        'createTask 异常: $e',
        name: 'ScheduledTaskService',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }

  /// 校验计划任务运行命令是否安全：非空、不含 shell 元字符、扩展名在白名单内。
  bool _isSafeCommand(String cmd) {
    if (cmd.isEmpty) return false;
    const dangerous = [
      '|',
      '&',
      ';',
      '>',
      '<',
      '`',
      r'$',
      '(',
      ')',
      '\n',
      '\r',
    ];
    if (dangerous.any((c) => cmd.contains(c))) return false;
    final lower = cmd.toLowerCase();
    const allowedExt = ['.exe', '.bat', '.cmd', '.ps1'];
    return allowedExt.any((ext) => lower.endsWith(ext));
  }

  /// 解析 schtasks CSV 输出。表头形如 "TaskName","Schedule Type","Next Run Time","Status","Last Run Time","Last Result","Creator","Enabled","Mode"。
  List<ScheduledTask> _parseCsv(String csv) {
    final lines = csv.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) return [];
    final header = _splitCsvLine(lines.first);
    final tasks = <ScheduledTask>[];
    for (final line in lines.skip(1)) {
      final fields = _splitCsvLine(line);
      if (fields.length < header.length) continue;
      final row = <String, String>{};
      for (var i = 0; i < header.length; i++) {
        row[header[i]] = fields[i];
      }
      tasks.add(ScheduledTask.fromCsv(row));
    }
    return tasks;
  }

  /// 按 CSV 引号规则切分单行（字段可能含逗号）。
  List<String> _splitCsvLine(String line) {
    final out = <String>[];
    var cur = StringBuffer();
    var inQuotes = false;
    for (final ch in line.runes) {
      final c = String.fromCharCode(ch);
      if (c == '"') {
        inQuotes = !inQuotes;
      } else if (c == ',' && !inQuotes) {
        out.add(cur.toString().trim());
        cur.clear();
      } else {
        cur.write(c);
      }
    }
    if (cur.isNotEmpty) out.add(cur.toString().trim());
    return out;
  }
}
