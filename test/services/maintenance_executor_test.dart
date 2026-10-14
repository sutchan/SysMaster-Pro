// MaintenanceExecutor 契约测试（v1.8.165 起注入桩，摆脱真实平台调用）
//
// ## 为什么这些测试注入桩而不是调用真实平台实现
//
// v1.8.165 修复前，本文件直接 `MaintenanceExecutor()`，导致遍历全部动作的
// 用例真实拉起 PowerShell、读注册表、扫 `%TEMP%`——单个用例实测超过 30 秒，
// `TimeoutException` 使 `flutter test` 无法通过。
//
// 现注入桩探针（`MaintenanceExecutor` 的构造参数默认仍为真实实现），
// 单测成为毫秒级纯逻辑用例。**这不是削弱测试**：
// - 真实平台实现（PowerShell 脚本、注册表读取）由各自 service 的内部契约
//   与 CI 的 `flutter analyze` / 构建流程覆盖；
// - 本文件聚焦 `MaintenanceExecutor` 自身职责：把各 service 的结果
//   **如实翻译**成 `MaintenanceResult`，且**不得伪造释放量**。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/system_models.dart';
import 'package:sysmaster_pro/services/log_archive.dart';
import 'package:sysmaster_pro/services/maintenance_executor.dart';
import 'package:sysmaster_pro/services/memory_trim.dart';
import 'package:sysmaster_pro/services/startup_inspection.dart';

/// 构造注入桩的执行器：三个平台探针均返回可预期的假结果。
///
/// 默认全部为「失败」桩，与真实服务在无权限 / 非 Windows 环境下的回退一致。
MaintenanceExecutor _stubbedExecutor({
  MemoryTrimResult trimResult = const MemoryTrimResult(
    ok: false,
    freedGB: 0,
    message: '桩：内存整理未执行',
  ),
  StartupInspectionResult startupResult = const StartupInspectionResult(
    ok: false,
    runKeyCount: 0,
    startupLinkCount: 0,
    message: '桩：自启巡检未执行',
  ),
  LogArchiveResult logResult = const LogArchiveResult(
    ok: false,
    expiredFileCount: 0,
    expiredSizeMB: 0,
    message: '桩：日志归档未执行',
  ),
}) {
  return MaintenanceExecutor(
    trimMemory: () async => trimResult,
    inspectStartup: () async => startupResult,
    scanLogs: () async => logResult,
  );
}

void main() {
  group('MaintenanceExecutor.run 返回契约', () {
    test('确定性动作返回预期的 ok 语义', () async {
      final MaintenanceExecutor executor = _stubbedExecutor();

      // junkCleanup 未接入真实删除 → 必须如实返回 ok=false，绝不假装成功。
      final MaintenanceResult junk = await executor.run(MaintenanceAction.junkCleanup);
      expect(junk.ok, isFalse);

      // custom 是纯本地巡检占位 → ok=true 但不声称任何资源释放。
      final MaintenanceResult custom = await executor.run(MaintenanceAction.custom);
      expect(custom.ok, isTrue);
    });

    test('全部动作的 detail 均非空', () async {
      final MaintenanceExecutor executor = _stubbedExecutor();

      // detail 是唯一写给审计日志与用户的事实来源，缺失等于静默。
      for (final MaintenanceAction action in MaintenanceAction.values) {
        final MaintenanceResult result = await executor.run(action);
        expect(result.detail.isNotEmpty, isTrue, reason: '${action.name} 的 detail 为空');
      }
    });

    test('真实实现动作：成功则释放量非负，失败则释放量为 0 且原因非空', () async {
      // 失败路径：三个 service 均回退 ok=false。
      final MaintenanceExecutor failing = _stubbedExecutor();
      for (final MaintenanceAction action in const <MaintenanceAction>[
        MaintenanceAction.memoryTrim,
        MaintenanceAction.startupInspection,
        MaintenanceAction.logArchive,
      ]) {
        final MaintenanceResult result = await failing.run(action);
        expect(result.ok, isFalse);
        expect(result.freedGB, 0, reason: '${action.name} 失败时不得报告释放量');
        expect(result.detail.isNotEmpty, isTrue);
      }

      // 成功路径：真实释放量必须被如实向上传递，不得丢失。
      final MaintenanceExecutor succeeding = _stubbedExecutor(
        trimResult: const MemoryTrimResult(
          ok: true,
          freedGB: 1.5,
          message: '已回收工作集 1.50 GB',
        ),
        startupResult: const StartupInspectionResult(
          ok: true,
          runKeyCount: 7,
          startupLinkCount: 2,
          message: '已巡检注册表 Run 键 7 项与启动文件夹 2 项',
        ),
        logResult: const LogArchiveResult(
          ok: true,
          expiredFileCount: 3,
          expiredSizeMB: 12.5,
          message: '发现 3 个待归档日志',
        ),
      );

      final MaintenanceResult trimmed = await succeeding.run(MaintenanceAction.memoryTrim);
      expect(trimmed.ok, isTrue);
      expect(trimmed.freedGB, 1.5, reason: '真实释放量必须如实向上传递，不得丢失');

      final MaintenanceResult inspected =
          await succeeding.run(MaintenanceAction.startupInspection);
      expect(inspected.ok, isTrue);
      expect(inspected.detail, contains('7'));

      final MaintenanceResult archived = await succeeding.run(MaintenanceAction.logArchive);
      expect(archived.ok, isTrue);
      expect(archived.detail, contains('3'));
    });
  });

  group('资源释放量语义', () {
    test('junkCleanup 未真实实现：释放量恒为 0，不得凭空增加累计成果', () async {
      final MaintenanceExecutor executor = _stubbedExecutor();

      final MaintenanceResult result = await executor.run(MaintenanceAction.junkCleanup);
      expect(
        result.freedGB,
        0,
        reason: '未接入真实清理时不得返回伪造释放量（曾硬编码 0.85GB）',
      );
    });

    test('startupInspection / logArchive / custom 不统计资源释放量', () async {
      // 即便 service 报告「发现 N 个文件 / M MB」，这些是只读巡检结果，
      // 不是已释放空间；执行器不得把它们折算成 freedGB 灌进累计成果看板。
      final MaintenanceExecutor executor = _stubbedExecutor(
        startupResult: const StartupInspectionResult(
          ok: true,
          runKeyCount: 9,
          startupLinkCount: 4,
          message: '已巡检注册表 Run 键 9 项与启动文件夹 4 项',
        ),
        logResult: const LogArchiveResult(
          ok: true,
          expiredFileCount: 42,
          expiredSizeMB: 2048.0,
          message: '发现 42 个待归档日志（合计 2048.00 MB）',
        ),
      );

      for (final MaintenanceAction action in const <MaintenanceAction>[
        MaintenanceAction.startupInspection,
        MaintenanceAction.logArchive,
        MaintenanceAction.custom,
      ]) {
        final MaintenanceResult result = await executor.run(action);
        expect(result.freedGB, 0, reason: '${action.name} 不应统计资源释放量');
      }
    });
  });

  group('MaintenanceTask 模型默认值', () {
    test('显式传入全部必填字段时字段正确', () {
      // 注意：MaintenanceTask 构造器非 const（lastRun / isEnabled 需可变，
      // 供空闲触发器回写），故此处用 final 而非 const。
      final MaintenanceTask task = MaintenanceTask(
        id: 't1',
        name: '每周清理',
        schedule: '每周日 03:00',
        lastRun: '2026-09-28 03:00',
        target: '临时文件',
        isEnabled: true,
        action: MaintenanceAction.junkCleanup,
      );

      expect(task.id, 't1');
      expect(task.name, '每周清理');
      expect(task.schedule, '每周日 03:00');
      expect(task.lastRun, '2026-09-28 03:00');
      expect(task.target, '临时文件');
      expect(task.isEnabled, isTrue);
      expect(task.action, MaintenanceAction.junkCleanup);
    });

    test('缺省 action 回退为 custom（避免误触发清理类动作）', () {
      final MaintenanceTask task = MaintenanceTask(
        id: 't2',
        name: '自定义巡检',
        schedule: '每日',
        lastRun: '今日',
        target: '未知',
        isEnabled: false,
      );

      expect(task.action, MaintenanceAction.custom);
    });

    test('lastRun 与 isEnabled 可变（供空闲触发器回写）', () {
      final MaintenanceTask task = MaintenanceTask(
        id: 't3',
        name: '内存整理',
        schedule: '每日',
        lastRun: '未运行',
        target: '工作集',
        isEnabled: true,
        action: MaintenanceAction.memoryTrim,
      );

      task.lastRun = '今日 03:00';
      task.isEnabled = false;
      expect(task.lastRun, '今日 03:00');
      expect(task.isEnabled, isFalse);
    });
  });
}
