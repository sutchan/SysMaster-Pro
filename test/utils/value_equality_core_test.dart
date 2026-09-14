// test/utils/value_equality_core_test.dart
//
// ValueEquality 基础语义与深度集合比较测试。
// 共用夹具（TestPoint/TestPointSubtype/TestBag）见 value_equality_fixtures.dart。
import 'package:flutter_test/flutter_test.dart';

import 'value_equality_fixtures.dart';

void main() {
  group('ValueEquality 基础语义', () {
    test('相同字段的值对象相等且哈希一致', () {
      final a = TestPoint(1, 2);
      final b = TestPoint(1, 2);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(identical(a, b), isFalse);
    });

    test('任一字段不同即不等', () {
      expect(const TestPoint(1, 2), isNot(equals(const TestPoint(1, 3))));
      expect(const TestPoint(1, 2), isNot(equals(const TestPoint(0, 2))));
    });

    test('props 含 null 时正确判等', () {
      final a = TestBag([1], {'a'}, {'a': 1}, null);
      final b = TestBag([1], {'a'}, {'a': 1}, null);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('runtimeType 不同即使字段相同也不等', () {
      expect(const TestPoint(1, 2), isNot(equals(const TestPointSubtype(1, 2))));
    });
  });

  group('ValueEquality 深度集合比较', () {
    test('List 按顺序深比较', () {
      final a = TestBag([1, 2, 3], {}, {}, null);
      final b = TestBag([1, 2, 3], {}, {}, null);
      final c = TestBag([3, 2, 1], {}, {}, null);
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });

    test('Set 无序深比较且哈希一致', () {
      final a = TestBag([], {'x', 'y'}, {}, null);
      final b = TestBag([], {'y', 'x'}, {}, null);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('Map 按键值深比较，与键序无关', () {
      final a = TestBag([], {}, {'a': 1, 'b': 2}, null);
      final b = TestBag([], {}, {'b': 2, 'a': 1}, null);
      final c = TestBag([], {}, {'a': 1, 'b': 3}, null);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('嵌套值对象按内容比较', () {
      final a = TestBag([], {}, {}, TestPoint(1, 2));
      final b = TestBag([], {}, {}, TestPoint(1, 2));
      final c = TestBag([], {}, {}, TestPoint(2, 1));
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });

    test('相等对象哈希一致（含集合）', () {
      final a = TestBag(
        [1, 2],
        {'a', 'b'},
        {'k': 9},
        TestPoint(7, 8),
      );
      final b = TestBag(
        [1, 2],
        {'b', 'a'},
        {'k': 9},
        TestPoint(7, 8),
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });
  });
}
