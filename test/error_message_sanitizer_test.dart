// test/error_message_sanitizer_test.dart
// ErrorMessageSanitizer 单元测试（SEC-009 错误脱敏核心逻辑，纯 Dart）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/error_message_sanitizer.dart';

void main() {
  group('ErrorMessageSanitizer.sanitize', () {
    test('移除消息中的进程 ID（中文「进程 ID」格式）', () {
      final out = ErrorMessageSanitizer.sanitize('终止进程失败，进程 ID: 1234 不存在');
      expect(out, equals('终止进程失败'));
      expect(out, isNot(contains('1234')));
    });

    test('移除消息中的 pid（英文 pid 格式，大小写不敏感）', () {
      final out = ErrorMessageSanitizer.sanitize('operation failed pid=4321');
      expect(out, isNot(contains('4321')));
      expect(out, contains('指定进程'));
    });

    test('移除深层文件路径中的敏感信息', () {
      final out = ErrorMessageSanitizer.sanitize(
        r'无法写入 C:\Users\alice\AppData\secret\log.txt',
      );
      expect(out, isNot(contains('alice')));
      expect(out, contains('系统路径'));
    });

    test('含「终止」关键词时返回通用文案（includeDetails=false）', () {
      final out = ErrorMessageSanitizer.sanitize('终止进程时发生未知错误',
          includeDetails: false);
      expect(out, equals('终止进程失败'));
    });

    test('含「暂停」关键词时返回通用文案', () {
      final out = ErrorMessageSanitizer.sanitize('暂停进程超时', includeDetails: false);
      expect(out, equals('暂停进程失败'));
    });

    test('含「恢复」关键词时返回通用文案', () {
      final out = ErrorMessageSanitizer.sanitize('恢复进程异常', includeDetails: false);
      expect(out, equals('恢复进程失败'));
    });

    test('含「优先级」关键词时返回通用文案', () {
      final out = ErrorMessageSanitizer.sanitize('设置进程优先级失败', includeDetails: false);
      expect(out, equals('设置进程优先级失败'));
    });

    test('includeDetails=true 时保留脱敏后的原始结构（不强制通用文案）', () {
      final out = ErrorMessageSanitizer.sanitize('终止进程失败 pid=9999',
          includeDetails: true);
      expect(out, isNot(contains('9999')));
      expect(out, contains('指定进程'));
      expect(out, isNot(equals('终止进程失败')));
    });

    test('不含敏感关键词且不要求详情时原样返回', () {
      final out = ErrorMessageSanitizer.sanitize('磁盘空间不足', includeDetails: false);
      expect(out, equals('磁盘空间不足'));
    });
  });

  group('ErrorMessageSanitizer.containsSensitivePattern', () {
    test('识别 password= 敏感模式', () {
      expect(ErrorMessageSanitizer.containsSensitivePattern('password=secret123'), isTrue);
    });

    test('识别 secret 关键词', () {
      expect(ErrorMessageSanitizer.containsSensitivePattern('secret key leaked'), isTrue);
    });

    test('识别 api-key 变体（连字符/下划线，大小写不敏感）', () {
      expect(ErrorMessageSanitizer.containsSensitivePattern('API_KEY=mock'), isTrue);
      expect(ErrorMessageSanitizer.containsSensitivePattern('api_key=mock'), isTrue);
    });

    test('识别 token 关键词', () {
      expect(ErrorMessageSanitizer.containsSensitivePattern('auth token expired'), isTrue);
    });

    test('普通错误消息不含敏感模式', () {
      expect(ErrorMessageSanitizer.containsSensitivePattern('进程已结束'), isFalse);
    });
  });
}
