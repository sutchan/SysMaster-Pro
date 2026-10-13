// lib/controllers/app_controller_tasks.dart v1.8.162
// 定时维护任务 + 空闲触发编排分片。
// 实现从原 AppControllerHandlers 迁移而来，按 T-23 分片设计归位。

import '../models/system_models.dart';
import '../services/maintenance_executor.dart';
import '../utils/format.dart';
import 'app_controller.dart';

/// 定时维护与空闲触发行为（mixin）。
mixin AppControllerTasks on AppControllerBase {
  /// 空闲感知触发：真实调用维护执行器执行各已启用计划，并写入审计日志。
  @override
  Future<void> runIdleTriggeredTasks(String reason) async {
    if (!isActive) return;
    final stamp = DateTime.now();
    final timeText = formatTimestamp(stamp);
    final triggered = tasks.where((t) => t.isEnabled).toList();
    if (triggered.isEmpty) {
      lastIdleTriggerAt = stamp;
      notifyListeners();
      addLog(LogLevel.info, '空闲感知', '空闲条件满足（$reason），但无已启用的维护计划，未执行任何任务');
      return;
    }
    // 真实执行各维护动作（无头执行器；内存整理为真实实现，其余仍为模拟）。
    final executor = MaintenanceExecutor();
    final results = <MaintenanceTask, MaintenanceResult>{};
    for (final t in triggered) {
      results[t] = await executor.run(t.action);
      // 逐个 await 之间组件可能已被卸载（PowerShell 最长 25s）。
      if (!isActive) return;
    }
    lastIdleTriggerAt = stamp;
    for (final t in triggered) {
      final res = results[t]!;
      // 按动作类型累加累计释放量（内存整理入 RAM 计数，其余入磁盘计数）。
      if (res.freedGB > 0) {
        if (t.action == MaintenanceAction.memoryTrim) {
          cumulativeRamReclaimedGB += res.freedGB;
        } else {
          cumulativeDiskCleanedGB += res.freedGB;
        }
      }
      t.lastRun = '$timeText (空闲触发)';
    }
    notifyListeners();
    for (final t in triggered) {
      final res = results[t]!;
      addLog(
        res.ok ? LogLevel.success : LogLevel.warning,
        '空闲维护',
        '${t.name}：${res.detail}',
      );
    }
    addLog(
      LogLevel.success,
      '空闲感知',
      '智能空闲感知触发（$reason），已静默执行 ${triggered.length} 项维护计划',
    );
  }
}
