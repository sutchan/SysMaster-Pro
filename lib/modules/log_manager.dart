/// 文件名: log_manager.dart
/// 版本: 1.0.8
/// 更新日期: 2025-12-01
/// 作者: Sut
/// 描述: 日志管理模块，用于记录系统日志和操作日志
import 'dart:io';
import 'dart:async';

/// 
enum LogLevel {
  debug,    // 
  info,     // 
  warning,  // 
  error,    // 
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
  
  /// 
  Future<void> initialize({String? logFilePath, LogLevel logLevel = LogLevel.info}) async {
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
    
    // 
    logInfo('', 'LogManager');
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
    
    // 
    // : print
    print(logLine);
    
    // 
    if (_logFile != null) {
      try {
        await _logFile!.writeAsString(logLine, mode: FileMode.append);
      } catch (e) {
        // print
        print(': $e');
      }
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
  
  /// 
  String get logFilePath => _logFilePath;
  
  /// 
  void setLogLevel(LogLevel level) {
    _logLevel = level;
  }
  
  /// 
  Future<void> close() async {
    logInfo('', 'LogManager');
    _logFile = null;
  }
}