// 文件�?log_manager.dart
// 版本: 1.0.10
// 更新日期: 2025-12-14
// 作�? Sut
// 描述: 日志管理模块，用于记录系统操作日�?

import 'dart:async' show Timer;
import 'dart:core';
import 'dart:io' show Directory, File, FileMode;
import 'package:path_provider/path_provider.dart' show getApplicationDocumentsDirectory;

// 日志级别枚举
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

// 日志管理�?
class LogManager {
  // 单例模式实现
  static LogManager? _instance;
  
  // 工厂构造函�?
  factory LogManager({bool isTestMode = false}) {
    _instance ??= LogManager._internal(isTestMode: isTestMode);
    return _instance!;
  }

  // 私有构造函�?
  LogManager._internal({bool isTestMode = false}) : _isTestMode = isTestMode {
    _init();
  }

  // 日志文件路径
  late String _logFilePath;
  // 日志文件对象
  File? _logFile;
  // 日志级别
  LogLevel _logLevel = LogLevel.info;
  // 日志缓冲�?
  final List<String> _logBuffer = [];
  // 缓冲区定时器
  Timer? _bufferTimer;
  // 缓冲区大�?
  static const int _bufferSize = 10;
  // 缓冲区刷新间隔（毫秒�?
  static const int _bufferFlushInterval = 1000;
  // 测试模式标志
  final bool _isTestMode;

  // 初始化日志管理器
  Future<void> _init() async {
    // 测试模式下使用测试日志文�?
    if (_isTestMode) {
      _logFilePath = 'test_log.log';
      _logFile = null;
      return;
    }

    try {
      final directory = await getApplicationDocumentsDirectory();
      final logDir = Directory('${directory.path}/logs');
      if (!logDir.existsSync()) {
        logDir.createSync(recursive: true);
      }
      
      final now = DateTime.now();
      _logFilePath = '${logDir.path}/sysmaster_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.log';
      _logFile = File(_logFilePath);
      
      // 启动缓冲区刷新定时器
      _bufferTimer = Timer.periodic(const Duration(milliseconds: _bufferFlushInterval), (_) {
        _flushBuffer();
      });
    } catch (e) {
      _logFilePath = 'error_log.log';
      _logFile = null;
    }
  }

  // 写入日志
  Future<void> _writeLog(LogLevel level, String message, String source) async {
    if (level.index < _logLevel.index) {
      return;
    }

    final now = DateTime.now();
    final timestamp = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}.${now.millisecond.toString().padLeft(3, '0')}';
    final logLevel = level.toString().split('.').last.toUpperCase();
    final logEntry = '$timestamp [$logLevel] [$source] $message';

    // 添加到日志缓冲区
    _logBuffer.add(logEntry);

    // 缓冲区满时刷�?
    if (_logBuffer.length >= _bufferSize) {
      await _flushBuffer();
    }
  }

  // 刷新日志缓冲�?
  Future<void> _flushBuffer() async {
    if (_logBuffer.isEmpty) {
      return;
    }

    // 测试模式或日志文件为空时，直接清空缓冲区
    if (_isTestMode || _logFile == null) {
      _logBuffer.clear();
      return;
    }

    try {
      final buffer = StringBuffer();
      for (final entry in _logBuffer) {
        buffer.writeln(entry);
      }
      await _logFile!.writeAsString(buffer.toString(), mode: FileMode.append);
      _logBuffer.clear();
    } catch (e) {
      // 写入失败时清空缓冲区
      _logBuffer.clear();
      print('日志写入错误: $e');
    }
  }

  // 记录调试日志
  Future<void> logDebug(String message, String source) async {
    await _writeLog(LogLevel.debug, message, source);
  }

  // 记录信息日志
  Future<void> logInfo(String message, String source) async {
    await _writeLog(LogLevel.info, message, source);
  }

  // 记录警告日志
  Future<void> logWarning(String message, String source) async {
    await _writeLog(LogLevel.warning, message, source);
  }

  // 记录错误日志
  Future<void> logError(String message, String source) async {
    await _writeLog(LogLevel.error, message, source);
  }

  // 记录严重错误日志
  Future<void> logCritical(String message, String source) async {
    await _writeLog(LogLevel.critical, message, source);
  }

  // 释放资源
  void dispose() {
    _bufferTimer?.cancel();
    _bufferTimer = null;
  }

  // 获取日志文件路径
  String get logFilePath => _logFilePath;

  // 设置日志级别
  void setLogLevel(LogLevel level) {
    _logLevel = level;
  }

  // 关闭日志管理�?
  Future<void> close() async {
    await logInfo('关闭日志管理�?, 'LogManager');
    // 取消定时�?
    _bufferTimer?.cancel();
    _bufferTimer = null;
    // 刷新缓冲�?
    await _flushBuffer();
    _logFile = null;
  }
}
