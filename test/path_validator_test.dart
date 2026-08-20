// test/path_validator_test.dart v1.8.10
// PathValidator 单元测试（纯 Dart 逻辑，不依赖平台/Flutter）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/path_validator.dart';

void main() {
  group('PathValidator.isPathSafe', () {
    test('合法相对路径返回 true', () {
      expect(PathValidator.isPathSafe('reports/maintenance.log'), isTrue);
      expect(PathValidator.isPathSafe('data'), isTrue);
    });

    test('含父目录遍历返回 false', () {
      expect(PathValidator.isPathSafe('a/../secret'), isFalse);
      expect(PathValidator.isPathSafe('../etc/passwd'), isFalse);
    });

    test('绝对路径返回 false', () {
      expect(PathValidator.isPathSafe('/etc/passwd'), isFalse);
      expect(PathValidator.isPathSafe(r'C:\Windows\system32'), isFalse);
    });

    test('Null 字节返回 false', () {
      expect(PathValidator.isPathSafe('a\u0000b'), isFalse);
    });

    test('空路径返回 false', () {
      expect(PathValidator.isPathSafe(''), isFalse);
    });
  });

  group('PathValidator.isExtensionAllowed', () {
    test('白名单扩展名返回 true', () {
      expect(PathValidator.isExtensionAllowed('report.log'), isTrue);
      expect(PathValidator.isExtensionAllowed('data.json'), isTrue);
      expect(PathValidator.isExtensionAllowed('notes.txt'), isTrue);
    });

    test('非白名单扩展名返回 false', () {
      expect(PathValidator.isExtensionAllowed('report.log.exe'), isFalse);
      expect(PathValidator.isExtensionAllowed('script.sh'), isFalse);
      expect(PathValidator.isExtensionAllowed('noext'), isFalse);
    });

    test('大小写不敏感', () {
      expect(PathValidator.isExtensionAllowed('REPORT.LOG'), isTrue);
    });
  });
}
