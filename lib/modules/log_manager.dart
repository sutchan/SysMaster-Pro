// æä»¶å? log_manager.dart
//  1.0.10
// æ´æ°æ¥æ: 2025-12-14
// ä½è? Sut
// æè¿°: æ¥å¿ç®¡çæ¨¡åï¼ç¨äºè®°å½åç®¡çç³»ç»æ¥å¿

// ä»å¨éæµè¯æ¨¡å¼ä¸å¯¼å¥æä»¶ç³»ç»ç¸å³åº?import 'dart:async' show Timer;
import 'dart:core';
import 'dart:io' show Directory, File, FileMode;
import 'package:path_provider/path_provider.dart' show getApplicationDocumentsDirectory;

// æ¥å¿çº§å«æä¸¾
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

// æ¥å¿ç®¡çç±?class LogManager {
  // åä¾æ¨¡å¼
  static LogManager? _instance;
  
  // å·¥åæé å½æ°ï¼è¿ååä¾å®ä¾
  factory LogManager({bool isTestMode = false}) {
    _instance ??= LogManager._internal(isTestMode: isTestMode);
    return _instance!;
  }

  // ç§ææé å½æ?  LogManager._internal({bool isTestMode = false}) : _isTestMode = isTestMode {
    _init();
  }

  // æ¥å¿æä»¶è·¯å¾
  late String _logFilePath;
  // æ¥å¿æä»¶
  File? _logFile;
  // æ¥å¿çº§å«
  LogLevel _logLevel = LogLevel.info;
  // æ¥å¿ç¼å²å?  final List<String> _logBuffer = [];
  // ç¼å²åºå·æ°å®æ¶å¨
  Timer? _bufferTimer;
  // ç¼å²åºå¤§å°éå?  static const int _bufferSize = 10;
  // ç¼å²åºå·æ°é´éï¼æ¯«ç§ï¼?  static const int _bufferFlushInterval = 1000;
  // æ¯å¦ä¸ºæµè¯æ¨¡å¼?  final bool _isTestMode;

  // åå§åæ¥å¿ç®¡çå¨
  Future<void> _init() async {
    // å¦ææ¯æµè¯æ¨¡å¼ï¼ä¸åå§åæä»¶ç³»ç»
    if (_isTestMode) {
      _logFilePath = 'test_log.log';
      _logFile = null;
      return;
    }

    // ä»å¨éæµè¯æ¨¡å¼ä¸åå§åæä»¶ç³»ç»?    try {
      final directory = await getApplicationDocumentsDirectory();
      final logDir = Directory('${directory.path}/logs');
      if (!logDir.existsSync()) {
        logDir.createSync(recursive: true);
      }
      
      final now = DateTime.now();
      _logFilePath = '${logDir.path}/sysmaster_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.log';
      _logFile = File(_logFilePath);
      
      // åå§åç¼å²åºå®æ¶å?      _bufferTimer = Timer.periodic(const Duration(milliseconds: _bufferFlushInterval), (_) {
        _flushBuffer();
      });
    } catch (e) {
      // åå§åå¤±è´¥ï¼è®¾ç½®ä¸ºæµè¯æ¨¡å¼?      _logFilePath = 'error_log.log';
      _logFile = null;
    }
  }

  // åå¥æ¥å¿
  Future<void> _writeLog(LogLevel level, String message, String source) async {
    if (level.index < _logLevel.index) {
      return;
    }

    final now = DateTime.now();
    final timestamp = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}.${now.millisecond.toString().padLeft(3, '0')}';
    final logLevel = level.toString().split('.').last.toUpperCase();
    final logEntry = '$timestamp [$logLevel] [$source] $message';

    // æ·»å å°ç¼å²åº
    _logBuffer.add(logEntry);

    // å¦æç¼å²åºå·²æ»¡ï¼ç«å³å·æ°
    if (_logBuffer.length >= _bufferSize) {
      await _flushBuffer();
    }
  }

  // å·æ°æ¥å¿ç¼å²åºå°æä»¶
  Future<void> _flushBuffer() async {
    if (_logBuffer.isEmpty) {
      return;
    }

    // å¦ææ¯æµè¯æ¨¡å¼ææ²¡ææ¥å¿æä»¶ï¼åªæ¸ç©ºç¼å²å?    if (_isTestMode || _logFile == null) {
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
      // æ¥å¿åå¥å¤±è´¥ï¼æ¸ç©ºç¼å²åºä»¥é¿ååå­æ³æ¼?      _logBuffer.clear();
      print('æ¥å¿åå¥å¤±è´¥: $e');
    }
  }

  // è®°å½è°è¯æ¥å¿
  Future<void> logDebug(String message, String source) async {
    await _writeLog(LogLevel.debug, message, source);
  }

  // è®°å½ä¿¡æ¯æ¥å¿
  Future<void> logInfo(String message, String source) async {
    await _writeLog(LogLevel.info, message, source);
  }

  // è®°å½è­¦åæ¥å¿
  Future<void> logWarning(String message, String source) async {
    await _writeLog(LogLevel.warning, message, source);
  }

  // è®°å½éè¯¯æ¥å¿
  Future<void> logError(String message, String source) async {
    await _writeLog(LogLevel.error, message, source);
  }

  // è®°å½ä¸¥ééè¯¯æ¥å¿
  Future<void> logCritical(String message, String source) async {
    await _writeLog(LogLevel.critical, message, source);
  }

  // éæ¾èµæºï¼åæ¶å®æ¶å¨
  void dispose() {
    _bufferTimer?.cancel();
    _bufferTimer = null;
  }

  // è·åæ¥å¿æä»¶è·¯å¾
  String get logFilePath => _logFilePath;

  // è®¾ç½®æ¥å¿çº§å«
  void setLogLevel(LogLevel level) {
    _logLevel = level;
  }

  // å³é­æ¥å¿ç®¡çå?  Future<void> close() async {
    await logInfo('æ¥å¿ç®¡çå¨å·²å³é­', 'LogManager');
    // åæ¶ç¼å²åºå®æ¶å¨
    _bufferTimer?.cancel();
    _bufferTimer = null;
    // å·æ°å©ä½æ¥å¿
    await _flushBuffer();
    _logFile = null;
  }
}