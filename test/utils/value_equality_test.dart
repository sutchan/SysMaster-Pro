import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/app_settings.dart';
import 'package:sysmaster_pro/models/disk_analysis.dart';
import 'package:sysmaster_pro/models/disk_info.dart';
import 'package:sysmaster_pro/models/navigation_item.dart';
import 'package:sysmaster_pro/models/optimization_settings.dart';
import 'package:sysmaster_pro/models/scheduled_task.dart';
import 'package:sysmaster_pro/models/system_info_system.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/async_state.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

/// 测试用扁平值对象。
class _Point with ValueEquality {
  final int x;
  final int y;
  const _Point(this.x, this.y);

  @override
  List<Object?> get props => [x, y];
}

/// 与 [_Point] 字段相同但类型不同，用于验证 runtimeType 参与相等。
class _OtherPoint with ValueEquality {
  final int x;
  final int y;
  const _OtherPoint(this.x, this.y);

  @override
  List<Object?> get props => [x, y];
}

/// 含嵌套集合与值对象的模型。
class _Bag with ValueEquality {
  final List<int> numbers;
  final Set<String> tags;
  final Map<String, int> scores;
  final _Point? point;

  const _Bag(this.numbers, this.tags, this.scores, this.point);

  @override
  List<Object?> get props => [numbers, tags, scores, point];
}

void main() {
  group('ValueEquality 基础语义', () {
    test('相同字段的值对象相等且哈希一致', () {
      const a = _Point(1, 2);
      const b = _Point(1, 2);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(identical(a, b), isFalse);
    });

    test('任一字段不同即不等', () {
      expect(const _Point(1, 2), isNot(equals(const _Point(1, 3))));
      expect(const _Point(1, 2), isNot(equals(const _Point(0, 2))));
    });

    test('props 含 null 时正确判等', () {
      const a = _Bag([1], {'a'}, {'a': 1}, null);
      const b = _Bag([1], {'a'}, {'a': 1}, null);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('runtimeType 不同即使字段相同也不等', () {
      expect(const _Point(1, 2), isNot(equals(const _OtherPoint(1, 2))));
    });
  });

  group('ValueEquality 深度集合比较', () {
    test('List 按顺序深比较', () {
      const a = _Bag([1, 2, 3], {}, {}, null);
      const b = _Bag([1, 2, 3], {}, {}, null);
      const c = _Bag([3, 2, 1], {}, {}, null);
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });

    test('Set 无序深比较且哈希一致', () {
      const a = _Bag([], {'x', 'y'}, {}, null);
      const b = _Bag([], {'y', 'x'}, {}, null);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('Map 按键值深比较，与键序无关', () {
      const a = _Bag([], {}, {'a': 1, 'b': 2}, null);
      const b = _Bag([], {}, {'b': 2, 'a': 1}, null);
      const c = _Bag([], {}, {'a': 1, 'b': 3}, null);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('嵌套值对象按内容比较', () {
      const a = _Bag([], {}, {}, _Point(1, 2));
      const b = _Bag([], {}, {}, _Point(1, 2));
      const c = _Bag([], {}, {}, _Point(2, 1));
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });

    test('相等对象哈希一致（含集合）', () {
      const a = _Bag(
        [1, 2],
        {'a', 'b'},
        {'k': 9},
        _Point(7, 8),
      );
      const b = _Bag(
        [1, 2],
        {'b', 'a'},
        {'k': 9},
        _Point(7, 8),
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });
  });

  group('AsyncState 值相等', () {
    test('同态同负载相等', () {
      expect(
        const AsyncState<int>.data(42),
        equals(const AsyncState<int>.data(42)),
      );
      expect(
        const AsyncState<String>.error('boom'),
        equals(const AsyncState<String>.error('boom')),
      );
    });

    test('泛型 T 参与相等：_Data<int> 不等于 _Data<String>', () {
      // ignore: equal_elements_in_set
      const intState = AsyncState<int>.data(1);
      const stringState = AsyncState<String>.data('1');
      expect(intState, isNot(equals(stringState)));
    });

    test('initial 与 loading 类型不同，即使 props 均为空也不等', () {
      expect(
        const AsyncState<int>.initial(),
        isNot(equals(const AsyncState<int>.loading())),
      );
    });

    test('data 态负载为 List 时按内容深比较', () {
      final a = AsyncState<List<int>>.data(const [1, 2, 3]);
      final b = AsyncState<List<int>>.data(const [1, 2, 3]);
      final c = AsyncState<List<int>>.data(const [1, 2]);
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });
  });

  group('项目模型值相等', () {
    test('DiskUsage 计算字段 usagePercentage 不参与相等性', () {
      final a = DiskUsage(
        driveLetter: 'C:',
        totalSize: 100,
        usedSize: 50,
        freeSize: 50,
      );
      final b = DiskUsage(
        driveLetter: 'C:',
        totalSize: 100,
        usedSize: 50,
        freeSize: 50,
      );
      expect(a, equals(b));
      expect(a.usagePercentage, b.usagePercentage);
      expect(a.hashCode, b.hashCode);
    });

    test('LargeFile 全字段值相等（既有手写相等保持可用）', () {
      final t = DateTime(2026, 1, 1);
      final a = LargeFile(
        path: 'C:/a.txt',
        name: 'a.txt',
        size: 10,
        modifiedTime: t,
        fileType: 'doc',
      );
      final b = LargeFile(
        path: 'C:/a.txt',
        name: 'a.txt',
        size: 10,
        modifiedTime: t,
        fileType: 'doc',
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('DuplicateFileGroup 仅以 hash+size 为业务键（保留刻意设计）', () {
      final t = DateTime(2026, 1, 1);
      final f1 = LargeFile(
        path: 'C:/a.txt',
        name: 'a.txt',
        size: 10,
        modifiedTime: t,
        fileType: 'doc',
      );
      final f2 = LargeFile(
        path: 'D:/b.txt',
        name: 'b.txt',
        size: 10,
        modifiedTime: t,
        fileType: 'doc',
      );
      final g1 = DuplicateFileGroup(hash: 'h1', size: 10, files: [f1]);
      // files 内容不同，但 hash/size 相同：按业务键视为同一组，
      // 以保证 selectedDuplicateFiles 的 contains/remove 成员判定稳定。
      final g2 = DuplicateFileGroup(hash: 'h1', size: 10, files: [f2]);
      expect(g1, equals(g2));
      expect(g1.hashCode, g2.hashCode);
      expect(
        g1,
        isNot(
          equals(DuplicateFileGroup(hash: 'other', size: 10, files: [f1])),
        ),
      );
    });
  });

  group('第二批模型值相等', () {
    test('NavigationItem 全字段判等，group 为 null 也一致', () {
      const a = NavigationItem(
        id: 'x',
        title: 'X',
        icon: 'icon',
        route: '/x',
        visible: true,
        order: 2,
      );
      const b = NavigationItem(
        id: 'x',
        title: 'X',
        icon: 'icon',
        route: '/x',
        visible: true,
        order: 2,
      );
      const c = NavigationItem(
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
      const a = ScheduledTask(
        name: 't',
        trigger: '每天',
        enabled: true,
        consecutiveSuccesses: 1,
        lastResult: ScheduledTaskResult.success,
        icon: Icons.schedule,
        accent: 'success',
      );
      const b = ScheduledTask(
        name: 't',
        trigger: '每天',
        enabled: true,
        consecutiveSuccesses: 1,
        lastResult: ScheduledTaskResult.success,
        icon: Icons.schedule,
        accent: 'success',
      );
      const c = ScheduledTask(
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

    test('SystemMonitorData 的 Map 深比较且嵌套对象参与', () {
      final t = DateTime(2026, 9, 11);
      final a = SystemMonitorData(
        cpuUsage: 1,
        memoryUsage: 2,
        diskUsage: const {'C:': 50, 'D:': 30},
        networkSpeed: const SystemNetworkSpeed(
          uploadSpeed: 10,
          downloadSpeed: 20,
          uploadTotal: 1,
          downloadTotal: 2,
        ),
        cpuTemperature: 40,
        timestamp: t,
      );
      final b = SystemMonitorData(
        cpuUsage: 1,
        memoryUsage: 2,
        diskUsage: const {'D:': 30, 'C:': 50},
        networkSpeed: const SystemNetworkSpeed(
          uploadSpeed: 10,
          downloadSpeed: 20,
          uploadTotal: 1,
          downloadTotal: 2,
        ),
        cpuTemperature: 40,
        timestamp: t,
      );
      final c = SystemMonitorData(
        cpuUsage: 1,
        memoryUsage: 2,
        diskUsage: const {'C:': 50},
        networkSpeed: const SystemNetworkSpeed(
          uploadSpeed: 10,
          downloadSpeed: 20,
          uploadTotal: 1,
          downloadTotal: 2,
        ),
        cpuTemperature: 40,
        timestamp: t,
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('StartupApp 与 DiskInfo 计算字段语义', () {
      const app1 = StartupApp(
        id: '1',
        name: 'n',
        path: 'p',
        enabled: true,
        delay: 0,
      );
      const app2 = StartupApp(
        id: '1',
        name: 'n',
        path: 'p',
        enabled: true,
        delay: 0,
      );
      expect(app1, equals(app2));
      expect(
        app1,
        isNot(
          equals(const StartupApp(
            id: '1',
            name: 'n',
            path: 'p',
            enabled: false,
            delay: 0,
          )),
        ),
      );

      final d1 = DiskInfo(
        driveLetter: 'C:',
        name: 'sys',
        fileSystem: 'NTFS',
        totalSize: 100,
        usedSize: 60,
        freeSize: 40,
      );
      final d2 = DiskInfo(
        driveLetter: 'C:',
        name: 'sys',
        fileSystem: 'NTFS',
        totalSize: 100,
        usedSize: 60,
        freeSize: 40,
      );
      expect(d1, equals(d2));
      expect(d1.usagePercent, 60.0);
    });
  });
}
