// test/utils/value_equality_fixtures.dart
//
// ValueEquality 测试共用夹具（扁平/嵌套值对象），供各 *_test.dart 复用。
// 注：文件名不以 _test.dart 结尾，`flutter test` 不会将其作为测试入口执行。
import 'package:sysmaster_pro/utils/value_equality.dart';

/// 测试用扁平值对象。
class TestPoint with ValueEquality {
  final int x;
  final int y;
  const TestPoint(this.x, this.y);

  @override
  List<Object?> get props => [x, y];
}

/// 与 [TestPoint] 字段相同但类型不同，用于验证 runtimeType 参与相等。
class TestPointSubtype with ValueEquality {
  final int x;
  final int y;
  const TestPointSubtype(this.x, this.y);

  @override
  List<Object?> get props => [x, y];
}

/// 含嵌套集合与值对象的模型。
class TestBag with ValueEquality {
  final List<int> numbers;
  final Set<String> tags;
  final Map<String, int> scores;
  final TestPoint? point;

  const TestBag(this.numbers, this.tags, this.scores, this.point);

  @override
  List<Object?> get props => [numbers, tags, scores, point];
}
