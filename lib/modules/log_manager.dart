import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../utils/config_manager.dart';

/// 日志级别枚举
enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

/// 日志条目类
class LogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final String message;
  final String source;
  
  LogEntry(this.timestamp, this.level, this.message, this.source);
  
  @override
  String toString() {
    final timeFormat = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
    return '[${timeFormat.format(timestamp)}] [${level.name.toUpperCase()}] [$source] $message';
  }
}

/// 日志管理器类，提供静态日志方法
class LogManager {
  static late String _logFilePath;
  static LogLevel _currentLogLevel = LogLevel.info;
  static bool _isInitialized = false;
  
  /// 初始化日志管理器
  static void init() {
    if (_isInitialized) return;
    
    try {
      _setupLogFile();
      _currentLogLevel = _getLogLevelFromConfig();
      _isInitialized = true;
      
      // 记录初始化日志到控制台
      _writeToConsole(LogLevel.info, '日志管理器初始化成功', 'LogManager');
    } catch (e) {
      // 如果初始化失败，至少要能输出错误信息到控制台
      print('[${DateTime.now()}] [ERROR] [LogManager] 日志管理器初始化失败: $e');
    }
  }
  
  /// 设置日志文件路径
  static Future<void> _setupLogFile() async {
    try {
      final directory = await getApplicationSupportDirectory();
      final logDir = Directory('${directory.path}\logs');
      if (!await logDir.exists()) {
        await logDir.create(recursive: true);
      }
      
      final dateFormat = DateFormat('yyyyMMdd');
      _logFilePath = '${logDir.path}\sysmaster_${dateFormat.format(DateTime.now())}.log';
    } catch (e) {
      // 如果无法获取应用目录，使用当前工作目录
      _logFilePath = 'sysmaster_${DateTime.now().millisecondsSinceEpoch}.log';
      print('[${DateTime.now()}] [WARNING] [LogManager] 无法创建标准日志目录，使用当前目录: $e');
    }
  }
  
  /// 从配置获取日志级别
  static LogLevel _getLogLevelFromConfig() {
    try {
      final configManager = ConfigManager();
      configManager.loadConfig();
      final config = configManager.getConfig();
      final logLevelStr = config.general.logLevel.toLowerCase();
      
      switch (logLevelStr) {
        case 'debug':
          return LogLevel.debug;
        case 'warning':
          return LogLevel.warning;
        case 'error':
          return LogLevel.error;
        case 'fatal':
          return LogLevel.fatal;
        case 'info':
        default:
          return LogLevel.info;
      }
    } catch (e) {
      print('[${DateTime.now()}] [WARNING] [LogManager] 无法从配置获取日志级别，使用默认级别: $e');
      return LogLevel.info;
    }
  }
  
  /// 设置日志级别
  static void setLogLevel(LogLevel level) {
    _currentLogLevel = level;
    _writeToConsole(LogLevel.info, '日志级别已设置为: ${level.name}', 'LogManager');
    _writeToLogFile(LogLevel.info, '日志级别已设置为: ${level.name}', 'LogManager');
  }
  
  /// 记录调试日志
  static void logDebug(String message, String source) {
    _log(LogLevel.debug, message, source);
  }
  
  /// 记录信息日志
  static void logInfo(String message, String source) {
    _log(LogLevel.info, message, source);
  }
  
  /// 记录警告日志
  static void logWarning(String message, String source) {
    _log(LogLevel.warning, message, source);
  }
  
  /// 记录错误日志
  static void logError(String message, String source) {
    _log(LogLevel.error, message, source);
  }
  
  /// 记录致命错误日志
  static void logFatal(String message, String source) {
    _log(LogLevel.fatal, message, source);
  }
  
  /// 核心日志记录方法
  static void _log(LogLevel level, String message, String source) {
    if (!_isInitialized) {
      // 如果未初始化，至少输出到控制台
      print('[${DateTime.now()}] [${level.name.toUpperCase()}] [$source] $message');
      return;
    }
    
    if (level.index >= _currentLogLevel.index) {
      _writeToConsole(level, message, source);
      _writeToLogFile(level, message, source);
    }
  }
  
  /// 写入控制台
  static void _writeToConsole(LogLevel level, String message, String source) {
    final entry = LogEntry(DateTime.now(), level, message, source);
    
    // 根据日志级别设置不同颜色（在支持的终端中）
    String colorCode = '';
    String resetCode = '\x1B[0m';
    
    switch (level) {
      case LogLevel.debug:
        colorCode = '\x1B[36m'; // Cyan
        break;
      case LogLevel.warning:
        colorCode = '\x1B[33m'; // Yellow
        break;
      case LogLevel.error:
      case LogLevel.fatal:
        colorCode = '\x1B[31m'; // Red
        break;
      default:
        colorCode = '';
    }
    
    if (colorCode.isNotEmpty && Platform.isWindows) {
      // Windows 终端可能不支持所有颜色代码，简化处理
      print(entry.toString());
    } else {
      print('$colorCode${entry.toString()}$resetCode');
    }
  }
  
  /// 写入日志文件
  static void _writeToLogFile(LogLevel level, String message, String source) {
    try {
      final entry = LogEntry(DateTime.now(), level, message, source);
      final logFile = File(_logFilePath);
      logFile.writeAsStringSync('${entry.toString()}\n', mode: FileMode.append, flush: true);
    } catch (e) {
      // 避免日志写入失败影响应用程序运行
      print('[${DateTime.now()}] [ERROR] [LogManager] 写入日志文件失败: $e');
    }
  }
}