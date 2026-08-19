// lib/screens/log_viewer/log_models.dart v1.7.3
// 日志查看器的日志级别与日志条目模型（从 log_viewer_screen.dart 抽离）。

/// 日志级别（与 openspec/specs/log-viewer 对齐：Debug/Info/Warning/Error/Critical）
enum LogLevel {
  all,
  debug,
  info,
  warning,
  error,
  critical,
}

/// 日志条目
class LogEntry {
  final String id;
  final DateTime timestamp;
  final LogLevel level;
  final String source;
  final String message;

  LogEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.source,
    required this.message,
  });
}
