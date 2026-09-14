// test/security/security_regression_test.dart
//
// 安全回归测试（T-13）：把 docs/technical/security_best_practices_report.md 中
// 已修复的 SEC-001~010 固化为自动化用例，防止回归。
// 覆盖方式：命令注入类（SEC-001~004）对 lib/ 源码做静态扫描；输入校验类
// （SEC-005~009）直接单测纯函数；超时类（SEC-010）以真实命令 + 短超时断言。
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

/// 读取 lib/ 下全部 Dart 源码，并校验扫描确实生效（避免空扫描导致假通过）。
List<File> _libDartFiles() {
  final dir = Directory('lib');
  expect(dir.existsSync(), isTrue, reason: '测试工作目录应为包根（含 lib/）');
  final files = dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();
  expect(files.length, greaterThan(50),
      reason: 'lib/ 下应扫描到足量源码，避免空扫描造成假通过');
  return files;
}

/// 返回 lib/ 中命中 [pattern] 的位置列表（用于断言「零命中」）。
List<String> _scanLib(RegExp pattern) {
  final hits = <String>[];
  for (final file in _libDartFiles()) {
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      if (pattern.hasMatch(lines[i])) {
        hits.add('${file.path}:${i + 1}: ${lines[i].trim()}');
      }
    }
  }
  return hits;
}

void main() {
  group('SEC-001~004 命令注入防护（lib 源码静态扫描，零容忍）', () {
    test('SEC-001/002/004：不存在 runInShell: true', () {
      final hits = _scanLib(RegExp(r'runInShell\s*:\s*true'));
      expect(hits, isEmpty,
          reason: '系统命令必须 runInShell:false：\n${hits.join('\n')}');
    });

    test('SEC-003：不存在 wmic 可执行文件调用', () {
      final hits = _scanLib(RegExp(r"'wmic'"));
      expect(hits, isEmpty,
          reason: 'wmic 已在 Win11 移除，须改用 PowerShell：\n${hits.join('\n')}');
    });

    test('SEC-004：不存在 Shell().run 字符串拼接执行', () {
      final hits = _scanLib(RegExp(r'Shell\(\)\s*\.\s*run'));
      expect(hits, isEmpty,
          reason: '禁止 Shell().run 拼接命令，须用参数数组：\n${hits.join('\n')}');
    });

    test('SEC-003：不存在 Win32_Product CIM 查询', () {
      final hits = _scanLib(RegExp(r'-ClassName\s+Win32_Product'));
      expect(hits, isEmpty,
          reason: 'Win32_Product 会触发 MSI 一致性检查，须改用注册表：\n${hits.join('\n')}');
    });
  });

  group('SEC-005 进程 ID 校验', () {
    test('isValidPid 接受 4~65535，拒绝越界值', () {
      expect(CommandExecutor.isValidPid(4), isTrue);
      expect(CommandExecutor.isValidPid(65535), isTrue);
      for (final bad in const [0, 1, 3, -1, 65536]) {
        expect(CommandExecutor.isValidPid(bad), isFalse, reason: 'PID $bad 应无效');
      }
    });

    test('isCriticalProcess 识别 0/1/4 系统关键进程', () {
      expect(CommandExecutor.isCriticalProcess(0), isTrue);
      expect(CommandExecutor.isCriticalProcess(1), isTrue);
      expect(CommandExecutor.isCriticalProcess(4), isTrue);
      expect(CommandExecutor.isCriticalProcess(1234), isFalse);
    });

    test('validatePid 对越界/关键 PID 抛 ArgumentError，合法 PID 原样返回', () {
      expect(() => CommandExecutor.validatePid(0), throwsArgumentError);
      expect(() => CommandExecutor.validatePid(4), throwsArgumentError);
      expect(() => CommandExecutor.validatePid(70000), throwsArgumentError);
      expect(CommandExecutor.validatePid(1234), 1234);
    });
  });

  group('SEC-006 文件删除路径校验', () {
    test('拒绝路径遍历、相对路径与白名单外路径', () {
      expect(PathValidator.isPathSafe(r'C:\Windows\Temp\..\System32\cmd.exe'),
          isFalse);
      expect(PathValidator.isPathSafe(r'C:\Windows\System32\cmd.exe'), isFalse);
      expect(PathValidator.isPathSafe(r'relative\x.tmp'), isFalse);
    });

    test('放行白名单目录内的绝对路径', () {
      expect(PathValidator.isPathSafe(r'C:\Windows\Temp\a.tmp'), isTrue);
      expect(
          PathValidator.isPathSafe(r'C:\Users\alice\AppData\Local\Temp\b.tmp'),
          isTrue);
    });

    test('目录边界不被前缀绕过（C:\\WindowsA 不属于 C:\\Windows）', () {
      expect(
          PathValidator.isPathInAllowedDirs(r'C:\WindowsA\x', [r'C:\Windows']),
          isFalse);
      expect(
          PathValidator.isPathInAllowedDirs(r'C:\Windows\x', [r'C:\Windows']),
          isTrue);
    });
  });

  group('SEC-007 日志导出路径与扩展名校验', () {
    test('扩展名白名单拒绝双扩展名绕过', () {
      for (final ok in const ['a.log', 'b.json', 'c.txt']) {
        expect(PathValidator.isExtensionAllowed(ok), isTrue);
      }
      for (final bad in const ['a.log.exe', 'x.bat', 'y.ps1', 'z']) {
        expect(PathValidator.isExtensionAllowed(bad), isFalse);
      }
    });

    test('sanitizePath 清除遍历与危险重定向字符', () {
      final cleaned = PathValidator.sanitizePath(r'..\evil&|><;x');
      for (final ch in const ['..', '&', '|', '>', '<', ';']) {
        expect(cleaned.contains(ch), isFalse, reason: '残留危险字符 $ch');
      }
    });
  });

  group('SEC-008 LogManager 单例一致性', () {
    test('多次构造返回同一实例', () {
      expect(identical(LogManager(), LogManager()), isTrue);
    });
  });

  group('SEC-009 错误信息脱敏', () {
    test('includeDetails=true 时仍移除 PID 与绝对路径', () {
      final s = ErrorMessageSanitizer.sanitize(
        r'终止进程失败 pid=4321 路径 C:\Users\bob\secret.txt',
        includeDetails: true,
      );
      expect(s.contains('4321'), isFalse);
      expect(s.contains('bob'), isFalse);
    });

    test('默认返回不含详情的通用文案', () {
      expect(ErrorMessageSanitizer.sanitize('终止进程失败 pid=99'), '终止进程失败');
      expect(ErrorMessageSanitizer.sanitize('设置进程优先级失败'), '设置进程优先级失败');
    });

    test('containsSensitivePattern 识别 token/api_key 模式', () {
      expect(ErrorMessageSanitizer.containsSensitivePattern('api_key=abc'),
          isTrue);
      expect(ErrorMessageSanitizer.containsSensitivePattern('Token: xyz'), isTrue);
      expect(ErrorMessageSanitizer.containsSensitivePattern('普通日志'), isFalse);
    });
  });

  group('SEC-010 命令超时处理', () {
    test('默认超时为 30 秒', () {
      expect(CommandExecutor.defaultTimeout, const Duration(seconds: 30));
    });

    test('超时抛 TimeoutException 而非静默返回', () async {
      await expectLater(
        CommandExecutor.run(
          'powershell.exe',
          ['-NoProfile', '-NonInteractive', '-Command', 'Start-Sleep -Seconds 5'],
          timeout: const Duration(milliseconds: 300),
        ),
        throwsA(isA<TimeoutException>()),
      );
    }, skip: !Platform.isWindows);
  });
}
