import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/async_state.dart';

void main() {
  group('AsyncState 密封状态', () {
    test('四种工厂构造出正确状态', () {
      const initial = AsyncState<int>.initial();
      const loading = AsyncState<int>.loading();
      const data = AsyncState<int>.data(42);
      const error = AsyncState<int>.error('boom');

      expect(initial.isLoading, isFalse);
      expect(loading.isLoading, isTrue);
      expect(data.hasData, isTrue);
      expect(data.data, 42);
      expect(error.hasError, isTrue);
      expect(error.errorMessage, 'boom');
    });

    test('非匹配态的数据/错误为 null', () {
      expect(const AsyncState<int>.loading().data, isNull);
      expect(const AsyncState<int>.loading().errorMessage, isNull);
      expect(const AsyncState<int>.initial().data, isNull);
    });

    test('状态互斥，无布尔标志叠加（不可能状态不可表示）', () {
      const s = AsyncState<String>.data('x');
      expect(s.isLoading, isFalse);
      expect(s.hasError, isFalse);
      expect(s.hasData, isTrue);
    });
  });
}
