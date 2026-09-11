// 日志管理·数据模型组：日志级别与日志条目。
part of 'log_manager.dart';

/// 日志级别枚举
enum LogLevel { debug, info, warning, error, critical }

/// 日志条目数据结构
class LogEntry with ValueEquality {
  final DateTime timestamp;
  final LogLevel level;
  final String tag;
  final String message;
  final String? stackTrace;

  LogEntry({
    required this.timestamp,
    required this.level,
    required this.tag,
    required this.message,
    this.stackTrace,
  });

  @override
  List<Object?> get props => [timestamp, level, tag, message, stackTrace];

  /// 将日志条目转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'level': level.toString().split('.').last,
      'tag': tag,
      'message': message,
      'stackTrace': stackTrace,
    };
  }

  /// 从 JSON 创建日志条目
  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      timestamp: DateTime.parse(json['timestamp'] as String),
      level: LogLevel.values.firstWhere(
        (e) => e.toString().split('.').last == json['level'],
        orElse: () => LogLevel.info,
      ),
      tag: json['tag'] as String,
      message: json['message'] as String,
      stackTrace: json['stackTrace'] as String?,
    );
  }

  @override
  String toString() {
    final levelStr = level.toString().split('.').last.toUpperCase();
    return '[${timestamp.toLocal()}] [$levelStr] [$tag] $message';
  }
}

/// 日志管理器 - 提供完整的日志功能
