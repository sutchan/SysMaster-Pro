import 'dart:io';
import 'dart:convert';
import 'dart:developer' as dev;
import 'package:path_provider/path_provider.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

part 'log_manager_api.dart';

part 'log_manager_entry.dart';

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
}
