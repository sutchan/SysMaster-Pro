// lib/utils/command_executor.dart v1.8.32
// 命令执行器模块 barrel：CommandExecutor 主类 + 重新导出 CommandResult/PathValidator/ErrorMessageSanitizer，
// 保持既有 import 'command_executor.dart' 的引用兼容。
import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';
import 'command_result.dart';
import 'error_message_sanitizer.dart';
import 'path_validator.dart';

export 'command_result.dart' show CommandResult;
export 'path_validator.dart' show PathValidator;
export 'error_message_sanitizer.dart' show ErrorMessageSanitizer;

class CommandExecutor {
  /// 默认超时时间（30秒）
  static const Duration defaultTimeout = Duration(seconds: 30);

  /// 执行命令（安全版本）
  /// 使用参数数组形式传递参数，禁用 shell 执行
  /// [executable] 要执行的命令
  /// [arguments] 命令参数列表
  /// [timeout] 超时时间
  /// [runInShell] 是否通过 shell 执行（默认 false，更安全）
  /// [stdoutEncoding] / [stderrEncoding] / [workingDirectory] 仅为保持 API 兼容，不推荐使用
  static Future<CommandResult> run(
    String executable,
    List<String> arguments, {
    Duration timeout = defaultTimeout,
    bool runInShell = false,
    // 以下参数为保持 API 兼容，不推荐使用
    Encoding? stdoutEncoding,
    Encoding? stderrEncoding,
    String? workingDirectory,
  }) async {
    try {
      final result = await Process.run(
        executable,
        arguments,
        runInShell: runInShell,
        stdoutEncoding: stdoutEncoding,
        stderrEncoding: stderrEncoding,
        workingDirectory: workingDirectory,
      ).timeout(
        timeout,
        onTimeout: () {
          throw TimeoutException(
            'Command timed out after ${timeout.inSeconds} seconds',
            timeout,
          );
        },
      );

      return CommandResult(
        exitCode: result.exitCode,
        stdout: result.stdout.toString(),
        stderr: result.stderr.toString(),
      );
    } on TimeoutException {
      rethrow;
    } on Object catch (e, StackTrace st) {
      return CommandResult(
        exitCode: -1,
        stdout: '',
        stderr: 'command execution failed',
      );
    }
  }

  /// 验证进程 ID 是否有效
  /// Windows PID 范围通常是 4-65535
  static bool isValidPid(int pid) {
    // Windows PID 从 4 开始（System 进程）
    // PID 0 (Idle) 和 PID 4 (System) 是系统保留的
    return pid >= 4 && pid <= 65535;
  }

  /// 检查是否为系统关键进程
  static bool isCriticalProcess(int pid) {
    final criticalPids = {0, 1, 4}; // System, smss.exe, csrss.exe
    return criticalPids.contains(pid);
  }

  /// 验证并返回安全的 PID
  /// 抛出异常如果 PID 无效或为系统进程
  static int validatePid(int pid) {
    if (!isValidPid(pid)) {
      throw ArgumentError.value(pid, 'pid', 'PID must be between 4 and 65535');
    }
    if (isCriticalProcess(pid)) {
      throw ArgumentError('Cannot operate on system critical process');
    }
    return pid;
  }

  /// 将文件/目录移入回收站（软删除，可恢复）
  /// 通过 PowerShell 的 COM 对象 Shell.Application 调用，不经过 -Recurse 强制删除，
  /// 避免误删不可恢复。返回是否成功移入回收站。
  static Future<bool> sendToRecycleBin(String path) async {
    if (!PathValidator.isPathSafe(path)) {
      return false;
    }
    final escaped = path.replaceAll("'", "''");
    final ps = '''
\$shell = New-Object -ComObject Shell.Application
\$item = \$shell.NameSpace(0).ParseName('$escaped')
if (\$item -ne \$null) { \$item.InvokeVerb('delete'); \$true } else { \$false }
''';
    try {
      final result = await Process.run(
        'powershell.exe',
        ['-NoProfile', '-NonInteractive', '-Command', ps],
        runInShell: false,
      ).timeout(
        defaultTimeout,
        onTimeout: () => throw TimeoutException(
          'sendToRecycleBin timed out after ${defaultTimeout.inSeconds} seconds',
          defaultTimeout,
        ),
      );
      return result.exitCode == 0;
    } on TimeoutException {
      rethrow; // 超时应让调用方感知，不应静默吞掉
    } on Object catch (e, StackTrace st) {
      dev.log(
        'sendToRecycleBin 失败: ${ErrorMessageSanitizer.sanitize(e.toString())}',
        name: 'CommandExecutor',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }
}
