// lib/modules/maintenance_task_service.dart v1.8.50
// 维护任务执行引擎：通过 CommandExecutor 运行预设的只读/分析型系统命令，返回结果。
import 'dart:developer' as dev;
import 'package:sysmaster_pro/models/maintenance_task.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

class MaintenanceTaskService {
  static final MaintenanceTaskService _instance =
      MaintenanceTaskService._internal();
  factory MaintenanceTaskService() => _instance;
  MaintenanceTaskService._internal();

  /// 执行单个维护任务。命令均为只读/分析模式（见 MaintenanceTask.defaults）。
  /// [task] 待执行的任务；[timeout] 默认 60s（部分扫描耗时较长）。
  Future<MaintenanceRunResult> runTask(
    MaintenanceTask task, {
    Duration timeout = const Duration(seconds: 60),
  }) async {
    final stopwatch = Stopwatch()..start();
    if (task.command.isEmpty) {
      return MaintenanceRunResult(
        success: false,
        output: '任务命令为空，无法执行。',
        elapsed: stopwatch.elapsed,
      );
    }
    try {
      final executable = task.command.first;
      final arguments = task.command.skip(1).toList();
      final result = await CommandExecutor.run(
        executable,
        arguments,
        timeout: timeout,
      );
      stopwatch.stop();
      final success = result.exitCode == 0;
      final output = result.stdout.isNotEmpty ? result.stdout : result.stderr;
      dev.log(
        '维护任务 ${task.id} 完成: exit=${result.exitCode}',
        name: 'MaintenanceTaskService',
      );
      return MaintenanceRunResult(
        success: success,
        output: output.trim().isEmpty
            ? (success ? '执行成功，无输出。' : '执行失败。')
            : output.trim(),
        elapsed: stopwatch.elapsed,
      );
    } on Exception catch (e, st) {
      stopwatch.stop();
      dev.log(
        'runTask 异常: $e',
        name: 'MaintenanceTaskService',
        error: e,
        stackTrace: st,
      );
      return MaintenanceRunResult(
        success: false,
        output: '执行异常: ${ErrorMessageSanitizer.sanitize(e.toString())}',
        elapsed: stopwatch.elapsed,
      );
    }
  }
}
