// test/utils/error_message_sanitizer_test.dart
//
// 错误消息脱敏（SEC-009）单元测试：PID/路径移除、敏感模式识别。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/error_message_sanitizer.dart';

void main() {
  group('ErrorMessageSanitizer.sanitize', () {
    test('移除 PID（进程 ID / pid=）', () {
      expect(
        ErrorMessageSanitizer.sanitize('终止进程 1234 失败'),
        isNot(contains('1234')),
      );
      expect(
        ErrorMessageSanitizer.sanitize('pid=5678 不存在'),
        contains('指定进程'),
      );
    });

    test('移除绝对文件路径（C:\\Users\\...）', () {
      final out = ErrorMessageSanitizer.sanitize(
        '读取 C:\\Users\\alice\\app.log 失败',
      );
      expect(out, contains('系统路径'));
      expect(out, isNot(contains('C:\\Users')));
    });

    test('不含详情时返回通用错误（终止/暂停/恢复/优先级关键词）', () {
      expect(
        ErrorMessageSanitizer.sanitize('无法终止进程'),
        '终止进程失败',
      );
      expect(
        ErrorMessageSanitizer.sanitize('无法暂停进程'),
        '暂停进程失败',
      );
      expect(
        ErrorMessageSanitizer.sanitize('无法恢复进程'),
        '恢复进程失败',
      );
      expect(
        ErrorMessageSanitizer.sanitize('无法设置进程优先级'),
        '设置进程优先级失败',
      );
    });

    test('includeDetails=true 保留脱敏后的细节文本', () {
      final out = ErrorMessageSanitizer.sanitize(
        '终止进程 999 于 C:\\Windows\\sys.txt 失败',
        includeDetails: true,
      );
      // 详情模式不替换为通用串，但 PID 与路径仍被脱敏
      expect(out, isNot(contains('999')));
      expect(out, contains('系统路径'));
    });
  });

  group('ErrorMessageSanitizer.containsSensitivePattern', () {
    test('识别 password/secret/api-key/token', () {
      expect(
        ErrorMessageSanitizer.containsSensitivePattern('password=123'),
        isTrue,
      );
      expect(
        ErrorMessageSanitizer.containsSensitivePattern('api_key=abc'),
        isTrue,
      );
      expect(
        ErrorMessageSanitizer.containsSensitivePattern('auth token leaked'),
        isTrue,
      );
      expect(
        ErrorMessageSanitizer.containsSensitivePattern('普通错误信息'),
        isFalse,
      );
    });
  });
}
