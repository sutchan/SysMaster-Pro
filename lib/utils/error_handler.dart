import '../modules/log_manager.dart';
import '../utils/system_info_util.dart';

/// 错误类型枚举
enum ErrorType {
  CRITICAL,     // 严重错误，可能导致应用崩溃
  WARNING,      // 警告，不影响基本功能，但需要注意
  INFO,         // 信息性错误
  NETWORK,      // 网络错误
  FILESYSTEM,   // 文件系统错误
  PERMISSION,   // 权限错误
  VALIDATION,   // 数据验证错误
  UNKNOWN       // 未知错误
}

/// 错误级别枚举
enum ErrorSeverity {
  FATAL,        // 致命错误，应用无法继续运行
  HIGH,         // 高级错误，需要立即处理
  MEDIUM,       // 中级错误，可能影响部分功能
  LOW           // 低级错误，影响较小或不影响功能
}

/// 错误信息类，包含完整的错误信息
class ErrorInfo {
  final String errorId;         // 错误唯一标识符
  final String message;         // 错误消息
  final dynamic error;          // 原始错误对象
  final StackTrace? stackTrace; // 错误堆栈
  final ErrorType type;         // 错误类型
  final ErrorSeverity severity; // 错误严重程度
  final DateTime timestamp;     // 错误发生时间
  final String? module;         // 发生错误的模块
  final Map<String, dynamic>? context; // 错误发生时的上下文信息
  
  ErrorInfo({
    required this.message,
    required this.error,
    this.stackTrace,
    this.type = ErrorType.UNKNOWN,
    this.severity = ErrorSeverity.MEDIUM,
    this.module,
    this.context,
  })  : timestamp = DateTime.now(),
        errorId = _generateErrorId();
  
  // 生成错误唯一标识符
  static String _generateErrorId() {
    final now = DateTime.now();
    return 'ERR_${now.millisecondsSinceEpoch}_${now.microsecond}';
  }
  
  // 转换为Map格式
  Map<String, dynamic> toMap() {
    return {
      'errorId': errorId,
      'message': message,
      'error': error?.toString() ?? '',
      'stackTrace': stackTrace?.toString() ?? '',
      'type': type.name,
      'severity': severity.name,
      'timestamp': timestamp.toIso8601String(),
      'module': module ?? 'unknown',
      'context': context ?? {},
    };
  }
  
  @override
  String toString() {
    return '[$errorId] $module - $message (${type.name}, ${severity.name})';
  }
}

/// 错误处理器类，用于统一处理应用中的错误
class ErrorHandler {
  // 单例模式
  static final ErrorHandler _instance = ErrorHandler._internal();
  
  factory ErrorHandler() => _instance;
  
  ErrorHandler._internal();
  
  // 错误处理回调函数列表
  final List<Function(ErrorInfo)> _errorHandlers = [];
  
  // 错误计数
  final Map<ErrorType, int> _errorCounts = {};
  
  // 初始化错误计数器
  void _initErrorCounts() {
    for (var type in ErrorType.values) {
      _errorCounts[type] = 0;
    }
  }
  
  /// 初始化错误处理器
  void initialize() {
    _initErrorCounts();
    
    // 注册全局错误处理器
    registerErrorHandler(_logError);
    registerErrorHandler(_reportError);
    
    // 如果有严重错误，尝试收集系统信息
    registerErrorHandler((errorInfo) {
      if (errorInfo.severity == ErrorSeverity.FATAL || errorInfo.severity == ErrorSeverity.HIGH) {
        _collectSystemInfoOnError(errorInfo);
      }
    });
    
    LogManager.logInfo('错误处理器初始化完成', 'ErrorHandler');
  }
  
  /// 注册错误处理回调函数
  void registerErrorHandler(Function(ErrorInfo) handler) {
    _errorHandlers.add(handler);
    LogManager.logInfo('已注册新的错误处理回调函数', 'ErrorHandler');
  }
  
  /// 处理错误
  void handleError({
    required String message,
    required dynamic error,
    StackTrace? stackTrace,
    ErrorType type = ErrorType.UNKNOWN,
    ErrorSeverity severity = ErrorSeverity.MEDIUM,
    String? module,
    Map<String, dynamic>? context,
  }) {
    try {
      // 创建错误信息对象
      final errorInfo = ErrorInfo(
        message: message,
        error: error,
        stackTrace: stackTrace,
        type: type,
        severity: severity,
        module: module,
        context: context,
      );
      
      // 更新错误计数
      _errorCounts[type] = (_errorCounts[type] ?? 0) + 1;
      
      // 调用所有注册的错误处理函数
      for (final handler in _errorHandlers) {
        try {
          handler(errorInfo);
        } catch (handlerError) {
          // 防止错误处理函数本身出错
          print('错误处理函数执行失败: $handlerError');
        }
      }
      
      // 如果是致命错误，考虑退出应用或进行恢复操作
      if (severity == ErrorSeverity.FATAL) {
        _handleFatalError(errorInfo);
      }
    } catch (e) {
      // 最后的防线，确保错误处理器本身不会崩溃
      print('错误处理过程中发生严重错误: $e');
    }
  }
  
  /// 处理严重错误
  void _handleFatalError(ErrorInfo errorInfo) {
    try {
      LogManager.logFatal('发生致命错误，即将退出应用: ${errorInfo.errorId}', 'ErrorHandler');
      
      // 在实际应用中，这里可以尝试保存应用状态、生成崩溃报告等
      
      // 延迟退出，确保日志等操作完成
      Future.delayed(Duration(seconds: 2), () {
        // 在实际应用中，可能需要根据具体情况决定是否退出应用
        // exit(1); // 非零退出代码表示异常退出
      });
    } catch (e) {
      print('处理致命错误时发生错误: $e');
    }
  }
  
  /// 记录错误到日志
  void _logError(ErrorInfo errorInfo) {
    try {
      switch (errorInfo.severity) {
        case ErrorSeverity.FATAL:
        case ErrorSeverity.HIGH:
          LogManager.logFatal(
            '${errorInfo.message} [${errorInfo.errorId}]\n错误: ${errorInfo.error}\n堆栈: ${errorInfo.stackTrace}',
            errorInfo.module ?? 'ErrorHandler',
          );
          break;
        case ErrorSeverity.MEDIUM:
          LogManager.logWarning(
            '${errorInfo.message} [${errorInfo.errorId}]\n错误: ${errorInfo.error}',
            errorInfo.module ?? 'ErrorHandler',
          );
          break;
        case ErrorSeverity.LOW:
          LogManager.logInfo(
            '${errorInfo.message} [${errorInfo.errorId}]',
            errorInfo.module ?? 'ErrorHandler',
          );
          break;
      }
    } catch (e) {
      print('记录错误日志时发生错误: $e');
    }
  }
  
  /// 报告错误
  void _reportError(ErrorInfo errorInfo) {
    try {
      // 在实际应用中，这里可以实现向服务器报告错误的逻辑
      // 例如：发送错误报告到远程服务器进行分析
      
      if (errorInfo.severity == ErrorSeverity.FATAL || errorInfo.severity == ErrorSeverity.HIGH) {
        LogManager.logInfo('准备报告严重错误: ${errorInfo.errorId}', 'ErrorHandler');
        // 实际的错误报告逻辑将在这里实现
      }
    } catch (e) {
      print('报告错误时发生错误: $e');
    }
  }
  
  /// 在错误发生时收集系统信息
  void _collectSystemInfoOnError(ErrorInfo errorInfo) {
    try {
      LogManager.logInfo('在错误发生时收集系统信息: ${errorInfo.errorId}', 'ErrorHandler');
      
      // 创建一个简单的系统信息映射，因为SystemInfoUtil.getSystemInfo()方法不存在
      final systemInfo = {
        'os': SystemInfoUtil.getOperatingSystem(),
        'osVersion': SystemInfoUtil.getOperatingSystemVersion(),
        'processors': SystemInfoUtil.getNumberOfProcessors(),
        'hostname': SystemInfoUtil.getLocalHostname(),
        'dartVersion': SystemInfoUtil.getDartVersion()
      };
      
      // 将系统信息添加到错误上下文
      final updatedContext = Map<String, dynamic>.from(errorInfo.context ?? {});
      updatedContext['systemInfo'] = systemInfo;
      
      LogManager.logInfo('已收集系统信息并添加到错误上下文', 'ErrorHandler');
      
      // 在实际应用中，可以将包含系统信息的错误报告保存到文件或发送到服务器
    } catch (e) {
      LogManager.logError('在错误发生时收集系统信息失败: $e', 'ErrorHandler');
    }
  }
  
  /// 获取错误统计信息
  Map<ErrorType, int> getErrorStats() {
    return Map.from(_errorCounts);
  }
  
  /// 重置错误统计信息
  void resetErrorStats() {
    _initErrorCounts();
    LogManager.logInfo('错误统计信息已重置', 'ErrorHandler');
  }
  
  /// 获取指定错误类型的计数
  int getErrorCountByType(ErrorType type) {
    return _errorCounts[type] ?? 0;
  }
  
  /// 检查是否有严重错误
  bool hasCriticalErrors() {
    return getErrorCountByType(ErrorType.CRITICAL) > 0;
  }
  
  /// 创建并抛出一个格式化的异常
  static Never throwFormattedException({
    required String message,
    String? module,
    Map<String, dynamic>? context,
  }) {
    final errorContext = {
      'module': module,
      'context': context,
    };
    
    throw Exception('$message\nContext: ${errorContext.toString()}');
  }
  
  /// 包装函数执行，捕获并处理所有异常
  static Future<T?> safeExecute<T>(
    Future<T> Function() function,
    {
      String? functionName,
      String? module,
      T? defaultValue,
      bool rethrowError = false,
    }
  ) async {
    try {
      return await function();
    } catch (e, stackTrace) {
      final errorHandler = ErrorHandler();
      
      errorHandler.handleError(
        message: '函数执行失败: ${functionName ?? function.toString()}',
        error: e,
        stackTrace: stackTrace,
        type: ErrorType.UNKNOWN,
        severity: ErrorSeverity.MEDIUM,
        module: module ?? 'ErrorHandler',
      );
      
      if (rethrowError) {
        rethrow;
      }
      
      return defaultValue;
    }
  }
  
  /// 同步版本的安全执行函数
  static T? safeExecuteSync<T>(
    T Function() function,
    {
      String? functionName,
      String? module,
      T? defaultValue,
      bool rethrowError = false,
    }
  ) {
    try {
      return function();
    } catch (e, stackTrace) {
      final errorHandler = ErrorHandler();
      
      errorHandler.handleError(
        message: '同步函数执行失败: ${functionName ?? function.toString()}',
        error: e,
        stackTrace: stackTrace,
        type: ErrorType.UNKNOWN,
        severity: ErrorSeverity.MEDIUM,
        module: module ?? 'ErrorHandler',
      );
      
      if (rethrowError) {
        rethrow;
      }
      
      return defaultValue;
    }
  }
  
  /// 将字符串转换为错误类型
  static ErrorType stringToErrorType(String typeString) {
    try {
      return ErrorType.values.firstWhere(
        (type) => type.name.toLowerCase() == typeString.toLowerCase(),
        orElse: () => ErrorType.UNKNOWN,
      );
    } catch (e) {
      return ErrorType.UNKNOWN;
    }
  }
  
  /// 将字符串转换为错误严重程度
  static ErrorSeverity stringToErrorSeverity(String severityString) {
    try {
      return ErrorSeverity.values.firstWhere(
        (severity) => severity.name.toLowerCase() == severityString.toLowerCase(),
        orElse: () => ErrorSeverity.MEDIUM,
      );
    } catch (e) {
      return ErrorSeverity.MEDIUM;
    }
  }
  
  /// 检查错误是否可恢复
  static bool isRecoverableError(ErrorInfo errorInfo) {
    // 根据错误类型和严重程度判断是否可恢复
    return errorInfo.severity != ErrorSeverity.FATAL &&
           errorInfo.type != ErrorType.CRITICAL;
  }
  
  /// 生成错误恢复建议
  static String generateRecoverySuggestion(ErrorInfo errorInfo) {
    switch (errorInfo.type) {
      case ErrorType.NETWORK:
        return '请检查您的网络连接，然后重试操作。';
      case ErrorType.FILESYSTEM:
        return '请检查文件权限和磁盘空间，然后重试操作。';
      case ErrorType.PERMISSION:
        return '应用缺少必要权限，请在系统设置中授予相应权限。';
      case ErrorType.VALIDATION:
        return '输入数据无效，请检查并更正后重试。';
      case ErrorType.CRITICAL:
      case ErrorType.WARNING:
        return '发生错误，但应用仍可继续运行。建议保存工作并重启应用。';
      default:
        return '尝试重启应用或联系技术支持。错误ID: ${errorInfo.errorId}';
    }
  }
}