// test/utils/async_state_equality_test.dart
//
// AsyncState 值相等语义测试（同态同负载、泛型参与、负载深比较）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/async_state.dart';

void main() {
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
      final intState = AsyncState<int>.data(1);
      final stringState = AsyncState<String>.data('1');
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
}
