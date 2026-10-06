// 维护执行器单元测试（T-14）
// 覆盖 MaintenanceExecutor 五类维护动作的返回契约与 MaintenanceTask 模型默认值。
// MaintenanceExecutor 为纯函数式无头 service，不依赖 UI 与平台 API，可直接单测。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/system_models.dart';
import 'package:sysmaster_pro/services/maintenance_executor.dart';

void main() {
  final MaintenanceExecutor executor = MaintenanceExecutor();

  group('MaintenanceExecutor.run 返回契约', () {
    // 确定性动作：custom 恒成功；junkCleanup 未接入真实清理，恒如实报失败。
    // startupInspection / logArchive / memoryTrim 为真实实现，结果依赖系统状态，
    // 只断言「失败时不得伪造释放量」这一跨实现通用契约。
    final List<MaintenanceAction> deterministic = <MaintenanceAction>[
      MaintenanceAction.junkCleanup,
      MaintenanceAction.custom,
    ];

    test('确定性动作返回预期的 ok 语义', () async {
      for (final MaintenanceAction action in deterministic) {
        final MaintenanceResult result = await executor.run(action);
        if (action == MaintenanceAction.custom) {
          expect(result.ok, isTrue, reason: 'custom 恒为成功巡检');
        } else {
          // junkCleanup 未接入真实删除能力，必须如实报失败而不是假装清理过
          expect(result.ok, isFalse, reason: 'junkCleanup 未真实实现，应如实报失败');
        }
      }
    });

    test('全部动作的 detail 均非空', () async {
      for (final MaintenanceAction action in MaintenanceAction.values) {
        final MaintenanceResult result = await executor.run(action);
        expect(result.detail, isNotEmpty, reason: '${action.name} 缺少结论文案');
      }
    });

    test('真实实现动作：成功则释放量非负，失败则释放量为 0 且原因非空',
        () async {
      for (final MaintenanceAction action in <MaintenanceAction>[
        MaintenanceAction.memoryTrim,
        MaintenanceAction.startupInspection,
        MaintenanceAction.logArchive,
      ]) {
        final MaintenanceResult result = await executor.run(action);
        if (result.ok) {
          expect(result.freedGB, greaterThanOrEqualTo(0));
        } else {
          // Q7(a) 决策：真实执行失败时不得伪造释放量
          expect(result.freedGB, 0, reason: '${action.name} 失败时不得伪造释放量');
          expect(result.detail, isNotEmpty, reason: '${action.name} 失败时必须给出原因');
        }
      }
    });
  });

  group('资源释放量语义', () {
    test('junkCleanup 未真实实现：释放量恒为 0，不得凭空增加累计成果',
        () async {
      final MaintenanceResult result =
          await executor.run(MaintenanceAction.junkCleanup);
      expect(result.freedGB, 0,
          reason: '未接入真实清理时不得返回伪造释放量（曾硬编码 0.85GB）');
    });

    test('startupInspection / logArchive / custom 不统计资源释放量', () async {
      for (final MaintenanceAction action in <MaintenanceAction>[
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
      final MaintenanceTask task = MaintenanceTask(
        id: 't1',
        name: '每周 C 盘静默垃圾深度清理',
        schedule: '每周日 03:00 (空闲时)',
        lastRun: '2026-09-28 03:00',
        target: '系统临时文件、回收站',
        action: MaintenanceAction.junkCleanup,
      );
      expect(task.id, 't1');
      expect(task.name, contains('C 盘'));
      expect(task.schedule, contains('每周日'));
      expect(task.lastRun, '2026-09-28 03:00');
      expect(task.target, contains('回收站'));
      expect(task.isEnabled, isTrue, reason: '默认应启用');
      expect(task.action, MaintenanceAction.junkCleanup);
    });

    test('缺省 action 回退为 custom（避免误触发清理类动作）', () {
      final MaintenanceTask task = MaintenanceTask(
        id: 't9',
        name: '未指定动作的计划',
        schedule: '手动',
        lastRun: '从未',
        target: '—',
      );
      expect(task.action, MaintenanceAction.custom);
    });

    test('lastRun 与 isEnabled 可变（供空闲触发器回写）', () {
      final MaintenanceTask task = MaintenanceTask(
        id: 't2',
        name: '内存整理',
        schedule: '每日 12:30',
        lastRun: '从未',
        target: '工作集',
        isEnabled: false,
      );
      expect(task.isEnabled, isFalse);
      task
        ..isEnabled = true
        ..lastRun = '2026-10-04 12:30';
      expect(task.isEnabled, isTrue);
      expect(task.lastRun, '2026-10-04 12:30');
    });
  });
}
