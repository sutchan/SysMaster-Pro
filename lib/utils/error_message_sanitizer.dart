// 错误消息清理工具（从 command_executor.dart 抽离）。

class ErrorMessageSanitizer {
  /// 清理敏感信息
  static String sanitize(String message, {bool includeDetails = false}) {
    // 移除 PID 等敏感标识符
    // 1) 「进程 ID 1234 / 进程ID:1234」；分隔符需覆盖 = : 与空白
    var sanitized = message.replaceAll(
      RegExp(r'进程\s*ID[=:\s]*\d+', caseSensitive: false),
      '指定进程',
    );
    // 2) 「终止进程 1234」等口语化 PID 描述
    sanitized = sanitized.replaceAll(RegExp(r'进程\s+\d+\b'), '指定进程');
    // 3) 「pid=5678 / pid: 5678」；同样需覆盖 =
    sanitized = sanitized.replaceAll(
      RegExp(r'\bpid[=:\s]*\d+', caseSensitive: false),
      '指定进程',
    );

    // 移除文件路径中的敏感信息（覆盖 C:\Users\name 等两段及以上路径，含栈帧中的绝对路径）
    sanitized = sanitized.replaceAll(
      RegExp(r'[A-Za-z]:\\(?:[^\\\s"<>|]+\\)*[^\\\s"<>|]*'),
      '系统路径',
    );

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
