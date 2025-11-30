// 文件名: log_manager.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 日志管理模块，用于记录应用日志

import 'dart:io';
import 'dart:async';

/// 日志级别枚举
enum LogLevel {
  debug,    // 调试信息
  info,     // 普通信息
  warning,  // 警告信息
  error,    // 错误信息
  critical, // 严重错误信息
}

/// 日志管理器
class LogManager {
  // 单例实例
  static final LogManager _instance = LogManager._internal();
  factory LogManager() => _instance;
  LogManager._internal();
  
  // 日志文件路径
  String _logFilePath = '';
  
  // 日志级别过滤
  LogLevel _logLevel = LogLevel.info;
  
  // 日志文件写入流
  File? _logFile;
  
  /// 初始化日志管理器
  Future<void> initialize({String? logFilePath, LogLevel logLevel = LogLevel.info}) async {
    _logLevel = logLevel;
    
    // 设置默认日志文件路径
    if (logFilePath == null) {
      final appDataDir = Platform.environment['APPDATA'] ?? '';
      _logFilePath = '$appDataDir\\SysMaster-Pro\\logs\\app.log';
    } else {
      _logFilePath = logFilePath;
    }
    
    // 确保日志目录存在
    final logDir = Directory(_logFilePath).parent;
    if (!logDir.existsSync()) {
      logDir.createSync(recursive: true);
    }
    
    // 打开日志文件
    _logFile = File(_logFilePath);
    if (!_logFile!.existsSync()) {
      _logFile!.createSync();
    }
    
    // 写入启动日志
    logInfo('日志管理器初始化成功', 'LogManager');
  }
  
  /// 获取日志级别字符串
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
  
  /// 写入日志
  Future<void> _writeLog(LogLevel level, String message, String source) async {
    // 检查日志级别
    if (level.index < _logLevel.index) {
      return;
    }
    
    // 格式化日志
    final timestamp = DateTime.now().toIso8601String();
    final levelStr = _getLogLevelString(level);
    final logLine = '$timestamp [$levelStr] [$source] $message\n';
    
    // 输出到控制台
    // 注意：这里使用print是安全的，因为这是日志系统本身，不会导致递归调用
    print(logLine);
    
    // 写入到文件
    if (_logFile != null) {
      try {
        await _logFile!.writeAsString(logLine, mode: FileMode.append);
      } catch (e) {
        // 写入日志文件失败时，只能使用print，因为日志系统本身出现问题
        print('写入日志文件失败: $e');
      }
    }
  }
  
  /// 记录调试日志
  Future<void> logDebug(String message, String source) async {
    await _writeLog(LogLevel.debug, message, source);
  }
  
  /// 记录普通日志
  Future<void> logInfo(String message, String source) async {
    await _writeLog(LogLevel.info, message, source);
  }
  
  /// 记录警告日志
  Future<void> logWarning(String message, String source) async {
    await _writeLog(LogLevel.warning, message, source);
  }
  
  /// 记录错误日志
  Future<void> logError(String message, String source) async {
    await _writeLog(LogLevel.error, message, source);
  }
  
  /// 记录严重错误日志
  Future<void> logCritical(String message, String source) async {
    await _writeLog(LogLevel.critical, message, source);
  }
  
  /// 获取日志文件路径
  String get logFilePath => _logFilePath;
  
  /// 设置日志级别
  void setLogLevel(LogLevel level) {
    _logLevel = level;
  }
  
  /// 关闭日志管理器
  Future<void> close() async {
    logInfo('日志管理器关闭', 'LogManager');
    _logFile = null;
  }
}