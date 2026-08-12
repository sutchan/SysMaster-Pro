// lib/utils/command_executor.dart v1.6.3
import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// 命令执行结果
class CommandResult {
  final int exitCode;
  final String stdout;
  final String stderr;

  CommandResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });
}

/// 安全命令执行器
/// 提供安全的系统命令执行功能，防止命令注入并支持超时控制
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
    } catch (e, stackTrace) {
      return CommandResult(
        exitCode: -1,
        stdout: '',
        stderr: e.toString(),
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
    if (!isPathSafe(path)) {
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
      rethrow;
    } catch (_) {
      return false;
    }
  }
}

/// 路径安全验证工具
class PathValidator {
  /// 允许的基础目录列表
  static const List<String> allowedBaseDirs = [
    r'C:\Windows\Temp',
    r'C:\Users',
  ];

  /// 检查路径是否安全（防止路径遍历攻击）
  static bool isPathSafe(String filePath) {
    // 检查是否包含路径遍历字符
    if (filePath.contains('..') || filePath.contains('~')) {
      return false;
    }

    // 检查是否为绝对路径
    if (!filePath.startsWith('\\') &&
        !filePath.startsWith('/') &&
        !RegExp(r'^[A-Za-z]:').hasMatch(filePath)) {
      return false;
    }

    return true;
  }

  /// 检查路径是否在允许的目录范围内
  static bool isPathInAllowedDirs(String filePath, List<String> allowedDirs) {
    if (!isPathSafe(filePath)) {
      return false;
    }

    final normalizedPath = _normalizePath(filePath);

    for (final dir in allowedDirs) {
      final normalizedDir = _normalizePath(dir);
      if (normalizedPath.startsWith(normalizedDir)) {
        return true;
      }
    }

    return false;
  }

  /// 标准化路径
  static String _normalizePath(String path) {
    return path
        .replaceAll('/', Platform.pathSeparator)
        .replaceAll('\\', Platform.pathSeparator)
        .toLowerCase();
  }

  /// 清理路径中的潜在危险字符
  static String sanitizePath(String path) {
    return path
        .replaceAll('..', '')
        .replaceAll('~', '')
        .replaceAll(';', '')
        .replaceAll('&', '')
        .replaceAll('|', '')
        .replaceAll('>', '')
        .replaceAll('<', '')
        .trim();
  }
}

/// 错误消息清理工具
class ErrorMessageSanitizer {
  /// 清理敏感信息
  static String sanitize(String message, {bool includeDetails = false}) {
    // 移除 PID 等敏感标识符
    var sanitized = message.replaceAll(RegExp(r'进程 ID[:\s]*\d+'), '指定进程');
    sanitized = sanitized.replaceAll(RegExp(r'pid[:\s]*\d+', caseSensitive: false), '指定进程');

    // 移除文件路径中的敏感信息
    sanitized = sanitized.replaceAll(RegExp(r'[A-Za-z]:\\[^\\]+\\[^\\]+\\[^\\]+'), '系统路径');

    // 如果不包含详情，只返回通用错误信息
    if (!includeDetails) {
      if (sanitized.contains('终止')) {
        return '终止进程失败';
      }
      if (sanitized.contains('暂停')) {
        return '暂停进程失败';
      }
      if (sanitized.contains('恢复')) {
        return '恢复进程失败';
      }
      if (sanitized.contains('优先级')) {
        return '设置进程优先级失败';
      }
    }

    return sanitized;
  }

  /// 检查消息是否包含敏感模式
  static bool containsSensitivePattern(String message) {
    final patterns = [
      RegExp(r'password=', caseSensitive: false),
      RegExp(r'secret', caseSensitive: false),
      RegExp(r'api[_-]?key', caseSensitive: false),
      RegExp(r'token', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      if (pattern.hasMatch(message)) {
        return true;
      }
    }

    return false;
  }
}
