// test/command_executor_test.dart
// 覆盖命令执行器的安全校验逻辑（PID 校验、路径安全校验、回收站软删除边界）。
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

void main() {
  group('CommandExecutor PID 校验', () {
    test('isValidPid 拒绝 < 4 的范围', () {
      expect(CommandExecutor.isValidPid(0), isFalse);
      expect(CommandExecutor.isValidPid(1), isFalse);
      expect(CommandExecutor.isValidPid(3), isFalse);
      expect(CommandExecutor.isValidPid(65536), isFalse);
    });

    test('isValidPid 接受合法范围', () {
      expect(CommandExecutor.isValidPid(4), isTrue);
      expect(CommandExecutor.isValidPid(1000), isTrue);
      expect(CommandExecutor.isValidPid(65535), isTrue);
    });

    test('isCriticalProcess 识别系统保留进程', () {
      expect(CommandExecutor.isCriticalProcess(0), isTrue);
      expect(CommandExecutor.isCriticalProcess(1), isTrue);
      expect(CommandExecutor.isCriticalProcess(4), isTrue);
      expect(CommandExecutor.isCriticalProcess(1234), isFalse);
    });

    test('validatePid 对系统进程抛异常', () {
      expect(() => CommandExecutor.validatePid(4), throwsArgumentError);
      expect(() => CommandExecutor.validatePid(3), throwsArgumentError);
      expect(() => CommandExecutor.validatePid(9999), returnsNormally);
    });
  });

  group('PathValidator 路径安全', () {
    test('isPathSafe 拒绝路径遍历', () {
      expect(PathValidator.isPathSafe(r'C:\Windows\Temp\..\system32'), isFalse);
      expect(PathValidator.isPathSafe(r'..\foo'), isFalse);
      expect(PathValidator.isPathSafe(r'C:\Users\foo~'), isFalse);
    });

    test('isPathSafe 接受合法绝对路径', () {
      expect(PathValidator.isPathSafe(r'C:\Windows\Temp'), isTrue);
      expect(PathValidator.isPathSafe(r'C:\Users\test\file.log'), isTrue);
    });

    test('isPathInAllowedDirs 限定在白名单目录', () {
      final allowed = [r'C:\Windows\Temp', r'C:\Users'];
      expect(
          PathValidator.isPathInAllowedDirs(r'C:\Windows\Temp\a.log', allowed),
          isTrue);
      expect(PathValidator.isPathInAllowedDirs(r'C:\Users\a\b.log', allowed),
          isTrue);
      expect(PathValidator.isPathInAllowedDirs(r'C:\Windows\System32\x', allowed),
          isFalse);
    });

    test('sanitizePath 移除危险字符', () {
      final sanitized = PathValidator.sanitizePath(r'C:\a\..\b;rm&c');
      expect(sanitized.contains('..'), isFalse);
      expect(sanitized.contains(';'), isFalse);
      expect(sanitized.contains('&'), isFalse);
    });
  });

  group('ErrorMessageSanitizer 敏感信息清理', () {
    test('containsSensitivePattern 识别密钥类内容', () {
      expect(ErrorMessageSanitizer.containsSensitivePattern('token=abc'), isTrue);
      expect(ErrorMessageSanitizer.containsSensitivePattern('api_key=xyz'), isTrue);
      expect(ErrorMessageSanitizer.containsSensitivePattern('plain text'), isFalse);
    });
  });

  group('sendToRecycleBin 边界', () {
    test('不安全路径直接返回 false 而不抛异常', () async {
      expect(await CommandExecutor.sendToRecycleBin(r'..\..\Windows\System32'),
          isFalse);
      expect(await CommandExecutor.sendToRecycleBin('not/an/absolute/path'),
          isFalse);
    });

    test('存在的临时文件可移入回收站（Windows 环境）', () async {
      // 非 Windows 环境跳过，避免 CI 误报
      if (!Platform.isWindows) {
        return;
      }
      final tmp = File('${Directory.systemTemp.path}\\smp_test_${DateTime.now().microsecondsSinceEpoch}.tmp');
      await tmp.writeAsString('test');
      final moved = await CommandExecutor.sendToRecycleBin(tmp.path);
      expect(moved, isTrue);
      // PowerShell 异步移入回收站，文件可能短暂仍存在；这里仅验证返回成功
    });
  });
}
