import 'dart:io';
import 'dart:async';
import 'package:intl/intl.dart';

/// 日志管理器类，用于处理应用程序的日志记录
class LogManager {
  static final LogManager _instance = LogManager._privateConstructor();
  static final String _logDirectory = 'logs';
  static final String _logFile = 'app_logs.txt';
  static final int _maxLogSize = 1024 * 1024; // 1MB
  static final int _maxLogFiles = 5;
  
  factory LogManager() {
    return _instance;
  }
  
  LogManager._privateConstructor() {
    _ensureLogDirectoryExists();
  }
  
  /// 确保日志目录存在
  void _ensureLogDirectoryExists() async {
    final directory = Directory(_logDirectory);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
  }
  
  /// 记录调试级别日志
  static void debug(String message) {
    _log('DEBUG', message);
  }
  
  /// 记录信息级别日志 - 兼容方法名，接受2个参数
  static void logInfo(String source, String message) {
    _log('INFO', '$source: $message');
  }
  
  /// 记录信息级别日志
  static void info(String message) {
    _log('INFO', message); // 直接使用内部方法，避免参数不匹配
  }
  
  /// 记录警告级别日志
  static void warning(String message) {
    _log('WARNING', message);
  }
  
  /// 记录警告级别日志 - 兼容方法名，接受2个参数
  static void logWarning(String source, String message) {
    _log('WARNING', '$source: $message');
  }
  
  /// 记录错误级别日志 - 兼容方法名，接受2个参数
  static void logError(String source, String message) {
    _log('ERROR', '$source: $message');
  }
  
  /// 记录错误级别日志
  static void error(String message, {Exception? exception}) {
    String errorMessage = message;
    if (exception != null) {
      errorMessage += '\nException: ${exception.toString()}';
    }
    _log('ERROR', errorMessage); // 直接使用内部方法，避免参数不匹配
  }
  
  /// 记录致命级别日志
  static void fatal(String message, {Exception? exception}) {
    String errorMessage = message;
    if (exception != null) {
      errorMessage += '\nException: ${exception.toString()}';
    }
    _log('FATAL', errorMessage);
  }
  
  /// 内部日志记录方法
  static void _log(String level, String message) {
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(now);
    final logEntry = '$formattedDate [$level] $message\n';
    
    // 打印到控制台
    print(logEntry.trim());
    
    // 异步写入文件
    _writeToFile(logEntry);
  }
  
  /// 异步写入日志到文件
  static Future<void> _writeToFile(String logEntry) async {
    try {
      final logDir = Directory(_logDirectory);
      if (!await logDir.exists()) {
        await logDir.create(recursive: true);
      }
      
      final logFilePath = '${_logDirectory}/$_logFile';
      final logFile = File(logFilePath);
      
      // 检查文件大小并进行日志轮转
      if (await logFile.exists() && await logFile.length() > _maxLogSize) {
        await _rotateLogs();
      }
      
      // 写入日志
      await logFile.writeAsString(logEntry, mode: FileMode.append);
    } catch (e) {
      // 如果写入失败，至少打印到控制台
      print('Failed to write to log file: $e');
    }
  }
  
  /// 日志轮转方法
  static Future<void> _rotateLogs() async {
    try {
      // 移除最旧的日志文件
      for (int i = _maxLogFiles - 1; i > 0; i--) {
        final oldFile = File('${_logDirectory}/$_logFile.$i');
        if (await oldFile.exists()) {
          if (i == _maxLogFiles - 1) {
            await oldFile.delete();
          } else {
            await oldFile.rename('${_logDirectory}/$_logFile.${i + 1}');
          }
        }
      }
      
      // 将当前日志文件重命名为第一个轮转文件
      final currentFile = File('${_logDirectory}/$_logFile');
      if (await currentFile.exists()) {
        await currentFile.rename('${_logDirectory}/$_logFile.1');
      }
    } catch (e) {
      print('Failed to rotate logs: $e');
    }
  }
}