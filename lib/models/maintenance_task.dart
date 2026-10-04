// lib/models/maintenance_task.dart v1.8.149
// 定时维护计划模型。TasksScreen 消费，IdleTriggerService 按 isEnabled 调度。

/// 维护动作类型（与 MaintenanceExecutor 的维护例程一一对应）。
///
/// 当前应用维护能力为模拟实现（无真实系统 API 调用），执行器按类型产出
/// 模拟的释放量/巡检结论，供空闲触发器真实调度。
enum MaintenanceAction {
  /// 垃圾清理：清理系统临时文件、回收站、更新备份。
  junkCleanup,

  /// 内存整理：释放未激活应用物理内存工作集。
  memoryTrim,

  /// 自启巡检：校验注册表 Run 键值与启动文件夹异常注入。
  startupInspection,

  /// 日志归档：归档清理超过 30 天的历史日志流水。
  logArchive,

  /// 自定义计划：仅做静默巡检登记，不释放资源。
  custom,
}

/// 一条定时维护计划。
class MaintenanceTask {
  final String id;
  final String name;
  final String schedule;

  /// 上次运行时间。由用户操作或智能空闲感知触发器写入。
  String lastRun;
  final String target;
  bool isEnabled;

  /// 维护动作类型，决定空闲触发器调用 MaintenanceExecutor 的哪个例程。
  final MaintenanceAction action;

  MaintenanceTask({
    required this.id,
    required this.name,
    required this.schedule,
    required this.lastRun,
    required this.target,
    this.isEnabled = true,
    this.action = MaintenanceAction.custom,
  });
}
