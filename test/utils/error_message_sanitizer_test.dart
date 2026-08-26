import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/error_message_sanitizer.dart';

void main() {
  group('ErrorMessageSanitizer (SEC-009)', () {
    test('sanitize 移除文件路径', () {
      final out = ErrorMessageSanitizer.sanitize(
        r'C:\Users\alice\app\log.txt failed',
        includeDetails: true,
      );
      expect(out, isNot(contains(r'C:\Users')));
      expect(out, contains('系统路径'));
    });

    test('sanitize 移除 PID', () {
      final out = ErrorMessageSanitizer.sanitize(
        'kill pid 1234 now',
        includeDetails: true,
      );
      expect(out, contains('指定进程'));
      expect(out, isNot(contains('1234')));
    });

    test('sanitize 不带详情时映射已知动作文案', () {
      expect(ErrorMessageSanitizer.sanitize('终止进程失败 x'), '终止进程失败');
      expect(ErrorMessageSanitizer.sanitize('暂停进程失败 x'), '暂停进程失败');
      expect(ErrorMessageSanitizer.sanitize('恢复进程失败 x'), '恢复进程失败');
      expect(
        ErrorMessageSanitizer.sanitize('设置进程优先级失败 x'),
        '设置进程优先级失败',
      );
    });

    test('containsSensitivePattern 检测密钥/令牌', () {
      expect(
        ErrorMessageSanitizer.containsSensitivePattern('password=secret'),
        isTrue,
      );
      expect(
        ErrorMessageSanitizer.containsSensitivePattern('api_key=abc'),
        isTrue,
      );
      expect(ErrorMessageSanitizer.containsSensitivePattern('token abc'), isTrue);
      expect(
        ErrorMessageSanitizer.containsSensitivePattern('normal message'),
        isFalse,
      );
    });
  });
}
