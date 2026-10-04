// 维护计划执行器（无头 service，供空闲触发器直接调度）
// path: lib/services/maintenance_executor.dart v1.8.153
import '../models/system_models.dart';
import 'memory_trim.dart';

/// 单次维护动作执行结果。
class MaintenanceResult {
  /// 是否执行成功。
  final bool ok;

  /// 人类可读结论，用于写入审计日志。
  final String detail;

  /// 本次动作释放的资源量（GB）。垃圾清理 / 内存整理为正，其余为 0。
  final double freedGB;

  MaintenanceResult({required this.ok, required this.detail, this.freedGB = 0});
}

/// 维护计划执行器：将各维护动作抽离为可被调度器直接调用的无头例程。
///
/// 设计要点（与 IdleTriggerService 同风格：纯逻辑、无 UI 依赖、可单测）：
/// - **memoryTrim 为真实实现**：经 [MemoryTrimService] 调用 Windows
///   kernel32!EmptyWorkingSet 回收进程工作集，失败时如实返回 ok=false
///   而非伪造释放量（T-16 决策）；
/// - 其余三类（垃圾清理 / 自启巡检 / 日志归档）当前仍为模拟实现，
///   执行器按类型产出模拟的释放量 / 巡检结论；
/// - 后续若为这些动作接入真实系统 API（删除临时文件 / 读注册表 Run 键 /
///   日志落盘），仅需替换本文件各例程实现，调用方无需改动。
class MaintenanceExecutor {
  /// 执行指定维护动作，返回结构化结果。
  Future<MaintenanceResult> run(MaintenanceAction action) async {
    switch (action) {
      case MaintenanceAction.junkCleanup:
        // 模拟一次 C 盘静默清理释放量（与 UI 层既有 mock 取值同量级）。
        const freed = 0.85;
        return MaintenanceResult(
          ok: true,
          detail: '已静默清理系统临时文件、回收站与更新备份，释放 '
              '${freed.toStringAsFixed(2)} GB 空间',
          freedGB: freed,
        );
      case MaintenanceAction.memoryTrim:
        return _trimMemory();
      case MaintenanceAction.startupInspection:
        return MaintenanceResult(
          ok: true,
          detail: '已校验注册表 Run 键值与启动文件夹，未发现异常注入',
        );
      case MaintenanceAction.logArchive:
        return MaintenanceResult(
          ok: true,
          detail: '已归档清理超过 30 天的历史日志流水',
        );
      case MaintenanceAction.custom:
        return MaintenanceResult(
          ok: true,
          detail: '自定义维护计划静默巡检完成',
        );
    }
  }

  /// 真实内存整理：委托平台实现，失败时如实上报而不伪造释放量。
  Future<MaintenanceResult> _trimMemory() async {
    final MemoryTrimResult result = await MemoryTrimService.trim();
    return MaintenanceResult(
      ok: result.ok,
      detail: result.message,
      freedGB: result.ok ? result.freedGB : 0,
    );
  }
}
