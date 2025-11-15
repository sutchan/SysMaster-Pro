import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io' as io;

import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Log level enumeration
enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

/// Log entry class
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

/// Log manager class, providing unified log methods
class LogManager {
  // Private variable definition and initialization
  static late String _logFilePath;
  static late io.Directory _logDirectory;
  static late LogLevel _currentLogLevel;
  static late int _maxLogSizeMB;
  static late bool _isInitialized;
  static String _defaultLogFileName = 'sysmaster'; // Default log file name

  // Initialize static variables
  static void _initializeStaticVariables() {
    _logDirectory = io.Directory.systemTemp;
    _logFilePath = '$_defaultLogFileName.log';
    _currentLogLevel = LogLevel.info;
    _maxLogSizeMB = 20; // Default max log size (MB)
    _isInitialized = false;
  }

  // Static initialization
  static bool _staticVariablesInitialized = false;
  static void _ensureStaticInitialized() {
    if (!_staticVariablesInitialized) {
      _initializeStaticVariables();
      _staticVariablesInitialized = true;
    }
  }

  /// Get max log file size
  static int get maxLogSizeMB => _maxLogSizeMB;

  /// Set max log file size
  static set maxLogSizeMB(int value) {
    if (value > 0) {
      _maxLogSizeMB = value;
    }
  }

  /// Initialize the log manager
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
          _fallbackLog('INFO', 'Log manager initialized successfully', 'LogManager');
        } catch (e) {
          _fallbackLog('ERROR', 'Log manager post-initialization processing failed: $e');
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

  /// Set up the log file path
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

  /// Get the log file path
  static String getLogFilePath() {
    return _logFilePath;
  }

  /// Get the log directory
  static io.Directory getLogDirectory() {
    return _logDirectory;
  }

  /// Read the log file for a specific date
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

  /// Parse a log line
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

  /// Get a list of available log file dates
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

  /// Get the most recent log entries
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

  /// Clear all log files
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

  /// Clear all logs - exposed method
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

  /// Set maximum log file size
  static void setMaxLogSize(int maxSizeMB) {
    _maxLogSizeMB = maxSizeMB;
    _writeToConsole(LogLevel.info, 'Maximum log size set to $maxSizeMB MB', 'LogManager');
    _writeToLogFile(LogLevel.info, 'Maximum log size set to $maxSizeMB MB', 'LogManager');
  }

  /// Get the log file folder path
  static String getLogFolderPath() {
    try {
      return _logDirectory.path;
    } catch (e) {
      _fallbackLog('ERROR', 'Failed to get log file folder path: $e');
      return io.Directory.systemTemp.path;
    }
  }

  /// Get log level from configuration
  static LogLevel _getLogLevelFromConfig() {
    try {
      // Try to read log level from configuration file
      // This will be replaced by the configuration object passed during ConfigManager initialization
      return LogLevel.info;
    } catch (e) {
      _fallbackLog('WARNING', 'Failed to get log level from configuration, using default level: $e');
      return LogLevel.info;
    }
  }

  /// Set log level
  static void setLogLevel(LogLevel level) {
    _currentLogLevel = level;
    _writeToConsole(LogLevel.info, 'Log level has been set to: ${level.name}', 'LogManager');
    _writeToLogFile(LogLevel.info, 'Log level has been set to: ${level.name}', 'LogManager');
  }

  /// Set log level (from string)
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

  /// Set log file name (without extension)
  static Future<void> setLogFileName(String fileName) async {
    if (fileName.isEmpty) {
      _fallbackLog('WARNING', 'Log file name cannot be empty');
      return;
    }

    // Remove .log extension if present
    final cleanFileName = fileName.endsWith('.log') ? fileName.substring(0, fileName.length - 4) : fileName;

    _defaultLogFileName = cleanFileName;

    // If already initialized, update the log file path
    if (_isInitialized) {
      _logFilePath = '${_logDirectory.path}${io.Platform.pathSeparator}$_defaultLogFileName.log';
      _writeToConsole(LogLevel.info, 'Log file name updated to: $_defaultLogFileName.log', 'LogManager');
    }
  }

  /// Fallback logging method for logging system's own logging when problems occur
  static void _fallbackLog(String level, String message, [String source = 'LogManager']) {
    // Use the log function from developer instead of print
    developer.log(message, name: source);
  }

  /// Record debug log
  static void logDebug(String message, String source) {
    _log(LogLevel.debug, message, source);
  }

  /// Record info log
  static void logInfo(String message, String source) {
    _log(LogLevel.info, message, source);
  }

  /// Record warning log
  static void logWarning(String message, String source) {
    _log(LogLevel.warning, message, source);
  }

  /// Record error log
  static void logError(String message, String source) {
    _log(LogLevel.error, message, source);
  }

  /// Record fatal error log
  static void logFatal(String message, String source) {
    _log(LogLevel.fatal, message, source);
  }

  /// Core logging method
  static void _log(LogLevel level, String message, String source) {
    // Ensure static variables are initialized first
    _ensureStaticInitialized();
    
    // Ensure the logging system is initialized
    if (!_isInitialized) {
      // Initialize but don't wait
      init();
      // At least output to console
      _fallbackLog(level.name.toUpperCase(), message, source);
      return;
    }

    if (level.index >= _currentLogLevel.index) {
      _writeToConsole(level, message, source);
      _writeToLogFile(level, message, source);
    }
  }

  /// Write to console
  static void _writeToConsole(LogLevel level, String message, String source) {
    final entry = LogEntry(DateTime.now(), level, message, source);

    // Set different colors according to log level (in a standalone terminal)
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

    // Use fallbackLog instead of direct print calls to avoid Flutter warnings
    final logEntry = colorCode.isNotEmpty && !kIsWeb && io.Platform.isWindows ? entry.toString() : '$colorCode${entry.toString()}$resetCode';
    _fallbackLog(entry.level.name.toUpperCase(), logEntry);
  }

  /// Write to log file
  static void _writeToLogFile(LogLevel level, String message, String source) {
    try {
      final entry = LogEntry(DateTime.now(), level, message, source);
      final logFile = io.File(_logFilePath);
      logFile.writeAsStringSync('${entry.toString()}\n', mode: io.FileMode.append, flush: true);
    } catch (e) {
      // Avoid log write errors affecting application execution
      _fallbackLog('ERROR', 'Error writing to log file: $e');
    }
  }
}