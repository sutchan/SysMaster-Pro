// test/utils/settings_model_value_equality_test.dart
//
// 设置/导航/任务/日志类模型的值相等语义测试
// （NavigationItem / AppSettings / ScheduledTask / LogEntry）。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/app_settings.dart';
import 'package:sysmaster_pro/models/navigation_item.dart';
import 'package:sysmaster_pro/models/scheduled_task.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

void main() {
  group('第二批模型值相等', () {
    test('NavigationItem 全字段判等，group 为 null 也一致', () {
      final a = NavigationItem(
        id: 'x',
        title: 'X',
        icon: 'icon',
        route: '/x',
        visible: true,
        order: 2,
      );
      final b = NavigationItem(
        id: 'x',
        title: 'X',
        icon: 'icon',
        route: '/x',
        visible: true,
        order: 2,
      );
      final c = NavigationItem(
        id: 'x',
        title: 'X',
        icon: 'icon',
        route: '/x',
        visible: true,
        order: 3,
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('AppSettings 两份默认设置内容相等（导航列表深比较）', () {
      final a = AppSettings.defaultSettings();
      final b = AppSettings.defaultSettings();
      expect(identical(a, b), isFalse);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(
        a,
        isNot(equals(a.copyWith(autoStart: !a.autoStart))),
      );
    });

    test('ScheduledTask 含 IconData 的 props 判等', () {
      final a = ScheduledTask(
        name: 't',
        trigger: '每天',
        enabled: true,
        consecutiveSuccesses: 1,
        lastResult: ScheduledTaskResult.success,
        icon: Icons.schedule,
        accent: 'success',
      );
      final b = ScheduledTask(
        name: 't',
        trigger: '每天',
        enabled: true,
        consecutiveSuccesses: 1,
        lastResult: ScheduledTaskResult.success,
        icon: Icons.schedule,
        accent: 'success',
      );
      final c = ScheduledTask(
        name: 't',
        trigger: '每天',
        enabled: false,
        consecutiveSuccesses: 1,
        lastResult: ScheduledTaskResult.success,
        icon: Icons.schedule,
        accent: 'success',
      );
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
      // copyWith 后仅 enabled 不同
      expect(a.copyWith(enabled: false), equals(c));
    });

    test('LogEntry 值相等，stackTrace 可空', () {
      final t = DateTime(2026, 9, 11);
      final a = LogEntry(
        timestamp: t,
        level: LogLevel.info,
        tag: 'app',
        message: 'hello',
      );
      final b = LogEntry(
        timestamp: t,
        level: LogLevel.info,
        tag: 'app',
        message: 'hello',
      );
      final c = LogEntry(
        timestamp: t,
        level: LogLevel.error,
        tag: 'app',
        message: 'hello',
      );
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });
  });
}
