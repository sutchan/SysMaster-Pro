// 维护计划执行器（无头service，供空闲触发器直接调度）
// path: lib/services/maintenance_executor.dart v1.8.165
import '../models/system_models.dart';
import 'log_archive.dart';
import 'memory_trim.dart';
import 'startup_inspection.dart';

/// 单次维护动作执行结果。
class MaintenanceResult {
  /// 是否执行成功。
  final bool ok;

  /// 人类可读结论，用于写入审计日志。
  final String detail;

  /// 本次动作释放的资源量（GB）。垃圾清理 / 内存整理为正，其余为 0。
  final double freedGB;

  const MaintenanceResult({required this.ok, required this.detail, this.freedGB = 0});
}

/// 内存整理探针签名（默认指向 [MemoryTrimService.trim]）。
typedef TrimMemoryFn = Future<MemoryTrimResult> Function();

/// 自启巡检探针签名（默认指向 [StartupInspectionService.inspect]）。
typedef InspectStartupFn = Future<StartupInspectionResult> Function();

/// 日志归档扫描探针签名（默认指向 [LogArchiveService.scan]）。
typedef ScanLogsFn = Future<LogArchiveResult> Function();

/// 维护计划执行器：将各维护动作抽离为可被调度器直接调用的无头例程。
///
/// 设计要点（与 IdleTriggerService 同风格：纯逻辑、无 UI 依赖、可单测）：
/// - **memoryTrim 为真实实现**：经 [MemoryTrimService] 调用 Windows
///   kernel32!EmptyWorkingSet 回收进程工作集，失败时如实返回 ok=false
///   而非伪造释放量（T-16 决策）；
/// - **startupInspection / logArchive 为真实只读实现**：分别经
///   [StartupInspectionService] 读注册表 Run 键与启动文件夹、经
///   [LogArchiveService] 统计过期日志文件，均不写系统状态；
/// - **junkCleanup 仍为模拟**：真实清理涉及删除用户文件，删除策略
///   （回收站软删除 vs 直删）未定案前不实现，避免不可逆误删；
/// - 后续若为junkCleanup 接入真实 API，仅需替换本文件对应例程，调用方无需改动。
///
/// ## 为什么三个平台探针可注入（v1.8.165 修复测试超时）
///
/// 原实现直接调用 `MemoryTrimService.trim()` / `StartupInspectionService.inspect()`
/// / `LogArchiveService.scan()` 三个**静态方法**。后果是任何遍历全部动作的
/// 单测都会真实拉起 PowerShell、读注册表、扫 `%TEMP%`——实测单个用例超过
/// 30 秒触发 `TimeoutException`，`flutter test` 无法通过。
///
/// 现按本仓既有惯例（见 `lib/ui/main_shell_screens.dart` 的
/// 「注入而非在屏内直接调用静态方法」）改为构造时注入，默认值仍为真实实现，
/// 生产行为不变；测试注入桩后即为毫秒级纯逻辑用例。
class MaintenanceExecutor {
  /// 内存整理探针（默认 [MemoryTrimService.trim]）。
  final TrimMemoryFn _trimMemoryFn;

  /// 自启巡检探针（默认 [StartupInspectionService.inspect]）。
  final InspectStartupFn _inspectStartupFn;

  /// 日志归档扫描探针（默认 [LogArchiveService.scan]）。
  final ScanLogsFn _scanLogsFn;

  MaintenanceExecutor({
    TrimMemoryFn? trimMemory,
    InspectStartupFn? inspectStartup,
    ScanLogsFn? scanLogs,
  })  : _trimMemoryFn = trimMemory ?? MemoryTrimService.trim,
        _inspectStartupFn = inspectStartup ?? StartupInspectionService.inspect,
        _scanLogsFn = scanLogs ?? LogArchiveService.scan;

  /// 执行指定维护动作，返回结构化结果。
  Future<MaintenanceResult> run(MaintenanceAction action) async {
    switch (action) {
      case MaintenanceAction.junkCleanup:
        return _junkCleanup();
      case MaintenanceAction.memoryTrim:
        return _trimMemory();
      case MaintenanceAction.startupInspection:
        return _inspectStartup();
      case MaintenanceAction.logArchive:
        return _archiveLogs();
      case MaintenanceAction.custom:
        return const MaintenanceResult(
          ok: true,
          detail: '自定义维护计划静默巡检完成',
        );
    }
  }

  /// 垃圾清理：**当前为模拟实现**，且明确不再返回伪造释放量。
  ///
  /// 原实现硬编码 `freedGB: 0.85`，会让累计成果看板凭空多出 0.85 GB。
  ///
  /// **T-20 删除策略决策：回收站软删除（`SendToRecycleBin`）**。
  /// 决策依据：直删不可逆，一旦目标路径判断有误会造成用户数据永久丢失且
  /// 无法挽回；回收站软删除同样能真实释放 C 盘空间（回收站内的文件仍占用
  /// 磁盘，但用户可从回收站还原），风险与收益比显著更优。
  /// **本轮不实现真实删除**：真实实现需要枚举候选文件 + 逐个走 Shell
  /// COM`Shell.Application` 回收站 API，风险高于收益；且现有
  /// `CleanerScreen` 的分类数据本身来自种子数据（`lib/mock/seed_data.dart`），
  /// 对着演示数据执行真实删除是危险的。故维持 `ok=false` 如实上报，
  /// 待候选文件列表接入真实磁盘枚举后再实现（见 docs/tasks.md）。
  Future<MaintenanceResult> _junkCleanup() async {
    return const MaintenanceResult(
      ok: false,
      detail: '垃圾清理尚未接入真实删除能力（已确定采用回收站软删除策略，'
          '待候选文件列表接入真实磁盘枚举后实现），本次未执行任何清理',
    );
  }

  /// 真实内存整理：委托平台实现，失败时如实上报而不伪造释放量。
  Future<MaintenanceResult> _trimMemory() async {
    final MemoryTrimResult result = await _trimMemoryFn();
    return MaintenanceResult(
      ok: result.ok,
      detail: result.message,
      freedGB: result.ok ? result.freedGB : 0,
    );
  }

  /// 真实自启巡检：只读统计自启动项数量。
  Future<MaintenanceResult> _inspectStartup() async {
    final StartupInspectionResult result = await _inspectStartupFn();
    return MaintenanceResult(ok: result.ok, detail: result.message);
  }

  /// 真实日志归档巡检：只读统计过期日志文件，不执行删除。
  Future<MaintenanceResult> _archiveLogs() async {
    final LogArchiveResult result = await _scanLogsFn();
    return MaintenanceResult(ok: result.ok, detail: result.message);
  }
}
