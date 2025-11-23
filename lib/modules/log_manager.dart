/// 文件名: log_manager.dart
///
/// 版本: 1.0.0
/// 更新日期: 2025-11-22
/// 描述: 日志管理工具类，提供应用程序日志记录功能
/// 支持不同级别的日志记录，包括 Debug、Info、Warning、Error 和 Critical

import 'dart:io';
import 'dart:async';
import 'package:path/path.dart' as path;
import 'package:intl/intl.dart';
import '../utils/file_util.dart';

/// 日志级别枚举
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
  fatal,
}

/// 日志条目类，用于表示单条日志记录
class LogEntry {
  /// 日志时间戳
  final DateTime timestamp;
  
  /// 日志级别
  final LogLevel level;
  
  /// 日志消息
  final String message;
  
  /// 日志来源
  final String source;
  
  /// 构造函数
  LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    required this.source,
  });
}

/// 日志管理类，用于记录和管理应用程序日志
///
/// 提供不同级别的日志记录功能，支持日志文件轮转和大小限制
/// 使用单例模式确保全局日志记录的一致性
class LogManager {
  // Singleton instance
  static final LogManager _instance = LogManager._internal();
  
  // Factory constructor for singleton access
  factory LogManager() {
    return _instance;
  }
  
  // Private constructor
  LogManager._internal();
  
  // 日志文件配置
  late File _logFile;
  late Directory _logDirectory;
  final int _maxLogFileSize = 10 * 1024 * 1024; // 10MB
  final int _maxLogFiles = 5;
  bool _isInitialized = false;
  
  /// 日志条目列表，用于在内存中存储最近的日志
  static List<LogEntry> _logEntries = [];
  
  /// 初始化日志管理器
  ///
  /// [appName] 应用程序名称，用于创建日志文件路径
  /// [logDir] 可选参数，指定日志文件目录，默认为应用程序文档目录
  ///
  /// 初始化日志文件路径，如果日志文件不存在则创建
  Future<void> initialize(String appName, {String? logDir}) async {
    if (_isInitialized) return;
    
    try {
      // 设置日志目录
      if (logDir != null) {
        _logDirectory = Directory(logDir);
      } else {
        // 使用应用程序文档目录下的 logs 文件夹
        final appDir = await FileUtil.getAppDirectory();
        _logDirectory = Directory(path.join(appDir.path, 'logs'));
      }
      
      // 确保日志目录存在
      if (!await _logDirectory.exists()) {
        await _logDirectory.create(recursive: true);
      }
      
      // 设置日志文件路径（按日期命名）
      final today = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(today);
      _logFile = File(path.join(_logDirectory.path, '${appName}_$dateStr.log'));
      
      _isInitialized = true;
      _log(LogLevel.info, 'LogManager initialized successfully', 'LogManager');
    } catch (e) {
      print('Failed to initialize LogManager: $e');
      rethrow;
    }
  }
  
  /// 初始化日志管理器（静态方法）
  static Future<void> init() async {
    await _instance.initialize('SysMaster-Pro');
  }
  
  /// 获取最近的日志条目
  ///
  /// [count] 要获取的日志条目数量，默认为100
  static List<LogEntry> getRecentLogs([int count = 100]) {
    if (_logEntries.length <= count) {
      return List.from(_logEntries);
    } else {
      return List.from(_logEntries.sublist(0, count));
    }
  }
  
  /// 记录调试级别日志
  ///
  /// [message] 日志消息
  /// [tag] 日志标签，用于标识日志来源
  static void logDebug(String message, [String? tag]) {
    _instance._log(LogLevel.debug, message, tag);
  }
  
  /// 记录信息级别日志
  ///
  /// [message] 日志消息
  /// [tag] 日志标签，用于标识日志来源
  static void logInfo(String message, [String? tag]) {
    _instance._log(LogLevel.info, message, tag);
  }
  
  /// 记录警告级别日志
  ///
  /// [message] 日志消息
  /// [tag] 日志标签，用于标识日志来源
  static void logWarning(String message, [String? tag]) {
    _instance._log(LogLevel.warning, message, tag);
  }
  
  /// 记录错误级别日志
  ///
  /// [message] 日志消息
  /// [tag] 日志标签，用于标识日志来源
  static void logError(String message, [String? tag]) {
    _instance._log(LogLevel.error, message, tag);
  }
  
  /// 记录严重错误级别日志
  ///
  /// [message] 日志消息
  /// [tag] 日志标签，用于标识日志来源
  static void logCritical(String message, [String? tag]) {
    _instance._log(LogLevel.critical, message, tag);
  }
  
  /// 记录致命错误级别日志
  ///
  /// [message] 日志消息
  /// [tag] 日志标签，用于标识日志来源
  static void logFatal(String message, [String? tag]) {
    _instance._log(LogLevel.fatal, message, tag);
  }
  
  /// 内部日志记录方法
  ///
  /// [level] 日志级别
  /// [message] 日志消息
  /// [tag] 日志标签，用于标识日志来源
  void _log(LogLevel level, String message, [String? tag]) {
    if (!_isInitialized) {
      print('LogManager not initialized: $message');
      return;
    }
    
    try {
      // 格式化日志消息
      final now = DateTime.now();
      final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(now);
      final levelStr = level.toString().toUpperCase().split('.').last;
      final tagStr = tag != null ? '[$tag]' : '';
      final logMessage = '[$timestamp] $levelStr $tagStr $message';
      
      // 创建日志条目并添加到内存列表
      final logEntry = LogEntry(
        timestamp: now,
        level: level,
        message: message,
        source: tag ?? 'Unknown',
      );
      _logEntries.insert(0, logEntry); // 插入到列表开头，最新的日志在前
      
      // 限制内存中的日志条目数量
      if (_logEntries.length > 1000) {
        _logEntries = _logEntries.sublist(0, 1000);
      }
      
      // 输出到控制台
      print(logMessage);
      
      // 写入日志文件
      _writeToLogFile(logMessage);
      
      // 检查日志文件大小，如果需要则轮转
      _checkLogRotation();
    } catch (e) {
      print('Failed to write log: $e');
    }
  }
  
  /// 写入日志到文件
  ///
  /// [message] 日志消息
  Future<void> _writeToLogFile(String message) async {
    try {
      await FileUtil.appendToFile(_logFile, message);
    } catch (e) {
      print('Failed to write to log file: $e');
    }
  }
  
  /// 检查日志文件大小，如果需要则轮转
  Future<void> _checkLogRotation() async {
    try {
      if (!await _logFile.exists()) return;
      
      final fileSize = await _logFile.length();
      if (fileSize > _maxLogFileSize) {
        await _rotateLogFiles();
      }
    } catch (e) {
      print('Failed to check log rotation: $e');
    }
  }
  
  /// 轮转日志文件
  Future<void> _rotateLogFiles() async {
    try {
      final fileName = path.basenameWithoutExtension(_logFile.path);
      final fileExtension = path.extension(_logFile.path);
      
      // 删除最旧的日志文件
      final oldestLogFile = File(path.join(
        _logDirectory.path, 
        '${fileName}_${_maxLogFiles - 1}$fileExtension'
      ));
      if (await oldestLogFile.exists()) {
        await oldestLogFile.delete();
      }
      
      // 重命名现有日志文件
      for (int i = _maxLogFiles - 2; i >= 0; i--) {
        final currentFile = i == 0 
          ? _logFile 
          : File(path.join(_logDirectory.path, '${fileName}_$i$fileExtension'));
        
        if (await currentFile.exists()) {
          final newFile = File(path.join(
            _logDirectory.path, 
            '${fileName}_${i + 1}$fileExtension'
          ));
          await currentFile.rename(newFile.path);
        }
      }
    } catch (e) {
      print('Failed to rotate log files: $e');
    }
  }
  
  /// 获取日志文件列表
  ///
  /// 返回当前日志目录中的所有日志文件
  Future<List<File>> getLogFiles() async {
    if (!_isInitialized) return [];
    
    try {
      final files = await _logDirectory.list().where(
        (entity) => entity is File && entity.path.endsWith('.log')
      ).cast<File>().toList();
      
      // 按修改时间排序，最新的在前
      files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
      
      return files;
    } catch (e) {
      print('Failed to get log files: $e');
      return [];
    }
  }
  
  /// 清理旧日志文件
  ///
  /// [daysToKeep] 保留的天数，默认为30天
  Future<void> cleanOldLogs({int daysToKeep = 30}) async {
    if (!_isInitialized) return;
    
    try {
      final files = await getLogFiles();
      final cutoffDate = DateTime.now().subtract(Duration(days: daysToKeep));
      
      for (final file in files) {
        final modified = await file.lastModified();
        if (modified.isBefore(cutoffDate)) {
          await file.delete();
          print('Deleted old log file: ${file.path}');
        }
      }
    } catch (e) {
      print('Failed to clean old logs: $e');
    }
  }
  
  /// 清空所有日志
  ///
  /// 删除所有日志文件
  Future<void> clearAllLogsInstance() async {
    if (!_isInitialized) return;
    
    try {
      final files = await getLogFiles();
      for (final file in files) {
        await file.delete();
        print('Deleted log file: ${file.path}');
      }
      
      // 清空内存中的日志条目
      _logEntries.clear();
    } catch (e) {
      print('Failed to clear all logs: $e');
    }
  }
  
  /// 静态方法：清空所有日志
  static Future<void> clearAllLogs() async {
    await _instance.clearAllLogsInstance();
  }
}