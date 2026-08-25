// test/async_state_test.dart v1.0.0
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/async_state.dart';

void main() {
  group('AsyncState', () {
    test('initial 态无数据/无错误/非加载', () {
      const AsyncState<int> state = AsyncState.initial();
      expect(state.isLoading, isFalse);
      expect(state.hasError, isFalse);
      expect(state.hasData, isFalse);
      expect(state.data, isNull);
      expect(state.errorMessage, isNull);
    });

    test('loading 态仅报告 isLoading', () {
      const AsyncState<int> state = AsyncState.loading();
      expect(state.isLoading, isTrue);
      expect(state.hasError, isFalse);
      expect(state.hasData, isFalse);
      expect(state.data, isNull);
      expect(state.errorMessage, isNull);
    });

    test('data 态携带负载', () {
      const AsyncState<int> state = AsyncState.data(42);
      expect(state.isLoading, isFalse);
      expect(state.hasError, isFalse);
      expect(state.hasData, isTrue);
      expect(state.data, 42);
      expect(state.errorMessage, isNull);
    });

    test('error 态携带消息', () {
      const AsyncState<int> state = AsyncState.error('boom');
      expect(state.isLoading, isFalse);
      expect(state.hasError, isTrue);
      expect(state.hasData, isFalse);
      expect(state.data, isNull);
      expect(state.errorMessage, 'boom');
    });

    test('可穷尽 switch 密封子类型', () {
      const AsyncState<int> state = AsyncState.data(1);
      final label = switch (state) {
        _Initial() => 'initial',
        _Loading() => 'loading',
        _Data() => 'data',
        _Error() => 'error',
      };
      expect(label, 'data');
    });

    test('互斥状态：error 与 data 不会同时为真', () {
      const AsyncState<int> state = AsyncState.error('e');
      expect(state.hasError && state.hasData, isFalse);
    });
  });
}
