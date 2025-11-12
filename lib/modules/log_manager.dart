import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io' as io;

import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// 鏃ュ織绾у埆鏋氫妇
enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

/// 鏃ュ織鏉＄洰绫?class LogEntry {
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

/// 鏃ュ織绠＄悊鍣ㄧ被锛屾彁渚涚粺涓€鏃ュ織鏂规硶
class LogManager {
  // 绉佹湁鍙橀噺瀹氫箟鍜屽垵濮嬪寲
  static late String _logFilePath;
  static late io.Directory _logDirectory;
  static late LogLevel _currentLogLevel;
  static late int _maxLogSizeMB;
  static late bool _isInitialized;

  // 闈欐€佸垵濮嬪寲鍧?  static {
    // 鍒濆鍖栭粯璁ゅ€?    _logDirectory = io.Directory.systemTemp;
    _logFilePath = 'sysmaster_default.log';
    _currentLogLevel = LogLevel.info;
    _maxLogSizeMB = 20; // 榛樿鏈€澶ф棩蹇楀ぇ灏?MB)
    _isInitialized = false;
  }

  /// 鑾峰彇鏈€澶ф棩蹇楀ぇ灏?  static int get maxLogSizeMB => _maxLogSizeMB;

  /// 璁剧疆鏈€澶ф棩蹇楀ぇ灏?  static set maxLogSizeMB(int value) {
    if (value > 0) {
      _maxLogSizeMB = value;
    }
  }

  /// 鍒濆鍖栨棩蹇楃鐞嗗櫒
  static void init() {
    if (_isInitialized) return;

    try {
      // 鍚屾椂璁剧疆涓€涓畨鍏ㄧ殑榛樿璺緞锛岀‘淇漧ogFilePath涓嶄細鏈垵濮嬪寲閿欒
      try {
        _logDirectory = io.Directory.systemTemp;
        _logFilePath =
            '${_logDirectory.path}/sysmaster_${DateTime.now().millisecondsSinceEpoch}.log';
      } catch (e) {
        // 鏈€鍚庣殑瀹夊叏淇濋殰
        _logFilePath = 'sysmaster_last_resort.log';
      }

      // 鐒跺悗寮傛璁剧疆瀹屾暣鐨勬棩蹇楄矾寰?      _setupLogFile().then((_) {
        try {
          _currentLogLevel = _getLogLevelFromConfig();
          _isInitialized = true;
          // 璁板綍鍒濆鍖栨棩蹇楀埌鎺у埗鍙?          _fallbackLog('INFO', '鏃ュ織绠＄悊鍣ㄥ垵濮嬪寲鎴愬姛', 'LogManager');
        } catch (e) {
          _fallbackLog('ERROR', '鏃ュ織绠＄悊鍣ㄥ垵濮嬪寲鍚庡鐞嗗け璐? $e');
        }
      }).catchError((e) {
        // 濡傛灉寮傛鍒濆鍖栧け璐ワ紝鑷冲皯瑕佽兘杈撳嚭閿欒娑堟伅鍒版帶鍒跺彴
        _fallbackLog('ERROR', '鏃ュ織绠＄悊鍣ㄥ垵濮嬪寲閿欒: $e');
      });
    } catch (e) {
      // 濡傛灉鍒濆鍖栧け璐ワ紝鑷冲皯瑕佽兘杈撳嚭閿欒娑堟伅鍒版帶鍒跺彴
      _fallbackLog('ERROR', '鏃ュ織绠＄悊鍣ㄥ垵濮嬪寲閿欒: $e');
    }
  }

  /// 璁剧疆鏃ュ織鏂囦欢璺緞
  static Future<void> _setupLogFile() async {
    try {
      // 灏濊瘯浣跨敤搴旂敤鏀寔鐩綍锛屼絾澶勭悊鍙兘鐨勭粦瀹氭湭鍒濆鍖栭敊璇?      try {
        final directory = await getApplicationSupportDirectory();
        _logDirectory = io.Directory('${directory.path}/logs');
        if (!await _logDirectory.exists()) {
          await _logDirectory.create(recursive: true);
        }
        _logFilePath =
            '${_logDirectory.path}/sysmaster_${DateFormat('yyyyMMdd').format(DateTime.now())}.log';
      } catch (e) {
        // 妫€娴嬫槸鍚︽槸缁戝畾鏈垵濮嬪寲閿欒
        if (e.toString().contains('Binding has not yet been initialized')) {
          // 鍦ㄦ祴璇曠幆澧冧腑锛屼娇鐢ㄧ郴缁熶复鏃剁洰褰曟垨褰撳墠鐩綍
          _logDirectory = io.Directory.systemTemp;
          _logFilePath =
              '${_logDirectory.path}/sysmaster_${DateTime.now().millisecondsSinceEpoch}.log';
          _fallbackLog('WARNING', '娴嬭瘯鐜锛氫娇鐢ㄧ郴缁熶复鏃剁洰褰曚綔涓烘棩蹇楃洰褰?);
        } else {
          // 鍏朵粬閿欒锛屼娇鐢ㄥ綋鍓嶅伐浣滅洰褰?          _logDirectory = io.Directory.current;
          _logFilePath =
              'sysmaster_${DateTime.now().millisecondsSinceEpoch}.log';
          _fallbackLog('WARNING', '鏃犳硶鍒涘缓鏍囧噯鏃ュ織鐩綍锛屼娇鐢ㄥ綋鍓嶇洰褰? $e');
        }
      }
    } catch (e) {
      // 鏈€鍚庣‘淇濆嵆浣垮彂鐢熼敊璇篃鏈夊彲鐢ㄧ殑鏃ュ織璺緞
      _logDirectory = io.Directory.systemTemp;
      _logFilePath = '${_logDirectory.path}/sysmaster_last_resort.log';
      _fallbackLog('ERROR', '璁剧疆鏃ュ織鏂囦欢璺緞閿欒锛屼娇鐢ㄦ渶鍚庡閫夎矾寰? $e');
    }
  }

  /// 鑾峰彇鏃ュ織鏂囦欢璺緞
  static String getLogFilePath() {
    return _logFilePath;
  }

  /// 鑾峰彇鏃ュ織鐩綍
  static io.Directory getLogDirectory() {
    return _logDirectory;
  }

  /// 璇诲彇鎸囧畾鏃ユ湡鐨勬棩蹇楁枃浠?  static Future<List<LogEntry>> readLogFile(DateTime date) async {
    final logs = <LogEntry>[];
    try {
      if (!_isInitialized) {
        await _setupLogFile();
      }

      final logFilePath =
          '${_logDirectory.path}/sysmaster_${DateFormat('yyyyMMdd').format(date)}.log';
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
            // 璺宠繃鏃犳晥鐨勬棩蹇楄
            _fallbackLog('WARNING', '瑙ｆ瀽鏃ュ織琛屽け璐? $e');
          }
        }
      }
    } catch (e) {
      _fallbackLog('ERROR', '璇诲彇鏃ュ織鏂囦欢閿欒: $e');
    }
    return logs;
  }

  /// 瑙ｆ瀽鏃ュ織琛?  static LogEntry? _parseLogLine(String line) {
    try {
      // 鏍囧噯琛ㄨ揪寮忓尮閰嶆棩蹇楁牸寮?[yyyy-MM-dd HH:mm:ss.SSS] [LEVEL] [SOURCE] message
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
      _fallbackLog('WARNING', '瑙ｆ瀽鏃ュ織琛屽け璐? $e');
    }
    return null;
  }

  /// 鑾峰彇鍙敤鐨勬棩蹇楁枃浠舵棩鏈熷垪琛?  static Future<List<DateTime>> getAvailableLogDates() async {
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
              // 蹇界暐鏃犳晥鐨勬棩鏈熸牸寮?            }
          }
        }
      }

      // 鎸夋棩鏈熸帓搴忥紝鏈€鏂扮殑鍦ㄥ墠
      dates.sort((a, b) => b.compareTo(a));
    } catch (e) {
      _fallbackLog('ERROR', '鑾峰彇鏃ュ織鏂囦欢鏃ユ湡鍒楄〃閿欒: $e');
    }
    return dates;
  }

  /// 鑾峰彇鏈€杩戠殑鏃ュ織鏉＄洰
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

        // 濡傛灉宸茬粡鑾峰彇浜嗚冻澶熺殑鏃ュ織锛屽氨鍋滄
        if (logs.length >= maxCount) {
          break;
        }
      }

      // 鎸夋椂闂存埑鎺掑簭锛屾渶鏂扮殑鍦ㄥ墠
      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      // 濡傛灉鏃ュ織鏁伴噺瓒呰繃maxCount锛屽彧杩斿洖鍓峬axCount鏉?      if (logs.length > maxCount) {
        return logs.sublist(0, maxCount);
      }
    } catch (e) {
      _fallbackLog('ERROR', '鑾峰彇鏈€杩戞棩蹇楀け璐? $e');
    }
    return logs;
  }

  /// 娓呴櫎鎵€鏈夋棩蹇楁枃浠?  static Future<void> clearAllLogs() async {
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
      _fallbackLog('INFO', '鎵€鏈夋棩蹇楁枃浠跺凡娓呴櫎', 'LogManager');
    } catch (e) {
      _fallbackLog('ERROR', '娓呴櫎鏃ュ織鏂囦欢閿欒: $e');
    }
  }

  /// 娓呴櫎鎵€鏈夋棩蹇?- 瀵瑰鏆撮湶鐨勬柟娉?  static Future<void> clearLogs() async {
    try {
      await clearAllLogs();
      _writeToConsole(LogLevel.info, '鎵€鏈夋棩蹇楀凡娓呴櫎', 'LogManager');
    } catch (e) {
      _writeToConsole(LogLevel.error, '娓呴櫎鏃ュ織閿欒: $e', 'LogManager');
      _fallbackLog('ERROR', '娓呴櫎鏃ュ織閿欒: $e');
      rethrow;
    }
  }

  /// 璁剧疆鏈€澶ф棩蹇楁枃浠跺ぇ灏?  static void setMaxLogSize(int maxSizeMB) {
    _maxLogSizeMB = maxSizeMB;
    _writeToConsole(LogLevel.info, '鏈€澶ф棩蹇楀ぇ灏忓凡璁剧疆涓?$maxSizeMB MB', 'LogManager');
    _writeToLogFile(LogLevel.info, '鏈€澶ф棩蹇楀ぇ灏忓凡璁剧疆涓?$maxSizeMB MB', 'LogManager');
  }

  /// 鑾峰彇鏃ュ織鏂囦欢澶硅矾寰?  static String getLogFolderPath() {
    try {
      return _logDirectory.path;
    } catch (e) {
      _fallbackLog('ERROR', '鑾峰彇鏃ュ織鏂囦欢澶硅矾寰勫け璐? $e');
      return io.Directory.systemTemp.path;
    }
  }

  /// 浠庨厤缃幏鍙栨棩蹇楃骇鍒?  static LogLevel _getLogLevelFromConfig() {
    try {
      // 灏濊瘯浠庨厤缃枃浠朵腑璇诲彇鏃ュ織绾у埆
      // 杩欓噷浼氳ConfigManager鍒濆鍖栨椂浼犲叆鐨勯厤缃鐩?      return LogLevel.info;
    } catch (e) {
      _fallbackLog('WARNING', '鏃犳硶浠庨厤缃幏鍙栨棩蹇楃骇鍒紝浣跨敤榛樿绾у埆: $e');
      return LogLevel.info;
    }
  }

  /// 璁剧疆鏃ュ織绾у埆
  static void setLogLevel(LogLevel level) {
    _currentLogLevel = level;
    _writeToConsole(LogLevel.info, '鏃ュ織绾у埆宸茶缃负: ${level.name}', 'LogManager');
    _writeToLogFile(LogLevel.info, '鏃ュ織绾у埆宸茶缃负: ${level.name}', 'LogManager');
  }

  /// 璁剧疆鏃ュ織绾у埆(浠庡瓧绗︿覆)
  static void setLogLevelFromString(String levelString) {
    try {
      final levelMap = {
        'debug': LogLevel.debug,
        'info': LogLevel.info,
        'warning': LogLevel.warning,
        'error': LogLevel.error,
        'fatal': LogLevel.fatal,
        'verbose': LogLevel.debug, // verbose绾у埆瀵瑰簲debug
      };

      final level = levelMap[levelString.toLowerCase()] ?? LogLevel.info;
      setLogLevel(level);
    } catch (e) {
      _fallbackLog('ERROR', '璁剧疆鏃ュ織绾у埆閿欒: $e');
      // 璁剧疆涓洪粯璁ょ骇鍒?      setLogLevel(LogLevel.info);
    }
  }

  /// 鍚庡鏃ュ織鏂规硶锛岀敤浜庢棩蹇楃郴缁熻嚜韬嚭鐜伴棶棰樻椂鐨勬棩蹇楄褰?  static void _fallbackLog(String level, String message,
      [String source = 'LogManager']) {
    // 浣跨敤developer涓殑log鍑芥暟浠ｆ浛print
    developer.log(message, name: source);
  }

  /// 璁板綍璋冭瘯鏃ュ織
  static void logDebug(String message, String source) {
    _log(LogLevel.debug, message, source);
  }

  /// 璁板綍淇℃伅鏃ュ織
  static void logInfo(String message, String source) {
    _log(LogLevel.info, message, source);
  }

  /// 璁板綍璀﹀憡鏃ュ織
  static void logWarning(String message, String source) {
    _log(LogLevel.warning, message, source);
  }

  /// 璁板綍閿欒鏃ュ織
  static void logError(String message, String source) {
    _log(LogLevel.error, message, source);
  }

  /// 璁板綍鑷村懡閿欒鏃ュ織
  static void logFatal(String message, String source) {
    _log(LogLevel.fatal, message, source);
  }

  /// 鏍稿績鏃ュ織璁板綍鏂规硶
  static void _log(LogLevel level, String message, String source) {
    // 纭繚鏃ュ織绯荤粺宸插垵濮嬪寲
    if (!_isInitialized) {
      // 鍒濆鍖栦絾涓嶇瓑寰?      init();
      // 鑷冲皯杈撳嚭鍒版帶鍒跺彴
      _fallbackLog(level.name.toUpperCase(), message, source);
      return;
    }

    if (level.index >= _currentLogLevel.index) {
      _writeToConsole(level, message, source);
      _writeToLogFile(level, message, source);
    }
  }

  /// 鍐欏叆鎺у埗鍙?  static void _writeToConsole(LogLevel level, String message, String source) {
    final entry = LogEntry(DateTime.now(), level, message, source);

    // 鏍规嵁鏃ュ織绾у埆璁剧疆涓嶅悓棰滆壊(鍦ㄦ敮鎸佺殑缁堢涓?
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

    // 浣跨敤fallbackLog浠ｆ浛鐩存帴鐨刾rint璋冪敤锛岄伩鍏岶lutter璀﹀憡
    final logEntry = colorCode.isNotEmpty && !kIsWeb && io.Platform.isWindows
        ? entry.toString()
        : '$colorCode${entry.toString()}$resetCode';
    _fallbackLog(entry.level.name.toUpperCase(), logEntry);
  }

  /// 鍐欏叆鏃ュ織鏂囦欢
  static void _writeToLogFile(LogLevel level, String message, String source) {
    try {
      final entry = LogEntry(DateTime.now(), level, message, source);
      final logFile = io.File(_logFilePath);
      logFile.writeAsStringSync('${entry.toString()}\n',
          mode: io.FileMode.append, flush: true);
    } catch (e) {
      // 閬垮厤鏃ュ織鍐欏叆閿欒褰卞搷搴旂敤绋嬪簭杩愯
      _fallbackLog('ERROR', '鍐欏叆鏃ュ織鏂囦欢閿欒: $e');
    }
  }
}
