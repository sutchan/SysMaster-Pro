// 命令执行器模块 barrel：CommandExecutor 主类 + 重新导出 CommandResult/PathValidator/ErrorMessageSanitizer，
// 保持既有 import 'command_executor.dart' 的引用兼容。
import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';
import 'package:sysmaster_pro/utils/command_result.dart';
import 'package:sysmaster_pro/utils/error_message_sanitizer.dart';
import 'package:sysmaster_pro/utils/path_validator.dart';
import 'package:sysmaster_pro/services/elevated/elevated_channel.dart';

export 'package:sysmaster_pro/utils/command_result.dart' show CommandResult;
export 'package:sysmaster_pro/utils/path_validator.dart' show PathValidator;
export 'package:sysmaster_pro/utils/error_message_sanitizer.dart'
    show ErrorMessageSanitizer;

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
      final result =
          await Process.run(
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
    } on Exception catch (_) {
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

  /// 以管理员权限执行白名单内的高权限系统操作（双通道之一）。
  ///
  /// 标准用户操作仍走 [run]；仅当操作本质需要管理员（停/启服务、杀受保护进程）
  /// 才调用本方法，经提权代理 [ElevatedChannel] 转发，弹一次 UAC，避免主进程持管理员令牌。
  ///
  /// [op] 白名单操作：stopService / startService / killProcess。
  /// [arg] 已校验参数：服务名或十进制 PID 字符串。
  /// 返回 [CommandResult]，exitCode 0 表示成功（代理侧失败为非零）。
  static Future<CommandResult> runElevated(String op, String arg) async {
    try {
      final res = await ElevatedChannel.invoke(op, arg);
      // exitCode 语义：0 成功；-1 表示根本没能执行（代理缺失/无响应/通信失败等降级），
      // 与"执行了但业务失败"区分开。调用方统一以 ==0 判定成功，故此处不会破坏既有逻辑。
      return CommandResult(
        exitCode: res.ok ? 0 : -1,
        stdout: '',
        stderr: res.ok ? '' : ErrorMessageSanitizer.sanitize(res.detail),
      );
    } on Exception catch (e) {
      return CommandResult(
        exitCode: -1,
        stdout: '',
        stderr: ErrorMessageSanitizer.sanitize('提权执行失败: $e'),
      );
    }
  }

  /// 将文件/目录移入回收站（软删除，可恢复）
  /// 通过 PowerShell 的 COM 对象 Shell.Application 调用，不经过 -Recurse 强制删除，
  /// 避免误删不可恢复。返回是否成功移入回收站。
  static Future<bool> sendToRecycleBin(String path) async {
    if (!PathValidator.isPathSafe(path)) {
      return false;
    }
    final escaped = path.replaceAll("'", "''");
    final ps =
        '''
\$shell = New-Object -ComObject Shell.Application
\$item = \$shell.NameSpace(0).ParseName('$escaped')
if (\$item -ne \$null) { \$item.InvokeVerb('delete'); \$true } else { \$false }
''';
    try {
      final result =
          await Process.run('powershell.exe', [
            '-NoProfile',
            '-NonInteractive',
            '-Command',
            ps,
          ], runInShell: false).timeout(
            defaultTimeout,
            onTimeout: () => throw TimeoutException(
              'sendToRecycleBin timed out after ${defaultTimeout.inSeconds} seconds',
              defaultTimeout,
            ),
          );
      return result.exitCode == 0;
    } on TimeoutException {
      rethrow; // 超时应让调用方感知，不应静默吞掉
    } on Exception catch (e, st) {
      // SEC-009：消息已脱敏；error 参数同样传脱敏串，避免原始异常（含路径）泄露到控制台
      dev.log(
        'sendToRecycleBin 失败: ${ErrorMessageSanitizer.sanitize(e.toString())}',
        name: 'CommandExecutor',
        error: ErrorMessageSanitizer.sanitize(e.toString()),
        stackTrace: st,
      );
      return false;
    }
  }
}
