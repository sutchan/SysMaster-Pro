/// 文件名: logManager.dart
/// 版本: 1.0.5
/// 更新日期: 2025-06-17
/// 描述: 日志管理模块，提供统一的日志记录、存储和管理功能
import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io' as io;

import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';


/// 日志级别枚举，定义了不同严重程度的日志信息
///
/// 这些级别用于对日志消息进行分类，以便于过滤、分析和处理
enum LogLevel {
  /// 调试级别：用于详细的内部诊断信息，通常只在开发环境中启用
  debug,

  /// 信息级别：用于记录应用程序的正常运行事件，提供一般性的操作信息
  info,

  /// 警告级别：表示可能存在问题或非预期情况，但应用程序仍能继续运行
  warning,

  /// 错误级别：表示发生了错误，可能影响应用程序的某个功能，但通常不会导致应用程序崩溃
  error,

  /// 致命级别：表示发生了严重错误，应用程序可能无法继续运行或即将崩溃
  fatal,
}

/// `LogEntry` 类表示一条独立的日志记录
///
/// 每条日志记录包含时间戳、日志级别、日志消息内容以及日志来源
class LogEntry {
  /// 日志记录的时间戳，表示日志事件发生的确切时间
  final DateTime timestamp;

  /// 日志级别，表示日志的严重程度（如调试、信息、警告、错误、致命）
  final LogLevel level;

  /// 日志消息的具体内容
  final String message;

  /// 日志的来源，通常是记录该日志的类或模块的名称
  final String source;

  /// 构造函数，用于创建一个新的`LogEntry` 实例
  ///
  /// [timestamp] 日志事件发生的时间
  /// [level] 日志的严重程度
  /// [message] 日志的具体消息内容
  /// [source] 记录该日志的来源
  LogEntry(this.timestamp, this.level, this.message, this.source);

  /// 将`LogEntry` 对象转换为格式化的字符串表示
  ///
  /// 格式为：`[yyyy-MM-dd HH:mm:ss.SSS] [LEVEL] [SOURCE] message`
  @override
  String toString() {
    return '[${DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(timestamp)}] [${level.name.toUpperCase()}] [$source] $message';
  }
}

/// `LogManager` 类提供统一的日志管理方法，用于在应用程序中记录、存储和管理日志
///
/// 它支持不同级别的日志记录（调试、信息、警告、错误、致命），并能将日志写入文件
/// `LogManager` 负责日志文件的初始化、路径设置、大小管理以及日志内容的读取和解析
/// 该类设计为单例模式，确保整个应用程序共享同一个日志管理实例
class LogManager {
  // 单例模式实现
  static final LogManager _instance = LogManager._internal();

  // 获取LogManager实例的getter
  static LogManager get instance => _instance;

  // 私有构造函数
  LogManager._internal();

  // Private variable definition and initialization
  static late String _logFilePath;
  static late io.Directory _logDirectory;
  static late LogLevel _currentLogLevel;
  static late int _maxLogSizeMB;
  static late bool _isInitialized;
  static String _defaultLogFileName = 'sysmaster'; // Default log file name

  // Initialize static variables
  /// 初始化`LogManager` 类的静态变量
  ///
  /// 此方法设置日志目录为系统临时目录，初始化日志文件路径
  /// 设置默认日志级别为`info`，最大日志文件大小为 20MB
  /// 并将 `_isInitialized` 标志设置为`false`
  static void _initializeStaticVariables() {
    _logDirectory = io.Directory.systemTemp;
    _logFilePath = '$_defaultLogFileName.log';
    _currentLogLevel = LogLevel.info;
    _maxLogSizeMB = 20; // Default max log size (MB)
    _isInitialized = false;
  }

  // Static initialization
  static bool _staticVariablesInitialized = false;

  /// 确保静态变量已初始化
  ///
  /// 如果 `_staticVariablesInitialized` 为`false`，则调用 `_initializeStaticVariables()`
  /// 进行初始化，并设置`_staticVariablesInitialized` 为`true`，确保只初始化一次
  static void _ensureStaticInitialized() {
    if (!_staticVariablesInitialized) {
      _initializeStaticVariables();
      _staticVariablesInitialized = true;
    }
  }

  /// 获取当前日志文件的最大大小（MB）
  static int get maxLogSizeMB => _maxLogSizeMB;

  /// 设置日志文件的最大大小（MB）
  ///
  /// [value] 必须是大于0 的整数。如果传入的值不合法，则忽略
  static set maxLogSizeMB(int value) {
    if (value > 0) {
      _maxLogSizeMB = value;
    }
  }

  /// 初始化日志管理器
  ///
  /// 此方法确保静态变量已初始化，并尝试设置日志文件路径和日志级别
  /// 如果日志管理器已经初始化，则直接返回
  /// 初始化过程中会处理可能发生的错误，并记录到控制台
  static void init() {
    _ensureStaticInitialized();
    if (_isInitialized) return;

    try {
      // At the same time set a secure default path to ensure logFilePath is not uninitialized error
      try {
        _logDirectory = io.Directory.systemTemp;
        _logFilePath = '${_logDirectory.path}/$_defaultLogFileName.log';
      } catch (e) {
        // Last resort safety
        _logFilePath = '$_defaultLogFileName-last_resort.log';
      }

      // Then asynchronously set up the complete log path
      _setupLogFile().then((_) {
        try {
          _currentLogLevel = _getLogLevelFromConfig();
          _isInitialized = true;
          // Record initialization log to console
          _fallbackLog(
              'INFO', 'Log manager initialized successfully', 'LogManager');
        } catch (e) {
          _fallbackLog(
              'ERROR', 'Log manager post-initialization processing failed: $e');
        }
      }).catchError((e) {
        // If asynchronous initialization fails, at least be able to output error messages to the console
        _fallbackLog('ERROR', 'Log manager initialization error: $e');
      });
    } catch (e) {
      // If initialization fails, at least be able to output error messages to the console
      _fallbackLog('ERROR', 'Log manager initialization error: $e');
    }
  }

  /// 异步设置日志文件路径
  ///
  /// 尝试使用应用程序支持目录作为日志目录。如果遇到绑定未初始化或插件缺失等错误（常见于测试环境）
  /// 则会回退到使用系统临时目录或当前工作目录。最终确保即使发生错误，
  /// 也有一个可用的日志路径
  static Future<void> _setupLogFile() async {
    try {
      // Try to use application support directory, but handle possible binding uninitialized errors
      try {
        final directory = await getApplicationSupportDirectory();
        _logDirectory = io.Directory('${directory.path}/logs');
        if (!await _logDirectory.exists()) {
          await _logDirectory.create(recursive: true);
        }
        _logFilePath = '${_logDirectory.path}/$_defaultLogFileName-${DateFormat('yyyyMMdd').format(DateTime.now())}.log';
      } catch (e) {
        // Check if it's a binding or plugin issue (common in test environments)
        if (e.toString().contains('Binding has not yet been initialized') ||
            e.toString().contains('MissingPluginException')) {
          // In a test environment, use system temporary directory
          _logDirectory = io.Directory.systemTemp;
          _logFilePath = '${_logDirectory.path}/$_defaultLogFileName-test-${DateTime.now().millisecondsSinceEpoch}.log';
          _fallbackLog('WARNING', 'Test environment detected: Using system temporary directory as log directory');
        } else {
          // Other errors, use current working directory
          _logDirectory = io.Directory.current;
          _logFilePath = '$_defaultLogFileName-${DateTime.now().millisecondsSinceEpoch}.log';
          _fallbackLog('WARNING', 'Failed to create standard log directory, using current directory: $e');
        }
      }
    } catch (e) {
      // Finally ensure that there is an available log path even if an error occurs
      _logDirectory = io.Directory.systemTemp;
      _logFilePath = '${_logDirectory.path}/$_defaultLogFileName-last_resort.log';
      _fallbackLog('ERROR', 'Error setting log file path, using last resort path: $e');
    }
  }

  /// 获取当前日志文件的完整路径
  ///
  /// 返回值：日志文件的绝对路径字符串
  static String getLogFilePath() {
    return _logFilePath;
  }

  /// 获取当前日志文件所在的目录
  ///
  /// 返回值：一个`io.Directory` 对象，表示日志文件所在的目录
  static io.Directory getLogDirectory() {
    return _logDirectory;
  }

  /// 读取指定日期的日志文件内容
  ///
  /// [date] 需要读取日志的日期
  /// 返回值：一个包含`LogEntry` 对象的列表，表示该日期的所有日志记录
  static Future<List<LogEntry>> readLogFile(DateTime date) async {
    final logs = <LogEntry>[];
    try {
      if (!_isInitialized) {
        await _setupLogFile();
      }

      final logFilePath = '${_logDirectory.path}/$_defaultLogFileName-${DateFormat('yyyyMMdd').format(date)}.log';
      final logFile = io.File(logFilePath);

      if (await logFile.exists()) {
        final lines = await logFile.readAsLines();
        for (var line in lines) {
          try {
            final logEntry = _parseLogLine(line);
            if (logEntry != null) {
              logs.add(logEntry);
            }
          } catch (e) {
            // Skip invalid log lines
            _fallbackLog('WARNING', 'Failed to parse log line: $e');
          }
        }
      }
    } catch (e) {
      _fallbackLog('ERROR', 'Error reading log file: $e');
    }
    return logs;
  }

  /// 解析单行日志字符串，并将其转换为 `LogEntry` 对象
  ///
  /// [line] 待解析的日志字符串
  /// 返回值：如果解析成功，返回`LogEntry` 对象；否则返回`null`
  static LogEntry? _parseLogLine(String line) {
    try {
      // Standard expression matching log format: [yyyy-MM-dd HH:mm:ss.SSS] [LEVEL] [SOURCE] message
      final regex = RegExp(r'\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d{3})\] \[(\w+)\] \[(\w+)\] (.+)');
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
      _fallbackLog('WARNING', 'Failed to parse log line: $e');
    }
    return null;
  }

  /// 获取可用日志文件的日期列表
  ///
  /// 此方法会扫描日志目录，查找符合命名规范的日志文件，并提取其中的日期信息
  /// 返回的日期列表按最新日期优先排序
  ///
  /// 返回值：一个包含`DateTime` 对象的列表，表示所有可用日志文件的日期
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
          final match = RegExp('$_defaultLogFileName-(\\d{8})\\.log').firstMatch(fileName);
          if (match != null) {
            try {
              final date = DateFormat('yyyyMMdd').parse(match.group(1)!);
              dates.add(date);
            } catch (e) {
              // Ignore invalid date formats
            }
          }
        }
      }

      // Sort by date, newest first
      dates.sort((a, b) => b.compareTo(a));
    } catch (e) {
      _fallbackLog('ERROR', 'Error getting list of log file dates: $e');
    }
    return dates;
  }

  /// 获取最新的日志条目
  ///
  /// 此方法会从最新的日志文件中读取指定数量的日志条目
  /// 它会遍历可用日志日期，并从每个日期的日志文件中读取内容，直到达到 `maxCount`
  /// 返回的日志条目按时间戳从最新到最旧排序
  ///
  /// [maxCount] 要获取的最大日志条目数量
  /// 返回值：一个包含`LogEntry` 对象的列表，表示最新的日志记录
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

        // If we have enough logs, stop
        if (logs.length >= maxCount) {
          break;
        }
      }

      // Sort by timestamp, newest first
      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      // If log count exceeds maxCount, only return the first maxCount entries
      if (logs.length > maxCount) {
        return logs.sublist(0, maxCount);
      }
    } catch (e) {
      _fallbackLog('ERROR', 'Failed to get recent logs: $e');
    }
    return logs;
  }

  /// 清除所有日志文件
  ///
  /// 此方法会删除日志目录下所有符合命名规范的日志文件
  /// 在执行此操作之前，会确保日志管理器已初始化
  ///
  /// 返回值：一个`Future<void>`，表示操作完成
  static Future<void> clearAllLogs() async {
    try {
      if (!_isInitialized) {
        await _setupLogFile();
      }

      final files = await _logDirectory.list().toList();
      for (var file in files) {
        if (file is io.File && file.path.endsWith('.log')) {
          await file.delete();
        }
      }
      _fallbackLog('INFO', 'All log files have been cleared', 'LogManager');
    } catch (e) {
      _fallbackLog('ERROR', 'Error clearing log files: $e');
    }
  }

  /// 清除所有日志文件，这是一个暴露给外部调用的方法
  ///
  /// 此方法会调用内部的`clearAllLogs` 方法来执行实际的日志文件删除操作
  /// 并在操作完成后，将结果输出到控制台
  /// 如果在清理过程中发生错误，错误信息也会被记录并重新抛出
  ///
  /// 返回值：一个`Future<void>`，表示操作完成
  static Future<void> clearLogs() async {
    try {
      await clearAllLogs();
      _writeToConsole(LogLevel.info, 'All logs have been cleared', 'LogManager');
    } catch (e) {
      _writeToConsole(LogLevel.error, 'Error clearing logs: $e', 'LogManager');
      _fallbackLog('ERROR', 'Error clearing logs: $e');
      rethrow;
    }
  }

  /// 设置日志文件的最大大小
  ///
  /// [maxSizeMB] 日志文件的最大大小，单位为MB
  static void setMaxLogSize(int maxSizeMB) {
    _maxLogSizeMB = maxSizeMB;
    _writeToConsole(
        LogLevel.info, 'Maximum log size set to $maxSizeMB MB', 'LogManager');
    _writeToLogFile(
        LogLevel.info, 'Maximum log size set to $maxSizeMB MB', 'LogManager');
  }

  /// 获取日志文件存储的文件夹路径
  ///
  /// 返回值：日志文件所在目录的绝对路径字符串
  static String getLogFolderPath() {
    try {
      return _logDirectory.path;
    } catch (e) {
      _fallbackLog('ERROR', 'Failed to get log file folder path: $e');
      return io.Directory.systemTemp.path;
    }
  }

  /// 从配置中获取日志级别
  ///
  /// 此方法尝试从应用程序配置中读取日志级别设置。如果配置中未指定或读取失败
  /// 则会回退到默认的 `LogLevel.info`
  ///
  /// 返回值：一个`LogLevel` 枚举值，表示当前的日志级别
  static LogLevel _getLogLevelFromConfig() {
    try {
      // Try to read log level from configuration file
      // This will be replaced by the configuration object passed during ConfigManager initialization
      return LogLevel.info;
    } catch (e) {
      _fallbackLog('WARNING',
          'Failed to get log level from configuration, using default level: $e');
      return LogLevel.info;
    }
  }

  /// 设置当前的日志级别
  ///
  /// 只有当日志的级别大于或等于当前设置的日志级别时，日志才会被记录
  ///
  /// [level] 要设置的 `LogLevel` 枚举值
  static void setLogLevel(LogLevel level) {
    _currentLogLevel = level;
    _writeToConsole(LogLevel.info, 'Log level has been set to: ${level.name}',
        'LogManager');
    _writeToLogFile(LogLevel.info, 'Log level has been set to: ${level.name}',
        'LogManager');
  }

  /// 从字符串设置日志级别
  ///
  /// 此方法允许通过字符串名称（如'debug', 'info'）来设置日志级别
  /// 它会解析传入的字符串，并将其映射到对应的 `LogLevel` 枚举值
  /// 如果字符串无法识别，则默认为 `LogLevel.info`
  ///
  /// [levelString] 表示日志级别的字符串
  static void setLogLevelFromString(String levelString) {
    try {
      final levelMap = {
        'debug': LogLevel.debug,
        'info': LogLevel.info,
        'warning': LogLevel.warning,
        'error': LogLevel.error,
        'fatal': LogLevel.fatal,
        'verbose': LogLevel.debug, // verbose level corresponds to debug
      };

      final level = levelMap[levelString.toLowerCase()] ?? LogLevel.info;
      setLogLevel(level);
    } catch (e) {
      _fallbackLog('ERROR', 'Error setting log level: $e');
      // Set to default level
      setLogLevel(LogLevel.info);
    }
  }

  /// 设置日志文件名（不带扩展名）
  ///
  /// 此方法允许动态更改日志文件的基础名称。如果日志管理器已初始化
  /// 则会更新日志文件的完整路径
  ///
  /// [fileName] 新的日志文件基础名称，不应包含`.log` 扩展名
  static Future<void> setLogFileName(String fileName) async {
    if (fileName.isEmpty) {
      _fallbackLog('WARNING', 'Log file name cannot be empty');
      return;
    }

    // Remove .log extension if present
    final cleanFileName = fileName.endsWith('.log')
        ? fileName.substring(0, fileName.length - 4)
        : fileName;

    _defaultLogFileName = cleanFileName;

    // If already initialized, update the log file path
    if (_isInitialized) {
      _logFilePath = '${_logDirectory.path}${io.Platform.pathSeparator}$_defaultLogFileName-${DateFormat('yyyyMMdd').format(DateTime.now())}.log';
      _writeToConsole(
          LogLevel.info,
          'Log file name updated to: $_defaultLogFileName-${DateFormat('yyyyMMdd').format(DateTime.now())}.log',
          'LogManager');
    }
  }

  /// 备用日志记录方法，用于在日志系统自身出现问题时进行日志记录
  ///
  /// 当正常的日志记录机制不可用或出现错误时，此方法提供一个回退机制
  /// 确保关键的错误信息仍能被输出到控制台（通过 `developer.log`）
  ///
  /// [level] 日志级别字符串（例如 'INFO', 'ERROR'）
  /// [message] 日志消息内容
  /// [source] 日志来源，默认为 'LogManager'
  static void _fallbackLog(String level, String message,
      [String source = 'LogManager']) {
    // Use the log function from developer instead of print
    developer.log(message, name: source);
  }

  /// 记录调试级别的日志
  ///
  /// [message] 日志消息内容
  /// [source] 日志来源，通常是记录该日志的类或模块的名称
  static void logDebug(String message, String source) {
    _log(LogLevel.debug, message, source);
  }

  /// 实例方法版本 - 记录调试级别的日志
  void debug(String message, String source) {
    _log(LogLevel.debug, message, source);
  }

  /// 根据日志级别、消息和来源，将日志写入控制台和日志文件
  /// 同时处理日志文件大小限制和轮转
  ///
  /// [level] 日志级别
  /// [message] 日志消息内容
  /// [source] 日志来源
  static void _log(LogLevel level, String message, String source) {
    if (!_isInitialized) {
      _fallbackLog('WARNING',
          'LogManager not initialized, logging to console only.', 'LogManager');
      _fallbackLog(level.name.toUpperCase(), message, source);
      return;
    }

    if (level.index < _currentLogLevel.index) {
      return; // Filter logs based on current log level
    }

    _writeToConsole(level, message, source);
    _writeToLogFile(level, message, source);
    _checkLogFileSize();
  }

  /// 将日志写入控制台
  ///
  /// [level] 日志级别
  /// [message] 日志消息内容
  /// [source] 日志来源
  static void _writeToConsole(LogLevel level, String message, String source) {
    // Use the log function from developer instead of print
    developer.log(message, name: source, level: level.index * 1000);
  }

  /// 将日志写入日志文件
  ///
  /// [level] 日志级别
  /// [message] 日志消息内容
  /// [source] 日志来源
  static Future<void> _writeToLogFile(
      LogLevel level, String message, String source) async {
    try {
      final file = io.File(_logFilePath);
      if (!await file.exists()) {
        await file.create(recursive: true);
      }
      final entry = LogEntry(DateTime.now(), level, message, source);
      await file.writeAsString('${entry.toString()}\n',
          mode: io.FileMode.append);
    } catch (e) {
      _fallbackLog('ERROR', 'Failed to write log to file: $e', 'LogManager');
    }
  }

  /// 检查日志文件大小，如果超过限制则进行轮转
  ///
  /// 当日志文件大小超过`_maxLogSizeMB` 时，会将当前日志文件重命名为带有时间戳的备份文件
  /// 并创建一个新的空日志文件
  static Future<void> _checkLogFileSize() async {
    try {
      final file = io.File(_logFilePath);
      if (await file.exists()) {
        final fileSizeMB = await file.length() / (1024 * 1024);
        if (fileSizeMB > _maxLogSizeMB) {
          final newFileName = '${_logDirectory.path}/$_defaultLogFileName-${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.log';
          await file.rename(newFileName);
          _fallbackLog('INFO', 'Log file rotated to $newFileName', 'LogManager');
          // Create a new log file
          await io.File(_logFilePath).create();
        }
      }
    } catch (e) {
      _fallbackLog('ERROR', 'Failed to check or rotate log file: $e', 'LogManager');
    }
  }

  /// 记录信息级别的日志
  ///
  /// [message] 日志消息内容
  /// [source] 日志来源，通常是记录该日志的类或模块的名称
  static void logInfo(String message, String source) {
    _log(LogLevel.info, message, source);
  }

  /// 实例方法版本 - 记录信息级别的日志
  void info(String message, String source) {
    _log(LogLevel.info, message, source);
  }

  /// 记录警告级别的日志
  ///
  /// [message] 日志消息内容
  /// [source] 日志来源，通常是记录该日志的类或模块的名称
  static void logWarning(String message, String source) {
    _log(LogLevel.warning, message, source);
  }

  /// 实例方法版本 - 记录警告级别的日志
  void warning(String message, String source) {
    _log(LogLevel.warning, message, source);
  }

  /// 记录错误级别的日志
  ///
  /// [message] 日志消息内容
  /// [source] 日志来源，通常是记录该日志的类或模块的名称
  static void logError(String message, String source) {
    _log(LogLevel.error, message, source);
  }

  /// 实例方法版本 - 记录错误级别的日志
  void error(String message, String source) {
    _log(LogLevel.error, message, source);
  }

  /// 记录致命错误级别的日志
  ///
  /// [message] 日志消息内容
  /// [source] 日志来源，通常是记录该日志的类或模块的名称
  static void logFatal(String message, String source) {
    _log(LogLevel.fatal, message, source);
  }

  /// 实例方法版本 - 记录致命错误级别的日志
  void fatal(String message, String source) {
    _log(LogLevel.fatal, message, source);
  }

  /// 实例方法版本 - 初始化日志管理器
  void initialize() {
    init();
  }
}