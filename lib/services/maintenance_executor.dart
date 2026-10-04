// 维护计划执行器（无头 service，供空闲触发器直接调度）
// path: lib/services/maintenance_executor.dart
import '../models/system_models.dart';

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
/// - 本应用维护能力当前为模拟实现（与 UI 层既有 mock 一致，无真实系统 API 调用），
///   执行器按类型产出模拟的释放量 / 巡检结论；
/// - 后续若接入真实系统 API（EmptyWorkingSet / 删除临时文件 / 读注册表 Run 键 /
///   日志落盘），仅需替换本文件各例程实现，调用方（空闲触发器）无需改动。
class MaintenanceExecutor {
  /// 执行指定维护动作，返回结构化结果。
  MaintenanceResult run(MaintenanceAction action) {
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
        // 与既有 _handleTrimMemory mock 取值一致（2.4 GB）。
        const freed = 2.4;
        return MaintenanceResult(
          ok: true,
          detail: '已释放未激活应用物理内存工作集 '
              '${freed.toStringAsFixed(2)} GB',
          freedGB: freed,
        );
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
}
