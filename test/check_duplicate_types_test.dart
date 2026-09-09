// test/check_duplicate_types_test.dart
//
// 重名类型检测（Q15 护栏）单元测试：覆盖检测核心逻辑，作为独立测试不混入架构
// 重构提交（Q8）。检测核心见 lib/utils/duplicate_type_scanner.dart。
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/duplicate_type_scanner.dart';

void main() {
  group('scanTopLevelTypes', () {
    late Directory tmp;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('dup_type_scan_');
    });

    tearDown(() {
      tmp.deleteSync(recursive: true);
    });

    test('统计跨文件同名的 class 声明', () {
      File('${tmp.path}/a.dart').writeAsStringSync('class Foo {}\n');
      File('${tmp.path}/b.dart').writeAsStringSync('class Foo {}\n');
      final byName = scanTopLevelTypes(tmp.path);
      expect(byName['Foo'], hasLength(2));
    });

    test('单文件多次声明只计一次且不算重复', () {
      File('${tmp.path}/a.dart').writeAsStringSync('class Foo {}\nclass Bar {}\n');
      final byName = scanTopLevelTypes(tmp.path);
      expect(byName['Foo'], hasLength(1));
      expect(byName['Bar'], hasLength(1));
    });

    test('跳过 *.g.dart / *.freezed.dart 生成产物', () {
      File('${tmp.path}/gen.g.dart').writeAsStringSync('class Foo {}\n');
      File('${tmp.path}/b.dart').writeAsStringSync('class Foo {}\n');
      final byName = scanTopLevelTypes(tmp.path);
      // 生成文件被跳过，Foo 仅剩 b.dart 一处
      expect(byName['Foo'], hasLength(1));
    });

    test('兼容 enum / mixin / extension / extension type', () {
      File('${tmp.path}/a.dart').writeAsStringSync(
        'enum Color { red }\n'
        'mixin Walkable {}\n'
        'extension IntX on int {}\n'
        'extension type Id(int i) {}\n',
      );
      final byName = scanTopLevelTypes(tmp.path);
      expect(byName['Color'], hasLength(1));
      expect(byName['Walkable'], hasLength(1));
      expect(byName['IntX'], hasLength(1));
      expect(byName['Id'], hasLength(1));
    });

    test('abstract / sealed 修饰符不影响识别', () {
      File('${tmp.path}/a.dart')
          .writeAsStringSync('abstract class Base {}\nsealed class Sub {}\n');
      final byName = scanTopLevelTypes(tmp.path);
      expect(byName['Base'], hasLength(1));
      expect(byName['Sub'], hasLength(1));
    });
  });

  group('findCrossFileDuplicates', () {
    late Directory tmp;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('dup_type_find_');
    });

    tearDown(() {
      tmp.deleteSync(recursive: true);
    });

    test('返回跨文件重复且不在白名单的类型', () {
      File('${tmp.path}/a.dart').writeAsStringSync('class Foo {}\n');
      File('${tmp.path}/b.dart').writeAsStringSync('class Foo {}\n');
      final dupes = findCrossFileDuplicates(tmp.path);
      expect(dupes, contains('Foo'));
      expect(dupes['Foo'], hasLength(2));
    });

    test('白名单内的重复不计入', () {
      File('${tmp.path}/a.dart').writeAsStringSync('class Foo {}\n');
      File('${tmp.path}/b.dart').writeAsStringSync('class Foo {}\n');
      final dupes = findCrossFileDuplicates(tmp.path, allowlist: {'Foo'});
      expect(dupes, isEmpty);
    });

    test('真实 lib/ 无未白名单的跨文件重名（回归护栏）', () {
      // 默认白名单已含 Q11 补全发现的 5 组待收敛重名，故此处应为空；
      // 一旦新增第 6 个跨文件重名，本用例立即失败。
      final dupes = findCrossFileDuplicates('lib');
      expect(dupes, isEmpty,
          reason: 'lib/ 不应存在跨文件重名类型（Q13 已收敛网络域，Q16 待收敛日志/内存域）');
    });

    test('已知待收敛重名基线（Q16 修复任一组后应同步更新此处）', () {
      // 关闭白名单后，当前恰好应只剩这 5 组历史 split-brain 重名；
      // 若重现第 6 个或某组被修复，本用例失败以提示同步 allowlist / 代码。
      final dupes = findCrossFileDuplicates('lib', allowlist: {});
      expect(
        dupes.keys.toSet(),
        equals({
          'OptimizationSuggestion',
          'LogLevel',
          'LogEntry',
          'MemoryUsage',
          'MemoryCleanupResult',
        }),
        reason: '当前 lib/ 跨文件重名应仅为这 5 组已知项（见 lib/utils/duplicate_type_scanner.dart 白名单）',
      );
    });
  });
}
