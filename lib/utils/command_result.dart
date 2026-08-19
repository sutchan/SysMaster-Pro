// lib/utils/command_result.dart v1.7.1
// 命令执行结果模型（从 command_executor.dart 抽离）。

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
