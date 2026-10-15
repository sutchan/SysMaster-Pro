# 错误处理与日志规范**文档版本**: 1.8.166
**更新日期**: 2026-10-15
**作者**: Sut
**对应应用版本**: 1.8.166

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；行为契约（openspec spec + 验证清单）不变，v2.0 切换后本规范按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

## Rust/Tauri 对照（v2.0）

| 本文（v1.8.x Flutter/Dart） | v2.0（Rust/Tauri） |
|---|---|
| `throw CustomError(...)` / `implements Exception` | `Result<T, E>` + `thiserror` 定义错误枚举 |
| `on XxxException catch` 分类型捕获 | `match` / `?` 传播，按错误变体处理 |
| `LogManager`（5 级日志） | `tracing` + `tracing-subscriber`（同分 5 级） |
| `withRetry` 异步重试 | `tokio` 重试（如 `tokio-retry`），策略不变 |
| UI 错误提示（`showErrorDialog`） | React 组件 toast/dialog，由 Tauri events 下发 |

## 1. 概述

本文档定义了 SysMaster-Pro 项目的错误处理和日志记录规范，确保错误能够被正确捕获、处理和记录，便于问题排查和系统维护。
## 2. 错误分类

### 2.1 错误级别

| 级别 | 说明 | 示例 |
|------|------|------|
| DEBUG | 调试信息，仅开发阶段使用| 变量值、函数调用|
| INFO | 一般信息，记录正常操作 | 应用启动、用户登录|
| WARNING | 警告信息，潜在问题| 配置缺失、性能警告 |
| ERROR | 错误信息，可恢复的错误| 网络超时、文件不存在 |
| CRITICAL | 严重错误，系统无法正常运行| 数据库连接失败、权限不足|

### 2.2 错误类型

| 类型 | 说明 | 处理方式 |
|------|------|----------|
| 业务错误 | 业务逻辑异常 | 返回友好提示给用户|
| 系统错误 | 系统级异常| 记录日志，通知管理员|
| 网络错误 | 网络请求异常 | 重试机制、降级处理|
| 用户错误 | 用户输入错误 | 输入验证、友好提示|

## 3. 错误处理规范

### 3.1 异常捕获

```dart
try {
  // 可能抛出异常的代码  final result = await _service.cleanupMemory(level);
  return result;
} on FileSystemException catch (e) {
  // 特定异常类型处理
  await _logManager.logError('文件系统错误: ${e.message}', 'MemoryCleaner');
  throw CustomError(
    type: ErrorType.fileOperation,
    message: '清理失败：文件操作异常,
    details: e.message,
  );
} on FormatException catch (e) {
  // 格式错误处理
  await _logManager.logError('格式错误: ${e.message}', 'MemoryCleaner');
  throw CustomError(
    type: ErrorType.formatError,
    message: '数据格式错误',
    details: e.message,
  );
} catch (e) {
  // 通用异常处理
  await _logManager.logError('未知错误: $e', 'MemoryCleaner');
  throw CustomError(
    type: ErrorType.unknown,
    message: '操作失败，请重试',
    details: e.toString(),
  );
}
```

### 3.2 自定义错误类

```dart
enum ErrorType {
  fileOperation,
  formatError,
  networkError,
  permissionDenied,
  validationError,
  unknown,
}

class CustomError implements Exception {
  final ErrorType type;
  final String message;
  final String? details;
  final Object? originalError;

  const CustomError({
    required this.type,
    required this.message,
    this.details,
    this.originalError,
  });

  @override
  String toString() {
    return 'CustomError(type: $type, message: $message, details: $details)';
  }
}
```

### 3.3 错误恢复策略

| 错误类型 | 恢复策略 |
|----------|----------|
| 网络超时 | 重试 3 次，间隔递增 |
| 权限不足 | 请求权限或提示用户|
| 文件不存在| 使用默认值或提示用户 |
| 数据格式错误 | 返回错误信息给用户|

```dart
Future<T> withRetry<T>(
  Future<T> Function() operation, {
  int maxRetries = 3,
  Duration delay = const Duration(seconds: 1),
}) async {
  int retries = 0;
  Exception? lastError;
  
  while (retries < maxRetries) {
    try {
      return await operation();
    } catch (e) {
      lastError = e as Exception;
      retries++;
      await Future.delayed(delay * retries);
    }
  }
  
  throw lastError ?? Exception('操作失败');
}
```

## 4. 日志规范

### 4.1 日志记录原则

- **分级记录**: 根据重要性选择日志级别
- **结构化记录**: 使用统一格式记录日志
- **上下文信息**: 记录必要的上下文信息
- **敏感信息保护**: 不记录密码、Token 等敏感信息
### 4.2 日志格式

```
[时间戳] [级别] [模块] [消息] [详情]
```

示例：```
[2024-01-15 10:30:45] [INFO] [PerformanceMonitor] 性能监控已启动[2024-01-15 10:30:46] [ERROR] [MemoryCleaner] 内存清理失败 [权限不足]
```

### 4.3 日志管理服务

```dart
class LogManager {
  final String _logFile;
  
  LogManager({String? logFile}) 
      : _logFile = logFile ?? 'sysmaster.log';

  Future<void> logInfo(String message, String tag) async {
    await _writeLog('INFO', tag, message);
  }

  Future<void> logWarning(String message, String tag) async {
    await _writeLog('WARNING', tag, message);
  }

  Future<void> logError(String message, String tag) async {
    await _writeLog('ERROR', tag, message);
  }

  Future<void> logCritical(String message, String tag) async {
    await _writeLog('CRITICAL', tag, message);
  }

  Future<void> _writeLog(String level, String tag, String message) async {
    final timestamp = DateTime.now().toIso8601String();
    final logLine = '[$timestamp] [$level] [$tag] $message\n';
    
    try {
      await File(_logFile).writeAsString(logLine, mode: FileMode.append);
    } catch (e) {
      print('Failed to write log: $e');
    }
  }

  Future<String> getLogContent({int lines = 100}) async {
    try {
      final file = File(_logFile);
      if (!await file.exists()) return '';
      
      final content = await file.readAsString();
      final logLines = content.split('\n');
      if (logLines.length <= lines) return content;
      
      return logLines.sublist(logLines.length - lines).join('\n');
    } catch (e) {
      return 'Failed to read log: $e';
    }
  }
}
```

### 4.4 日志输出目标

| 目标 | 说明 | 配置 |
|------|------|------|
| 文件 | 持久化存储| 生产环境 |
| 控制台| 实时查看 | 开发环境|
| 远程服务| 集中管理 | 生产环境 |

### 4.5 日志轮换

- **按大小轮换**: 日志文件达到一定大小（超过 10MB）时创建新文件- **按时间轮换**: 每天创建新的日志文件
- **保留策略**: 保留最近 7 天的日志文件

```dart
Future<void> rotateLogIfNeeded() async {
  final file = File(_logFile);
  if (!await file.exists()) return;
  
  final size = await file.length();
  const maxSize = 10 * 1024 * 1024; // 10MB
  
  if (size > maxSize) {
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    await file.rename('${_logFile}.$timestamp');
  }
}
```

## 5. 用户反馈规范

### 5.1 错误提示

错误提示应遵循以下原则：
- **友好性**: 使用用户易懂的语言
- **明确性**: 清晰说明问题和解决方案- **一致性**: 保持提示风格一致
```dart
// 错误提示组件
void showErrorDialog(BuildContext context, CustomError error) {
  String message;
  switch (error.type) {
    case ErrorType.permissionDenied:
      message = '需要管理员权限才能执行此操作，请以管理员身份运行应用;
      break;
    case ErrorType.networkError:
      message = '网络连接失败，请检查网络设置后重试';
      break;
    default:
      message = error.message;
  }
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('操作失败'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('确定'),
        ),
      ],
    ),
  );
}
```

### 5.2 成功提示

```dart
void showSuccessSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.green,
      duration: const Duration(seconds: 2),
    ),
  );
}
```

## 6. 监控与告警
### 6.1 关键指标监控

| 指标 | 监控内容 | 告警条件 |
|------|----------|----------|
| 错误率| 每分钟错误数量| > 10 次/分钟 |
| 响应时间 | API 响应时间 | > 5 秒|
| 内存使用 | 应用内存占用 | > 500MB |
| CPU 使用 | CPU 使用率| > 80% |

### 6.2 告警通知

```dart
class AlertManager {
  final LogManager _logManager;
  
  AlertManager(this._logManager);
  
  Future<void> triggerAlert(String type, String message) async {
    await _logManager.logCritical(message, 'AlertManager');
    
    // 发送桌面通知
    _showDesktopNotification(type, message);
    
    // 记录到告警日志    await _writeAlertLog(type, message);
  }
  
  void _showDesktopNotification(String type, String message) {
    // 实现桌面通知逻辑
  }
  
  Future<void> _writeAlertLog(String type, String message) async {
    final file = File('alerts.log');
    final line = '[${DateTime.now()}] [$type] $message\n';
    await file.writeAsString(line, mode: FileMode.append);
  }
}
```

## 7. 最佳实践
### 7.1 错误处理层次

```
┌───────────────┬────────────────┬────────────────┐
│  层次          │  错误类型       │  处理方式       │
├───────────────┼────────────────┼────────────────┤
│  UI 层         │  用户提示       │  友好错误提示   │
│  业务层         │  业务异常       │  记录 + 回退    │
│  数据层         │  系统异常       │  告警 + 降级    │
└───────────────┴────────────────┴────────────────┘
```

### 7.2 不要吞掉异常

```dart
// 错误：吞掉异常try {
  await operation();
} catch (e) {
  // 什么都不做
}

// 正确：记录并处理异常
try {
  await operation();
} catch (e) {
  await _logManager.logError('操作失败: $e', 'Module');
  rethrow; // 或处理异常}
```

### 7.3 提供错误上下文
```dart
try {
  await processFile(filePath);
} catch (e) {
  await _logManager.logError(
    '处理文件失败: $e, 文件路径: $filePath', 
    'FileProcessor'
  );
  throw CustomError(
    type: ErrorType.fileOperation,
    message: '处理文件失败',
    details: '文件路径: $filePath',
    originalError: e,
  );
}
```

### 7.4 测试错误路径

```dart
test('should handle file not found', () async {
  final service = FileService();
  expect(
    service.readFile('nonexistent.txt'),
    throwsA(isA<CustomError>()),
  );
});
```

## 8. 版本历史

| 版本号 | 更新日期 | 更新内容 | 作者 |
|--------|----------|----------|------|
| 1.0.0 | 2026-05-21 | 初始版本，定义错误处理与日志规范 | Sut |
