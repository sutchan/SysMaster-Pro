// 日志管理·便捷记录 API 组：debug/info/warning/error/critical 等级别方法。
part of 'log_manager.dart';

extension LogManagerApi on LogManager {
  /// 记录调试日志
  Future<void> logDebug(String message, String tag) async {
    await _log(LogLevel.debug, message, tag);
  }

  /// 记录信息日志
  Future<void> logInfo(String message, String tag) async {
    await _log(LogLevel.info, message, tag);
  }

  /// 记录警告日志
  Future<void> logWarning(String message, String tag) async {
    await _log(LogLevel.warning, message, tag);
  }

  /// 记录错误日志
  Future<void> logError(
    String message,
    String tag, [
    StackTrace? stackTrace,
  ]) async {
    // 检查消息是否包含敏感信息（SEC-009）
    if (ErrorMessageSanitizer.containsSensitivePattern(message)) {
      message = 'An error occurred';
    }
    await _log(LogLevel.error, message, tag, stackTrace);
  }

  /// 记录严重错误日志
  Future<void> logCritical(
    String message,
    String tag, [
    StackTrace? stackTrace,
  ]) async {
    // 检查消息是否包含敏感信息（SEC-009）
    if (ErrorMessageSanitizer.containsSensitivePattern(message)) {
      message = 'A critical error occurred';
    }
    await _log(LogLevel.critical, message, tag, stackTrace);
  }

  /// 设置日志级别
  void setLogLevel(LogLevel level) {
    _minLevel = level;
  }

  /// 启用/禁用日志
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// 获取指定级别的日志
  List<LogEntry> getLogsByLevel(LogLevel level) {
    return _logEntries.where((e) => e.level == level).toList();
  }

  /// 获取指定标签的日志
  List<LogEntry> getLogsByTag(String tag) {
    return _logEntries.where((e) => e.tag == tag).toList();
  }

  /// 清除内存中的日志
  void clearLogs() {
    _logEntries.clear();
  }

  /// 导出日志到文件（SEC-007）
  /// 增加了路径验证，防止路径遍历攻击
  Future<File?> exportLogs(String path) async {
    try {
      // 验证路径安全性（SEC-007）
      if (!PathValidator.isPathSafe(path)) {
        await logError(
          'Invalid export path: path traversal not allowed',
          'LogManager',
        );
        return null;
      }

      // 验证文件扩展名（SEC-007，使用白名单而非 endsWith 链）
      if (!PathValidator.isExtensionAllowed(path)) {
        await logError('Invalid file extension', 'LogManager');
        return null;
      }

      final file = File(path);
      final buffer = StringBuffer();
      for (final entry in _logEntries) {
        buffer.writeln(jsonEncode(entry.toJson()));
      }
      await file.writeAsString(buffer.toString());
      return file;
    } on Object catch (_) {
      await logError('Failed to export logs', 'LogManager');
      return null;
    }
  }

  /// 释放资源
  /// 注意：LogManager 为全局单例，dispose 不应关闭或清空全局实例
  /// （SEC-008）。此处仅标记初始化状态，保留已记录的日志条目，
  /// 避免任何 Provider 误调用导致全局日志被清空。
  void dispose() {
    _isInitialized = false;
  }
}
