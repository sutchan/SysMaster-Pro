// lib/modules/scheduled_task_simulation.dart v1.7.0
import 'dart:math' as math;
import '../models/scheduled_task_models.dart';

// 任务执行的模拟逻辑（纯函数，无 IO 副作用）。
// 从 `scheduled_task_service.dart` 的 `executeTask` 中抽离，保持单一职责。

/// 生成一次随机成功/失败的任务执行历史记录。
///
/// 说明：当前为占位实现，模拟真实命令执行的结果；
/// 待接入真实调度引擎后可替换为实际执行逻辑。
Future<TaskExecutionHistory> simulateExecution(String taskId) async {
  await Future.delayed(const Duration(milliseconds: 500));
  final success = math.Random().nextBool();
  final startTime = DateTime.now();

  final result = TaskExecutionResult(
    success: success,
    message: success ? '任务执行成功' : '任务执行失败',
    exitCode: success ? 0 : 1,
    output: success ? '任务已完成' : '执行过程中发生错误',
    startTime: startTime,
    endTime: DateTime.now(),
  );

  return TaskExecutionHistory(
    executionId: 'exec_${DateTime.now().millisecondsSinceEpoch}',
    taskId: taskId,
    result: result,
    timestamp: DateTime.now(),
  );
}
