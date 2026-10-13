// 平台调用结果封装单元测试（T-19）
//
// 这是「静默回退占位数据」反模式的**回归护栏**：T-19 的核心契约是平台调用
// 必须区分 ok / fallback / failed 三态，调用方能分辨真实数据与占位数据。
// 本测试锁定该契约本身，防止后续新增平台调用时又退回`catch =>默认值`。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/services/platform_call_result.dart';

void main() {
  group('PlatformCallResult.success', () {
    test('状态为 ok，isOk 为真且不需要用户警示', () {
      final PlatformCallResult<int> r =
          PlatformCallResult<int>.success(42, message: '实测 42');
      expect(r.status, PlatformCallStatus.ok);
      expect(r.isOk, isTrue);
      expect(r.isFailed, isFalse);
      expect(r.needsUserWarning, isFalse,
          reason: '完全成功时不应打扰用户');
      expect(r.degradedFields, isEmpty);
      expect(r.requireValue, 42);
      expect(r.message, '实测 42');
    });

    test('未显式传 message 时给出默认结论文案', () {
      final PlatformCallResult<String> r =
          PlatformCallResult<String>.success('ok');
      expect(r.message, isNotEmpty);
    });
  });

  group('PlatformCallResult.fallback', () {
    test('状态为 fallback，退化字段可读且需要用户警示', () {
      final PlatformCallResult<String> r = PlatformCallResult<String>.fallback(
        'partial',
        <String>['主板与固件', '操作系统'],
        message: '部分字段未实测',
      );
      expect(r.status, PlatformCallStatus.fallback);
      expect(r.isOk, isFalse);
      expect(r.isFailed, isFalse,
          reason: 'fallback 表示拿到了部分真实数据，不等于完全失败');
      expect(r.needsUserWarning, isTrue,
          reason: '占位值必须提示用户，否则等于静默说谎');
      expect(r.degradedFields, <String>['主板与固件', '操作系统']);
      expect(r.requireValue, 'partial');
    });

    test('退化字段列表不可变，防止调用方事后篡改', () {
      final PlatformCallResult<int> r =
          PlatformCallResult<int>.fallback(1, <String>['RAM']);
      expect(() => r.degradedFields.add('CPU'), throwsUnsupportedError);
    });

    test('退化字段为空时触发断言（无法指出退化项就不是部分成功）', () {
      expect(
        () => PlatformCallResult<int>.fallback(1, const <String>[]),
        throwsA(isA<AssertionError>()),
        reason: '空退化列表应改用 failed，否则语义矛盾',
      );
    });
  });

  group('PlatformCallResult.failed', () {
    test('状态为 failed，取值抛 StateError 而非返回占位数据', () {
      final PlatformCallResult<int> r =
          PlatformCallResult<int>.failed('PowerShell 不可用');
      expect(r.status, PlatformCallStatus.failed);
      expect(r.isFailed, isTrue);
      expect(r.isOk, isFalse);
      expect(r.needsUserWarning, isTrue);
      expect(r.value, isNull);
      // 必须包一层闭包：直接写 r.requireValue 会立即求值 getter，
      // 异常在 expect 之前就抛出，测试必然失败（本次实跑抓出的既有缺陷）。
      expect(() => r.requireValue, throwsStateError,
          reason: '失败态取值必须抛错，防止占位数据被误当实测值使用');
    });

    test('失败原因可展示且非空', () {
      final PlatformCallResult<int> r =
          PlatformCallResult<int>.failed('当前平台非 Windows');
      expect(r.message, '当前平台非 Windows');
      expect(r.message, isNotEmpty,
          reason: '失败必须携带可读原因，供 SnackBar / InfoBar 直接使用');
    });
  });

  group('valueOr 降级取值', () {
    test('成功态返回真实值', () {
      expect(PlatformCallResult<int>.success(7).valueOr(0), 7);
    });

    test('失败态返回兜底值（仅供明确不关心失败的降级场景）', () {
      expect(PlatformCallResult<int>.failed('x').valueOr(-1), -1);
    });
  });

  group('toString 可诊断性', () {
    test('fallback 状态的字符串包含退化字段名', () {
      final PlatformCallResult<int> r =
          PlatformCallResult<int>.fallback(1, <String>['SMART']);
      expect(r.toString(), contains('SMART'));
      expect(r.toString(), contains('fallback'));
    });

    test('ok 状态不含退化字段段落', () {
      expect(PlatformCallResult<int>.success(1).toString(), isNot(contains('退化字段')));
    });
  });
}