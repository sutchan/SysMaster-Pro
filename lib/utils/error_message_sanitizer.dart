// lib/utils/error_message_sanitizer.dart v1.8.50
// 错误消息清理工具（从 command_executor.dart 抽离）。

class ErrorMessageSanitizer {
  /// 清理敏感信息
  static String sanitize(String message, {bool includeDetails = false}) {
    // 移除 PID 等敏感标识符
    var sanitized = message.replaceAll(RegExp(r'进程 ID[:\s]*\d+'), '指定进程');
    sanitized = sanitized.replaceAll(
      RegExp(r'pid[:\s]*\d+', caseSensitive: false),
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
