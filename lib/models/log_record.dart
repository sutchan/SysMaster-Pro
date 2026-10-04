// lib/models/log_record.dart v1.8.149
// 审计日志模型。LogsScreen 消费，日志由各业务动作写入。

/// 日志级别。
enum LogLevel { info, success, warning, error }

/// 一条审计日志记录。
class LogRecord {
  final String id;
  final DateTime timestamp;
  final LogLevel level;

  /// 产生日志的模块名（如「内存优化」「进程管理」）。
  final String module;
  final String message;

  LogRecord({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.module,
    required this.message,
  });
}
