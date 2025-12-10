/// 文件名: log_manager.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-04

/// 作者: Sut

/// 描述: 日志管理模块，用于记录系统日志和操作日志

import 'dart:io';

import 'dart:async';

///

enum LogLevel {

  debug, //

  info, //

  warning, //

  error, //

  critical, //

}

///

class LogManager {

  //

  static final LogManager _instance = LogManager._internal();

  factory LogManager() => _instance;

  LogManager._internal();

  //

  String _logFilePath = '';

  //

  LogLevel _logLevel = LogLevel.info;

  //

  File? _logFile;

  // 日志缓冲区，用于批量写入

  final List<String> _logBuffer = [];

  // 最大缓冲区大小

  static const int _maxBufferSize = 10;

  // 缓冲写入定时器

  Timer? _bufferTimer;

  ///

  Future<void> initialize(

      {String? logFilePath, LogLevel logLevel = LogLevel.info}) async {

    _logLevel = logLevel;

    //

    if (logFilePath == null) {

      final appDataDir = Platform.environment['APPDATA'] ?? '';

      _logFilePath = '$appDataDir\\SysMaster-Pro\\logs\\app.log';

    } else {

      _logFilePath = logFilePath;

    }

    // [FIXED] Comment

    final logDir = Directory(_logFilePath).parent;

    if (!logDir.existsSync()) {

      logDir.createSync(recursive: true);

    }

    //

    _logFile = File(_logFilePath);

    if (!_logFile!.existsSync()) {

      _logFile!.createSync();

    }

    // 启动缓冲写入定时器

    _startBufferTimer();

    //

    logInfo('', 'LogManager');

  }

  /// 启动缓冲写入定时器

  void _startBufferTimer() {

    // 每500毫秒检查一次缓冲区

    _bufferTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {

      if (_logBuffer.isNotEmpty) {

        _flushBuffer();

      }

    });

  }

  /// 刷新日志缓冲区到文件

  Future<void> _flushBuffer() async {

    if (_logBuffer.isEmpty || _logFile == null) {

      return;

    }

    // 复制缓冲区内容并清空

    final bufferCopy = List<String>.from(_logBuffer);

    _logBuffer.clear();

    try {

      // 批量写入缓冲区内容

      await _logFile!.writeAsString(bufferCopy.join(''), mode: FileMode.append);

    } catch (e) {

      // 写入失败，将日志放回到缓冲区

      _logBuffer.insertAll(0, bufferCopy);

      // 写入日志失败，这里不能再使用日志管理器记录（避免递归调用）

    }

  }

  ///

  String _getLogLevelString(LogLevel level) {

    switch (level) {

      case LogLevel.debug:

        return 'DEBUG';

      case LogLevel.info:

        return 'INFO';

      case LogLevel.warning:

        return 'WARNING';

      case LogLevel.error:

        return 'ERROR';

      case LogLevel.critical:

        return 'CRITICAL';

    }

  }

  ///

  Future<void> _writeLog(LogLevel level, String message, String source) async {

    //

    if (level.index < _logLevel.index) {

      return;

    }

    //

    final timestamp = DateTime.now().toIso8601String();

    final levelStr = _getLogLevelString(level);

    final logLine = '$timestamp [$levelStr] [$source] $message\n';

    // 在调试模式下输出到控制台，生产模式下可以注释掉或使用更高效的日志输出方式

    // 注意：这行代码会在每次记录日志时输出到控制台，生产环境下可能需要调整

    if (_logLevel == LogLevel.debug) {

      // 仅在调试模式下输出到控制台

    }

    // 将日志添加到缓冲区

    _logBuffer.add(logLine);

    // 如果缓冲区满了，立即刷新

    if (_logBuffer.length >= _maxBufferSize) {

      await _flushBuffer();

    }

  }

  ///

  Future<void> logDebug(String message, String source) async {

    await _writeLog(LogLevel.debug, message, source);

  }

  ///

  Future<void> logInfo(String message, String source) async {

    await _writeLog(LogLevel.info, message, source);

  }

  ///

  Future<void> logWarning(String message, String source) async {

    await _writeLog(LogLevel.warning, message, source);

  }

  ///

  Future<void> logError(String message, String source) async {

    await _writeLog(LogLevel.error, message, source);

  }

  ///

  Future<void> logCritical(String message, String source) async {

    await _writeLog(LogLevel.critical, message, source);

  }

  /// 释放资源，取消定时器

  void dispose() {

    _bufferTimer?.cancel();

    _bufferTimer = null;

  }

  ///

  String get logFilePath => _logFilePath;

  ///

  void setLogLevel(LogLevel level) {

    _logLevel = level;

  }

  ///

  Future<void> close() async {

    logInfo('', 'LogManager');

    // 停止缓冲定时器

    _bufferTimer?.cancel();

    _bufferTimer = null;

    // 刷新剩余日志

    await _flushBuffer();

    _logFile = null;

  }

}
