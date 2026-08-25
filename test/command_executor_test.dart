// test/command_executor_test.dart
// CommandExecutor 单元测试（SEC-001 / SEC-005 / SEC-010 核心逻辑）。
// PID 校验为纯 Dart；run() 的端到端冒烟仅在 Windows 下执行（与 CI / 目标平台一致）。
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

void main() {
  group('CommandExecutor.isValidPid', () {
    test('合法 PID 范围 [4, 65535] 返回 true', () {
      expect(CommandExecutor.isValidPid(4), isTrue);
      expect(CommandExecutor.isValidPid(65535), isTrue);
      expect(CommandExecutor.isValidPid(1234), isTrue);
    });

    test('越界 PID 返回 false', () {
      expect(CommandExecutor.isValidPid(0), isFalse);
      expect(CommandExecutor.isValidPid(3), isFalse);
      expect(CommandExecutor.isValidPid(65536), isFalse);
      expect(CommandExecutor.isValidPid(-1), isFalse);
    });
  });

  group('CommandExecutor.isCriticalProcess', () {
    test('系统保留 PID（0/1/4）标记为关键进程', () {
      expect(CommandExecutor.isCriticalProcess(0), isTrue);
      expect(CommandExecutor.isCriticalProcess(1), isTrue);
      expect(CommandExecutor.isCriticalProcess(4), isTrue);
    });

    test('普通 PID 非关键进程', () {
      expect(CommandExecutor.isCriticalProcess(1234), isFalse);
      expect(CommandExecutor.isCriticalProcess(65535), isFalse);
    });
  });

  group('CommandExecutor.validatePid', () {
    test('合法且非关键 PID 原样返回', () {
      expect(CommandExecutor.validatePid(1234), equals(1234));
    });

    test('越界 PID 抛出 ArgumentError', () {
      expect(() => CommandExecutor.validatePid(3), throwsA(isA<ArgumentError>()));
      expect(() => CommandExecutor.validatePid(70000), throwsA(isA<ArgumentError>()));
    });

    test('系统关键 PID 抛出 ArgumentError', () {
      expect(() => CommandExecutor.validatePid(4), throwsA(isA<ArgumentError>()));
    });
  });

  group('CommandExecutor.run（SEC-001 参数化 + runInShell:false）', () {
    test('Windows 下以参数数组执行并返回结果', () async {
      if (!Platform.isWindows) {
        // 非 Windows 环境跳过（CI 与目标平台均为 Windows）。
        return;
      }
      final result = await CommandExecutor.run(
        'powershell.exe',
        ['-NoProfile', '-NonInteractive', '-Command', 'Write-Output hello-sysmaster'],
        runInShell: false,
      );
      expect(result.exitCode, equals(0));
      expect(result.stdout, contains('hello-sysmaster'));
    });

    test('命令超时（SEC-010）触发 TimeoutException', () async {
      if (!Platform.isWindows) return;
      // 30s 超时测试过慢，这里验证超时机制本身：用极小超时等待一个会挂起的命令。
      expect(
        () => CommandExecutor.run(
          'powershell.exe',
          ['-NoProfile', '-NonInteractive', '-Command', 'Start-Sleep -Seconds 5'],
          runInShell: false,
          timeout: const Duration(milliseconds: 200),
        ),
        throwsA(isA<TimeoutException>()),
      );
    });
  });
}
