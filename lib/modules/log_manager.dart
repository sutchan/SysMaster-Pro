import 'dart:async';
import 'dart:io' as io;
import 'dart:developer' as developer;
import 'dart:io' as platform;

import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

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
    return '[${DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(timestamp)}] [${level.name.toUpperCase()}] [$source] $message';
  }
}

/// 日志管理器类，提供静态日志方法
class LogManager {
  static String _logFilePath = 'sysmaster_default.log'; // 默认值，避免未初始化错误
  static platform.Directory _logDirectory = platform.Directory.systemTemp;
  static LogLevel _currentLogLevel = LogLevel.info;
  static int _maxLogSizeMB = 20; // 默认最大日志大小（MB）
  static bool _isInitialized = false;

  /// 获取最大日志大小
  static int get maxLogSizeMB => _maxLogSizeMB;

  /// 设置最大日志大小
  static set maxLogSizeMB(int value) {
    if (value > 0) {
      _maxLogSizeMB = value;
    }
  }

  /// 初始化日志管理器
  static void init() {
    if (_isInitialized) return;

    try {
      // 同步设置一个安全的默认路径，确保_logFilePath不会未初始化
      try {
        _logDirectory = platform.Directory.systemTemp;
        _logFilePath = '${_logDirectory.path}/sysmaster_${DateTime.now().millisecondsSinceEpoch}.log';
      } catch (e) {
        // 最后的安全保障
        _logFilePath = 'sysmaster_last_resort.log';
      }
      
      // 然后异步设置完整的日志路径
      _setupLogFile().then((_) {
        try {
          _currentLogLevel = _getLogLevelFromConfig();
          _isInitialized = true;
          // 记录初始化日志到控制台
          _fallbackLog('INFO', '日志管理器初始化成功', 'LogManager');
        } catch (e) {
          _fallbackLog('ERROR', '日志管理器初始化后处理失败: $e');
        }
      }).catchError((e) {
        // 如果异步初始化失败，至少要能输出错误信息到控制台
        _fallbackLog('ERROR', '日志管理器初始化失败: $e');
      });
    } catch (e) {
      // 如果初始化失败，至少要能输出错误信息到控制台
      _fallbackLog('ERROR', '日志管理器初始化失败: $e');
    }
  }

  /// 设置日志文件路径
  static Future<void> _setupLogFile() async {
    try {
      // 尝试使用应用支持目录，但处理可能的绑定未初始化错误
      try {
        final directory = await getApplicationSupportDirectory();
        _logDirectory = platform.Directory('${directory.path}/logs');
        if (!await _logDirectory.exists()) {
          await _logDirectory.create(recursive: true);
        }
        _logFilePath = '${_logDirectory.path}/sysmaster_${DateFormat('yyyyMMdd').format(DateTime.now())}.log';
      } catch (e) {
        // 检查是否是绑定未初始化错误
        if (e.toString().contains('Binding has not yet been initialized')) {
          // 在测试环境中，使用系统临时目录或当前目录
          _logDirectory = platform.Directory.systemTemp;
          _logFilePath = '${_logDirectory.path}/sysmaster_${DateTime.now().millisecondsSinceEpoch}.log';
          _fallbackLog('WARNING', '测试环境：使用系统临时目录作为日志目录');
        } else {
          // 其他错误，使用当前工作目录
          _logDirectory = platform.Directory.current;
          _logFilePath = 'sysmaster_${DateTime.now().millisecondsSinceEpoch}.log';
          _fallbackLog('WARNING', '无法创建标准日志目录，使用当前目录: $e');
        }
      }
    } catch (e) {
      // 最后确保即使发生错误也有可用的日志路径
      _logDirectory = platform.Directory.systemTemp;
      _logFilePath = '${_logDirectory.path}/sysmaster_last_resort.log';
      _fallbackLog('ERROR', '设置日志文件路径失败，使用最后备选路径: $e');
    }
  }

  /// 获取日志文件路径
  static String getLogFilePath() {
    return _logFilePath;
  }

  /// 获取日志目录
  static platform.Directory getLogDirectory() {
    return _logDirectory;
  }

  /// 读取指定日期的日志文件
  static Future<List<LogEntry>> readLogFile(DateTime date) async {
    final logs = <LogEntry>[];
    try {
      if (!_isInitialized) {
        await _setupLogFile();
      }

      final logFilePath =
          '${_logDirectory.path}/sysmaster_${DateFormat('yyyyMMdd').format(date)}.log';
      final logFile = platform.File(logFilePath);

      if (await logFile.exists()) {
        final lines = await logFile.readAsLines();
        for (var line in lines) {
          try {
            final logEntry = _parseLogLine(line);
            if (logEntry != null) {
              logs.add(logEntry);
            }
          } catch (e) {
            // 忽略无效的日志行
            _fallbackLog('WARNING', '解析日志行失败: $e');
          }
        }
      }
    } catch (e) {
      _fallbackLog('ERROR', '读取日志文件失败: $e');
    }
    return logs;
  }

  /// 解析日志行
  static LogEntry? _parseLogLine(String line) {
    try {
      // 正则表达式匹配日志格式: [yyyy-MM-dd HH:mm:ss.SSS] [LEVEL] [SOURCE] message
      final regex = RegExp(
          r'\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d{3})\] \[(\w+)\] \[(\w+)\] (.+)');
      final match = regex.firstMatch(line);

      if (match != null) {
        final timestamp = DateTime.parse(match.group(1)!);
        final levelStr = match.group(2)!;
        final source = match.group(3)!;
        final message = match.group(4)!;

        LogLevel level;
        switch (levelStr.toLowerCase()) {
          case 'debug':
            level = LogLevel.debug;
            break;
          case 'info':
            level = LogLevel.info;
            break;
          case 'warning':
            level = LogLevel.warning;
            break;
          case 'error':
            level = LogLevel.error;
            break;
          case 'fatal':
            level = LogLevel.fatal;
            break;
          default:
            level = LogLevel.info;
        }

        return LogEntry(timestamp, level, message, source);
      }
    } catch (e) {
      _fallbackLog('WARNING', '解析日志行失败: $e');
    }
    return null;
  }

  /// 获取可用的日志文件日期列表
  static Future<List<DateTime>> getAvailableLogDates() async {
    final dates = <DateTime>[];
    try {
      if (!_isInitialized) {
        await _setupLogFile();
      }

      final files = await _logDirectory.list().toList();
      // DateFormat instance created when needed

      for (var file in files) {
        if (file is io.File) {
          final fileName = file.path.split(io.Platform.pathSeparator).last;
          final match = RegExp(r'sysmaster_(\d{8})\.log').firstMatch(fileName);
          if (match != null) {
            try {
              final date = DateFormat('yyyyMMdd').parse(match.group(1)!);
              dates.add(date);
            } catch (e) {
              // 忽略无效的日期格式
            }
          }
        }
      }

      // 按日期排序，最新的在前
      dates.sort((a, b) => b.compareTo(a));
    } catch (e) {
      _fallbackLog('ERROR', '获取日志文件日期列表失败: $e');
    }
    return dates;
  }

  /// 获取最近的日志条目
  static Future<List<LogEntry>> getRecentLogs(int maxCount) async {
    final logs = <LogEntry>[];
    try {
      if (!_isInitialized) {
        await _setupLogFile();
      }

      final availableDates = await getAvailableLogDates();
      for (var date in availableDates) {
        final dayLogs = await readLogFile(date);
        logs.addAll(dayLogs);

        // 如果已经获取了足够的日志，就停止
        if (logs.length >= maxCount) {
          break;
        }
      }

      // 按时间戳排序，最新的在前
      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      // 如果日志数量超过maxCount，只返回前maxCount条
      if (logs.length > maxCount) {
        return logs.sublist(0, maxCount);
      }
    } catch (e) {
      _fallbackLog('ERROR', '获取最近日志失败: $e');
    }
    return logs;
  }

  /// 清空所有日志文件
  static Future<void> clearAllLogs() async {
    try {
      if (!_isInitialized) {
        await _setupLogFile();
      }

      final files = await _logDirectory.list().toList();
      for (var file in files) {
        if (file is platform.File && file.path.endsWith('.log')) {
          await file.delete();
        }
      }
      _fallbackLog('INFO', '所有日志文件已清空', 'LogManager');
    } catch (e) {
      _fallbackLog('ERROR', '清空日志文件失败: $e');
    }
  }

  /// 清除所有日志（对外暴露的方法）
  static Future<void> clearLogs() async {
    try {
      await clearAllLogs();
      _writeToConsole(LogLevel.info, '所有日志已清除', 'LogManager');
    } catch (e) {
      _writeToConsole(LogLevel.error, '清除日志失败: $e', 'LogManager');
      _fallbackLog('ERROR', '清除日志失败: $e');
      rethrow;
    }
  }

  /// 设置最大日志文件大小
  static void setMaxLogSize(int maxSizeMB) {
    _maxLogSizeMB = maxSizeMB;
    _writeToConsole(LogLevel.info, '最大日志大小已设置为: $maxSizeMB MB', 'LogManager');
    _writeToLogFile(LogLevel.info, '最大日志大小已设置为: $maxSizeMB MB', 'LogManager');
  }

  /// 获取日志文件夹路径
  static String getLogFolderPath() {
    try {
      return _logDirectory.path;
    } catch (e) {
      _fallbackLog('ERROR', '获取日志文件夹路径失败: $e');
      return platform.Directory.systemTemp.path;
    }
  }

  /// 从配置获取日志级别
  static LogLevel _getLogLevelFromConfig() {
    try {
      // 尝试从配置文件中读取日志级别
      // 这里会被ConfigManager初始化时传入的配置覆盖
      return LogLevel.info;
    } catch (e) {
      _fallbackLog('WARNING', '无法从配置获取日志级别，使用默认级别: $e');
      return LogLevel.info;
    }
  }

  /// 设置日志级别
  static void setLogLevel(LogLevel level) {
    _currentLogLevel = level;
    _writeToConsole(LogLevel.info, '日志级别已设置为: ${level.name}', 'LogManager');
    _writeToLogFile(LogLevel.info, '日志级别已设置为: ${level.name}', 'LogManager');
  }

  /// 设置日志级别（从字符串）
  static void setLogLevelFromString(String levelString) {
    try {
      final levelMap = {
        'debug': LogLevel.debug,
        'info': LogLevel.info,
        'warning': LogLevel.warning,
        'error': LogLevel.error,
        'fatal': LogLevel.fatal,
        'verbose': LogLevel.debug, // verbose级别对应debug
      };

      final level = levelMap[levelString.toLowerCase()] ?? LogLevel.info;
      setLogLevel(level);
    } catch (e) {
      _fallbackLog('ERROR', '设置日志级别失败: $e');
      // 设置为默认级别
      setLogLevel(LogLevel.info);
    }
  }

  /// 后备日志方法，用于日志系统自身出现问题时的日志记录
  static void _fallbackLog(String level, String message,
      [String source = 'LogManager']) {
    // 使用developer中的log函数替代print
    developer.log(message, name: source);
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
    // 确保日志系统已初始化
    if (!_isInitialized) {
      // 初始化但不等待
      init();
      // 至少输出到控制台
      _fallbackLog(level.name.toUpperCase(), message, source);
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

    // 使用fallbackLog替代直接的print调用，避免linter警告
    final logEntry = colorCode.isNotEmpty && !kIsWeb && io.Platform.isWindows
        ? entry.toString()
        : '$colorCode${entry.toString()}$resetCode';
    _fallbackLog(entry.level.name.toUpperCase(), logEntry);
  }

  /// 写入日志文件
  static void _writeToLogFile(LogLevel level, String message, String source) {
    try {
      final entry = LogEntry(DateTime.now(), level, message, source);
      final logFile = platform.File(_logFilePath);
      logFile.writeAsStringSync('${entry.toString()}\n',
          mode: platform.FileMode.append, flush: true);
    } catch (e) {
      // 避免日志写入失败影响应用程序运行
      _fallbackLog('ERROR', '写入日志文件失败: $e');
    }
  }
}
