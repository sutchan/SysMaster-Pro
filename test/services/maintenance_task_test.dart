// MaintenanceTask 模型默认值测试
//
// 从 maintenance_executor_test.dart 拆出（v1.8.165）：原文件合并后达 220 行，
// 触发 `scripts/check_large_files.mjs` 的 200 行阈值并阻断 CI。按「按职责拆分」
// 原则，模型契约与执行器契约分文件承载。
//
// 关注点：缺省值必须是**安全**的——尤其是 action 缺省为 custom，
// 避免一个漏填字段的任务被空闲触发器误当成「垃圾清理」执行。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/system_models.dart';

void main() {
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

      // custom 是纯本地巡检占位，不删除任何文件、不回收任何内存；
      // 若缺省值是 junkCleanup，一个漏填 action 的任务就可能触发真实删除。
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
