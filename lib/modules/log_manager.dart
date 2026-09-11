import 'dart:io';
import 'dart:convert';
import 'dart:developer' as dev;
import 'package:path_provider/path_provider.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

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
class LogManager {
  static final LogManager _instance = LogManager._internal();
  factory LogManager() => _instance;
  LogManager._internal();

  bool _isInitialized = false;
  bool _enabled = true;
  LogLevel _minLevel = LogLevel.info;
  File? _logFile;
  final List<LogEntry> _logEntries = [];
  static const int _maxEntries = 1000;

  bool get isInitialized => _isInitialized;
  bool get enabled => _enabled;
  LogLevel get minLevel => _minLevel;
  List<LogEntry> get logEntries => List.unmodifiable(_logEntries);

  /// 初始化日志管理器
  Future<void> initialize({
    bool enabled = true,
    LogLevel minLevel = LogLevel.info,
    bool writeToFile = true,
  }) async {
    if (_isInitialized) return;

    _enabled = enabled;
    _minLevel = minLevel;

    if (writeToFile) {
      try {
        final directory = await getApplicationDocumentsDirectory();
        final logDir = Directory('${directory.path}/logs');
        if (!await logDir.exists()) {
          await logDir.create(recursive: true);
        }
        final dateStr = DateTime.now().toString().split(' ')[0];
        _logFile = File('${logDir.path}/app_$dateStr.log');
      } on Object catch (e) {
        // SEC-009：原始异常含路径等敏感信息，dev.log 的错误参数改为脱敏串
        dev.log(
          '[LogManager] Failed to initialize log file: ${ErrorMessageSanitizer.sanitize(e.toString())}',
          name: 'LogManager',
        );
      }
    }

    _isInitialized = true;
  }

  /// 检查日志级别是否应该被记录
  bool _shouldLog(LogLevel level) {
    if (!_enabled || !_isInitialized) return false;
    return level.index >= _minLevel.index;
  }

  /// 内部日志记录方法
  Future<void> _log(
    LogLevel level,
    String message,
    String tag, [
    StackTrace? stackTrace,
  ]) async {
    if (!_shouldLog(level)) return;

    // SEC-009 根因修复：写入日志前对 message 与 stackTrace 统一脱敏，
    // 覆盖用户路径（如 C:\Users\name）、PID、敏感串——无论是否命中关键词。
    // includeDetails:true 保留脱敏后的细节文本（路径/用户名已被替换为"系统路径"）。
    message = ErrorMessageSanitizer.sanitize(message, includeDetails: true);
    final String? sanitizedStackTrace = stackTrace == null
        ? null
        : ErrorMessageSanitizer.sanitize(
            stackTrace.toString(),
            includeDetails: true,
          );

    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      tag: tag,
      message: message,
      stackTrace: sanitizedStackTrace,
    );

    _logEntries.add(entry);
    if (_logEntries.length > _maxEntries) {
      _logEntries.removeAt(0);
    }

    dev.log(entry.toString(), name: 'LogManager');

    if (_logFile != null) {
      try {
        await _logFile!.writeAsString(
          '${jsonEncode(entry.toJson())}\n',
          mode: FileMode.append,
        );
      } on Object catch (e) {
        // SEC-009：原始异常含路径等敏感信息，dev.log 的错误参数改为脱敏串
        dev.log(
          '[LogManager] Failed to write log: ${ErrorMessageSanitizer.sanitize(e.toString())}',
          name: 'LogManager',
        );
      }
    }
  }

  /// 记录调试日志
  Future<void> logDebug(String message, String tag) async {
    await _log(LogLevel.debug, message, tag);
  }

  /// 记录信息日志
  Future<void> logInfo(String message, String tag) async {
    await _log(LogLevel.info, message, tag);
  }

  /// 记录警告日志
  Future<void> logWarning(String message, String tag) async {
    await _log(LogLevel.warning, message, tag);
  }

  /// 记录错误日志
  Future<void> logError(
    String message,
    String tag, [
    StackTrace? stackTrace,
  ]) async {
    // 检查消息是否包含敏感信息（SEC-009）
    if (ErrorMessageSanitizer.containsSensitivePattern(message)) {
      message = 'An error occurred';
    }
    await _log(LogLevel.error, message, tag, stackTrace);
  }

  /// 记录严重错误日志
  Future<void> logCritical(
    String message,
    String tag, [
    StackTrace? stackTrace,
  ]) async {
    // 检查消息是否包含敏感信息（SEC-009）
    if (ErrorMessageSanitizer.containsSensitivePattern(message)) {
      message = 'A critical error occurred';
    }
    await _log(LogLevel.critical, message, tag, stackTrace);
  }

  /// 设置日志级别
  void setLogLevel(LogLevel level) {
    _minLevel = level;
  }

  /// 启用/禁用日志
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// 获取指定级别的日志
  List<LogEntry> getLogsByLevel(LogLevel level) {
    return _logEntries.where((e) => e.level == level).toList();
  }

  /// 获取指定标签的日志
  List<LogEntry> getLogsByTag(String tag) {
    return _logEntries.where((e) => e.tag == tag).toList();
  }

  /// 清除内存中的日志
  void clearLogs() {
    _logEntries.clear();
  }

  /// 导出日志到文件（SEC-007）
  /// 增加了路径验证，防止路径遍历攻击
  Future<File?> exportLogs(String path) async {
    try {
      // 验证路径安全性（SEC-007）
      if (!PathValidator.isPathSafe(path)) {
        await logError(
          'Invalid export path: path traversal not allowed',
          'LogManager',
        );
        return null;
      }

      // 验证文件扩展名（SEC-007，使用白名单而非 endsWith 链）
      if (!PathValidator.isExtensionAllowed(path)) {
        await logError('Invalid file extension', 'LogManager');
        return null;
      }

      final file = File(path);
      final buffer = StringBuffer();
      for (final entry in _logEntries) {
        buffer.writeln(jsonEncode(entry.toJson()));
      }
      await file.writeAsString(buffer.toString());
      return file;
    } on Object catch (_) {
      await logError('Failed to export logs', 'LogManager');
      return null;
    }
  }

  /// 释放资源
  /// 注意：LogManager 为全局单例，dispose 不应关闭或清空全局实例
  /// （SEC-008）。此处仅标记初始化状态，保留已记录的日志条目，
  /// 避免任何 Provider 误调用导致全局日志被清空。
  void dispose() {
    _isInitialized = false;
  }
}
