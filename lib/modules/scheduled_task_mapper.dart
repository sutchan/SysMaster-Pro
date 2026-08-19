// lib/modules/scheduled_task_mapper.dart v1.7.0
import '../models/scheduled_task_models.dart';

// 将任务与执行历史映射为任务详情（纯函数，无副作用）。
// 从 `scheduled_task_service.dart` 的 `getTaskDetail` 中抽离。

/// 组装 [ScheduledTaskDetail]，聚合成功/失败次数与前 10 条近期历史。
ScheduledTaskDetail buildTaskDetail(
  ScheduledTask task,
  List<TaskExecutionHistory> history,
) {
  final successfulRuns = history.where((h) => h.result.success).length;
  return ScheduledTaskDetail(
    id: task.id,
    name: task.name,
    description: task.description,
    type: task.type,
    status: task.status,
    triggers: task.triggers,
    actionParameters: task.actionParameters,
    priority: task.priority,
    isSystemTask: task.isSystemTask,
    createdAt: task.createdAt,
    updatedAt: task.updatedAt,
    nextRunTime: task.nextRunTime,
    recentHistory: history.take(10).toList(),
    totalRuns: history.length,
    successfulRuns: successfulRuns,
    failedRuns: history.length - successfulRuns,
    securityLevel: 'Medium',
    requiredPermissions: ['Task Read', 'Task Execute'],
  );
}
