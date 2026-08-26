// test/utils/path_validator_test.dart
//
// 路径安全校验（SEC-007）单元测试：防止路径遍历 + 白名单越界 + 扩展名白名单。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/path_validator.dart';

void main() {
  group('PathValidator.isPathSafe (SEC-007 防遍历/越界)', () {
    test('允许白名单目录内的绝对路径', () {
      expect(PathValidator.isPathSafe(r'C:\Users\alice\app.log'), isTrue);
      expect(PathValidator.isPathSafe(r'C:\Windows\Temp\a\b.json'), isTrue);
    });

    test('拒绝路径遍历 (..)', () {
      expect(PathValidator.isPathSafe(r'C:\Users\..\Windows\secret'), isFalse);
      expect(PathValidator.isPathSafe(r'C:\Users\alice\..\etc'), isFalse);
    });

    test('拒绝波浪号 (~)', () {
      expect(PathValidator.isPathSafe(r'C:\Users\alice~1'), isFalse);
    });

    test('拒绝非绝对路径（无盘符）', () {
      expect(PathValidator.isPathSafe('Users/alice/file.txt'), isFalse);
      expect(PathValidator.isPathSafe('/var/log/x.log'), isFalse);
    });

    test('拒绝前缀绕过（C:\\WindowsA 不能冒充 C:\\Windows）', () {
      expect(PathValidator.isPathSafe(r'C:\WindowsA\evil.exe'), isFalse);
      expect(PathValidator.isPathSafe(r'C:\UsersX\evil'), isFalse);
    });

    test('拒绝白名单外的目录', () {
      expect(
        PathValidator.isPathSafe(r'C:\Program Files\app\data.txt'),
        isFalse,
      );
      expect(
        PathValidator.isPathSafe(r'C:\Windows\System32\kernel32.dll'),
        isFalse,
      );
    });
  });

  group('PathValidator.isPathInAllowedDirs', () {
    test('目录自身视为安全', () {
      expect(
        PathValidator.isPathInAllowedDirs(
          r'C:\Users',
          PathValidator.allowedBaseDirs,
        ),
        isTrue,
      );
    });

    test('子路径安全，兄弟前缀不安全', () {
      expect(
        PathValidator.isPathInAllowedDirs(
          r'C:\Users\a\b',
          PathValidator.allowedBaseDirs,
        ),
        isTrue,
      );
      expect(
        PathValidator.isPathInAllowedDirs(
          r'C:\UsersA\b',
          PathValidator.allowedBaseDirs,
        ),
        isFalse,
      );
    });
  });

  group('PathValidator.sanitizePath', () {
    test('剥离危险字符 (.. ~ ; & | > <)', () {
      final out = PathValidator.sanitizePath(r'C:\Users\..\&evil<>.txt');
      expect(out, isNot(contains('..')));
      expect(out, isNot(contains('&')));
      expect(out, isNot(contains('<')));
      expect(out, isNot(contains('>')));
    });
  });

  group('PathValidator.isExtensionAllowed (白名单)', () {
    test('仅允许 .log/.json/.txt，且用 endsWith 防 file.log.exe 绕过', () {
      expect(PathValidator.isExtensionAllowed('a.log'), isTrue);
      expect(PathValidator.isExtensionAllowed('a.json'), isTrue);
      expect(PathValidator.isExtensionAllowed('a.txt'), isTrue);
      expect(PathValidator.isExtensionAllowed('a.exe'), isFalse);
      expect(PathValidator.isExtensionAllowed('a.LOG'), isTrue); // 大小写归一
      expect(PathValidator.isExtensionAllowed('a.log.exe'), isFalse); // 非真后缀
    });
  });
}
