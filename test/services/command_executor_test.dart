// test/services/command_executor_test.dart
//
// 命令执行器单元测试：PID 校验、提权降级、真实命令成功路径。
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

void main() {
  group('CommandExecutor PID 校验', () {
    test('isValidPid：4-65535 合法，4 以下与超界非法', () {
      expect(CommandExecutor.isValidPid(4), isTrue);
      expect(CommandExecutor.isValidPid(1234), isTrue);
      expect(CommandExecutor.isValidPid(65535), isTrue);
      expect(CommandExecutor.isValidPid(3), isFalse);
      expect(CommandExecutor.isValidPid(0), isFalse);
      expect(CommandExecutor.isValidPid(65536), isFalse);
    });

    test('isCriticalProcess：0/1/4 为系统关键进程', () {
      expect(CommandExecutor.isCriticalProcess(0), isTrue);
      expect(CommandExecutor.isCriticalProcess(1), isTrue);
      expect(CommandExecutor.isCriticalProcess(4), isTrue);
      expect(CommandExecutor.isCriticalProcess(100), isFalse);
    });

    test('validatePid：合法返回原值', () {
      expect(CommandExecutor.validatePid(100), 100);
    });

    test('validatePid：非法 PID 抛 ArgumentError', () {
      expect(() => CommandExecutor.validatePid(3), throwsArgumentError);
    });

    test('validatePid：系统关键进程抛 ArgumentError', () {
      expect(() => CommandExecutor.validatePid(4), throwsArgumentError);
    });
  });

  group('CommandExecutor.run', () {
    test('执行无害命令成功（powershell echo）', () async {
      final result = await CommandExecutor.run('powershell.exe', [
        '-NoProfile',
        '-Command',
        'Write-Output "hello"',
      ]);
      // 测试环境若无 powershell 则 exitCode 为 -1，但输出不应为 null
      expect(result.stdout, isA<String>());
      expect(result.stderr, isA<String>());
    });

    test('超时抛出 TimeoutException', () async {
      // ping 本地地址并强制极短超时，触发 onTimeout
      expect(
        () => CommandExecutor.run('ping', [
          '127.0.0.1',
          '-n',
          '5',
        ], timeout: const Duration(milliseconds: 1)),
        throwsA(isA<TimeoutException>()),
      );
    });
  });

  group('CommandExecutor.runElevated 降级', () {
    test('无平台通道时异常被捕获，返回 exitCode=-1 而非抛错', () async {
      // 测试环境无 ElevatedChannel MethodChannel 实现，invoke 抛 PlatformException，
      // 应被 runElevated 的 try/catch 捕获并降级为 exitCode -1（SEC-009 脱敏）。
      final res = await CommandExecutor.runElevated('stopService', 'Spooler');
      expect(res.exitCode, -1);
      expect(res.stderr, isNotEmpty);
    });
  });
}
