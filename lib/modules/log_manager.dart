//  log_manager.dart
//  1.0.10
// : 2025-12-14
//  Sut
// : 

// import 'dart:async' show Timer;
import 'dart:core';
import 'dart:io' show Directory, File, FileMode;
import 'package:path_provider/path_provider.dart' show getApplicationDocumentsDirectory;

// 
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

// class LogManager {
  // 
  static LogManager _instance;
  
  //  
  factory LogManager({bool isTestMode = false}) {
    _instance = LogManager._internal(isTestMode: isTestMode);
    return _instance!;
  }

  //    LogManager._internal({bool isTestMode = false}) : _isTestMode = isTestMode {
    _init();
  }

  // 
  late String _logFilePath;
  // 
  File _logFile;
  // 
  LogLevel _logLevel = LogLevel.info;
  //   final List<String> _logBuffer = [];
  // 
  Timer _bufferTimer;
  //   static const int _bufferSize = 10;
  //   static const int _bufferFlushInterval = 1000;
  //   final bool _isTestMode;

  // 
  Future<void> _init() async {
    // 
    if (_isTestMode) {
      _logFilePath = 'test_log.log';
      _logFile = null;
      return;
    }

    //     try {
      final directory = await getApplicationDocumentsDirectory();
      final logDir = Directory('${directory.path}/logs');
      if (!logDir.existsSync()) {
        logDir.createSync(recursive: true);
      }
      
      final now = DateTime.now();
      _logFilePath = '${logDir.path}/sysmaster_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.log';
      _logFile = File(_logFilePath);
      
      //       _bufferTimer = Timer.periodic(const Duration(milliseconds: _bufferFlushInterval), (_) {
        _flushBuffer();
      });
    } catch (e) {
      //       _logFilePath = 'error_log.log';
      _logFile = null;
    }
  }

  // 
  Future<void> _writeLog(LogLevel level, String message, String source) async {
    if (level.index < _logLevel.index) {
      return;
    }

    final now = DateTime.now();
    final timestamp = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}.${now.millisecond.toString().padLeft(3, '0')}';
    final logLevel = level.toString().split('.').last.toUpperCase();
    final logEntry = '$timestamp [$logLevel] [$source] $message';

    //  
    _logBuffer.add(logEntry);

    // 
    if (_logBuffer.length >= _bufferSize) {
      await _flushBuffer();
    }
  }

  // 
  Future<void> _flushBuffer() async {
    if (_logBuffer.isEmpty) {
      return;
    }

    //     if (_isTestMode || _logFile == null) {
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
      //       _logBuffer.clear();
      print(': $e');
    }
  }

  // 
  Future<void> logDebug(String message, String source) async {
    await _writeLog(LogLevel.debug, message, source);
  }

  // 
  Future<void> logInfo(String message, String source) async {
    await _writeLog(LogLevel.info, message, source);
  }

  // 
  Future<void> logWarning(String message, String source) async {
    await _writeLog(LogLevel.warning, message, source);
  }

  // 
  Future<void> logError(String message, String source) async {
    await _writeLog(LogLevel.error, message, source);
  }

  // 
  Future<void> logCritical(String message, String source) async {
    await _writeLog(LogLevel.critical, message, source);
  }

  // 
  void dispose() {
    _bufferTimer.cancel();
    _bufferTimer = null;
  }

  // 
  String get logFilePath => _logFilePath;

  // 
  void setLogLevel(LogLevel level) {
    _logLevel = level;
  }

  //   Future<void> close() async {
    await logInfo('', 'LogManager');
    // 
    _bufferTimer.cancel();
    _bufferTimer = null;
    // 
    await _flushBuffer();
    _logFile = null;
  }
}