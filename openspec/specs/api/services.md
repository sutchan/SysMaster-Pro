# SysMaster-Pro API 文档 - 服务层

**更新日期**: 2026-01-07 15:56
**版本**: 1.1.0
**适用范围**: SysMaster-Pro 项目服务层 API

## 概述

SysMaster-Pro 服务层提供了系统性能监控、网络监控、磁盘空间分析等核心功能的 API 接口。本文档详细描述了各个服务类的接口定义、使用方法和参数说明，旨在帮助开发人员理解和使用这些服务。

## 服务列表

| 服务名称                      | 描述             | 主要功能                               |
| ----------------------------- | ---------------- | -------------------------------------- |
| **PerformanceMonitorService** | 性能监控服务     | 实时监控系统 CPU、内存、磁盘和网络性能 |
| **NetworkMonitorService**     | 网络监控服务     | 监控网络速度、流量、连接和适配器       |
| **DiskSpaceAnalyzerService**  | 磁盘空间分析服务 | 分析磁盘空间使用情况，定位大文件       |
| **ProcessManagerService**     | 进程管理服务     | 管理系统进程，查看和结束进程           |
| **SystemInfoService**         | 系统信息服务     | 获取系统硬件和软件信息                 |
| **LogManager**                | 日志管理服务     | 统一管理系统日志记录                   |

## 1. PerformanceMonitorService

### 1.1 概述

性能监控服务，用于实时监控系统 CPU、内存、磁盘和网络性能。

### 1.2 类定义

```dart
class PerformanceMonitorService {
  // 工厂构造函数，实现单例模式
  factory PerformanceMonitorService()

  // 性能数据流，用于广播性能数据
  Stream<Map<String, dynamic>> get performanceStream

  // 方法
  void startMonitoring({Duration interval = const Duration(seconds: 1)})
  void stopMonitoring()
  Future<Map<String, dynamic>> getPerformanceData()
  void dispose()
}
```

### 1.3 方法说明

#### startMonitoring({Duration interval = const Duration(seconds: 1)})

**功能**: 开始性能监控，根据指定间隔更新性能数据。

**参数**:

- `interval`: `Duration` - 性能数据更新间隔（默认：每秒更新一次）

**返回值**: 无

**示例**:

```dart
final performanceMonitor = PerformanceMonitorService();
// 默认每秒更新一次
performanceMonitor.startMonitoring();

// 自定义更新间隔为 500ms
performanceMonitor.startMonitoring(interval: Duration(milliseconds: 500));
```

#### stopMonitoring()

**功能**: 停止性能监控。

**参数**: 无

**返回值**: 无

**示例**:

```dart
performanceMonitor.stopMonitoring();
```

#### getPerformanceData()

**功能**: 获取当前性能数据。

**参数**: 无

**返回值**: `Future<Map<String, dynamic>>` - 包含性能数据的映射，键包括：

- `cpuUsage`: double - CPU 使用率
- `memoryUsage`: double - 内存使用率
- `diskUsage`: double - 磁盘使用率
- `uploadSpeed`: double - 上传速度（KB/s）
- `downloadSpeed`: double - 下载速度（KB/s）

**示例**:

```dart
final performanceData = await performanceMonitor.getPerformanceData();
print('CPU 使用率: ${performanceData['cpuUsage']}%');
print('内存使用率: ${performanceData['memoryUsage']}%');
```

#### dispose()

**功能**: 释放资源，关闭定时器和流控制器。

**参数**: 无

**返回值**: 无

**示例**:

```dart
performanceMonitor.dispose();
```

## 2. NetworkMonitorService

### 2.1 概述

网络监控服务，用于监控网络速度、流量、连接和适配器。

### 2.2 类定义

```dart
class NetworkMonitorService {
  // 工厂构造函数
  factory NetworkMonitorService()

  // 网络速度流
  Stream<NetworkSpeed> get networkSpeedStream

  // 方法
  Future<NetworkSpeed> getNetworkSpeed()
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range)
  Future<List<NetworkConnection>> getNetworkConnections()
  Future<List<NetworkAdapter>> getNetworkAdapters()
  Future<bool> closeConnection(NetworkConnection connection)
  Future<bool> setAdapterEnabled(String adapterId, bool enabled)
  void startMonitoring()
  void stopMonitoring()
  void dispose()
}
```

### 2.3 方法说明

#### getNetworkSpeed()

**功能**: 获取当前网络速度。

**参数**: 无

**返回值**: `Future<NetworkSpeed>` - 网络速度对象，包含：

- `downloadSpeed`: int - 下载速度（KB/s）
- `uploadSpeed`: int - 上传速度（KB/s）
- `timestamp`: DateTime - 时间戳

**示例**:

```dart
final networkMonitor = NetworkMonitorService();
final speed = await networkMonitor.getNetworkSpeed();
print('下载速度: ${speed.downloadSpeed} KB/s');
print('上传速度: ${speed.uploadSpeed} KB/s');
```

#### getNetworkTraffic(TimeRange range)

**功能**: 获取指定时间范围的网络流量统计。

**参数**:

- `range`: `TimeRange` - 时间范围枚举值

**返回值**: `Future<NetworkTraffic>` - 网络流量对象，包含：

- `totalDownload`: int - 总下载流量（字节）
- `totalUpload`: int - 总上传流量（字节）
- `timestamp`: DateTime - 时间戳

**示例**:

```dart
final traffic = await networkMonitor.getNetworkTraffic(TimeRange.lastHour);
print('总下载流量: ${traffic.totalDownload} 字节');
print('总上传流量: ${traffic.totalUpload} 字节');
```

#### getNetworkConnections()

**功能**: 获取当前系统网络连接列表。

**参数**: 无

**返回值**: `Future<List<NetworkConnection>>` - 网络连接列表

**示例**:

```dart
final connections = await networkMonitor.getNetworkConnections();
for (final connection in connections) {
  print('连接: ${connection.localIp}:${connection.localPort} -> ${connection.remoteIp}:${connection.remotePort}');
}
```

#### getNetworkAdapters()

**功能**: 获取当前系统网络适配器列表。

**参数**: 无

**返回值**: `Future<List<NetworkAdapter>>` - 网络适配器列表

**示例**:

```dart
final adapters = await networkMonitor.getNetworkAdapters();
for (final adapter in adapters) {
  print('适配器: ${adapter.name} - ${adapter.description}');
}
```

## 3. DiskAnalyzerService

### 3.1 概述

磁盘分析服务，用于目录分析、文件扫描、重复文件查找和文件类型分析。

### 3.2 类定义

```dart
// 磁盘分析操作的进度回调
typedef ProgressCallback = void Function(int current, int total, String status);

class DiskAnalyzerService {
  // 工厂构造函数，实现单例模式
  factory DiskAnalyzerService()

  // 方法
  Future<DirectorySizeInfo> analyzeDirectory(String directoryPath, {ProgressCallback? progressCallback})
  Future<List<LargeFile>> findLargeFiles(String directoryPath, int minSize, {ProgressCallback? progressCallback})
  Future<List<DuplicateFileGroup>> findDuplicateFiles(String directoryPath, {ProgressCallback? progressCallback})
  Future<List<FileTypeDistribution>> analyzeFileTypes(String directoryPath, {ProgressCallback? progressCallback})
}
```

### 3.3 方法说明

#### analyzeDirectory(String directoryPath, {ProgressCallback? progressCallback})

**功能**: 分析目录大小和结构。

**参数**:

- `directoryPath`: `String` - 要分析的目录路径
- `progressCallback`: `ProgressCallback?` - 进度回调函数（可选）

**返回值**: `Future<DirectorySizeInfo>` - 目录大小和结构信息

**示例**:

```dart
final diskAnalyzer = DiskAnalyzerService();
final directoryInfo = await diskAnalyzer.analyzeDirectory('C:\\Program Files',
  progressCallback: (current, total, status) {
    print('分析进度: $current/$total - $status');
  }
);
print('目录大小: ${directoryInfo.size} 字节');
```

#### findLargeFiles(String directoryPath, int minSize, {ProgressCallback? progressCallback})

**功能**: 查找大文件。

**参数**:

- `directoryPath`: `String` - 要扫描的目录路径
- `minSize`: `int` - 大文件的最小大小（字节）
- `progressCallback`: `ProgressCallback?` - 进度回调函数（可选）

**返回值**: `Future<List<LargeFile>>` - 大文件列表

**示例**:

```dart
final diskAnalyzer = DiskAnalyzerService();
// 查找大于100MB的文件
final largeFiles = await diskAnalyzer.findLargeFiles('C:\\', 100 * 1024 * 1024);
for (final file in largeFiles) {
  print('大文件: ${file.name} - ${file.size} 字节');
}
```

#### findDuplicateFiles(String directoryPath, {ProgressCallback? progressCallback})

**功能**: 查找重复文件。

**参数**:

- `directoryPath`: `String` - 要扫描的目录路径
- `progressCallback`: `ProgressCallback?` - 进度回调函数（可选）

**返回值**: `Future<List<DuplicateFileGroup>>` - 重复文件组列表

**示例**:

```dart
final diskAnalyzer = DiskAnalyzerService();
final duplicateFiles = await diskAnalyzer.findDuplicateFiles('D:\\Pictures');
for (final group in duplicateFiles) {
  print('重复文件组 (${group.size} 字节):');
  for (final file in group.files) {
    print('  - ${file.path}');
  }
}
```

#### analyzeFileTypes(String directoryPath, {ProgressCallback? progressCallback})

**功能**: 分析文件类型分布。

**参数**:

- `directoryPath`: `String` - 要分析的目录路径
- `progressCallback`: `ProgressCallback?` - 进度回调函数（可选）

**返回值**: `Future<List<FileTypeDistribution>>` - 文件类型分布列表

**示例**:

```dart
final diskAnalyzer = DiskAnalyzerService();
final fileTypes = await diskAnalyzer.analyzeFileTypes('C:\\Users\\User');
for (final type in fileTypes) {
  print('文件类型: ${type.extension} - ${type.totalSize} 字节 (${type.count} 个文件)');
}
```

## 4. ProcessManagerService

### 4.1 概述

进程管理服务，用于管理系统进程，查看、结束、暂停和恢复进程，以及调整进程优先级。

### 4.2 类定义

```dart
class ProcessManagerService {
  // 工厂构造函数，实现单例模式
  factory ProcessManagerService()

  // 方法
  Future<List<ProcessInfo>> getProcesses()
  Future<bool> terminateProcess(int pid, bool force)
  Future<bool> setProcessPriority(int pid, ProcessPriority priority)
  Future<bool> suspendProcess(int pid)
  Future<bool> resumeProcess(int pid)
}
```

### 4.3 方法说明

#### getProcesses()

**功能**: 获取当前系统进程列表。

**参数**: 无

**返回值**: `Future<List<ProcessInfo>>` - 进程信息列表

**示例**:

```dart
final processManager = ProcessManagerService();
final processes = await processManager.getProcesses();
for (final process in processes) {
  print('进程: ${process.name} - PID: ${process.pid} - CPU: ${process.cpuUsage}%');
}
```

#### terminateProcess(int pid, bool force)

**功能**: 结束指定 PID 的进程。

**参数**:

- `pid`: `int` - 进程 ID
- `force`: `bool` - 是否强制终止

**返回值**: `Future<bool>` - 结束进程是否成功

**示例**:

```dart
// 正常终止进程
final success = await processManager.terminateProcess(1234, false);
print('结束进程: ${success ? '成功' : '失败'}');

// 强制终止进程
final forceSuccess = await processManager.terminateProcess(5678, true);
print('强制结束进程: ${forceSuccess ? '成功' : '失败'}');
```

#### setProcessPriority(int pid, ProcessPriority priority)

**功能**: 设置指定 PID 进程的优先级。

**参数**:

- `pid`: `int` - 进程 ID
- `priority`: `ProcessPriority` - 进程优先级（枚举值）

**返回值**: `Future<bool>` - 设置优先级是否成功

**示例**:

```dart
// 设置进程优先级为高
final prioritySuccess = await processManager.setProcessPriority(1234, ProcessPriority.high);
print('设置进程优先级: ${prioritySuccess ? '成功' : '失败'}');
```

#### suspendProcess(int pid)

**功能**: 暂停指定 PID 的进程。

**参数**:

- `pid`: `int` - 进程 ID

**返回值**: `Future<bool>` - 暂停进程是否成功

**示例**:

```dart
final suspendSuccess = await processManager.suspendProcess(1234);
print('暂停进程: ${suspendSuccess ? '成功' : '失败'}');
```

#### resumeProcess(int pid)

**功能**: 恢复指定 PID 的进程。

**参数**:

- `pid`: `int` - 进程 ID

**返回值**: `Future<bool>` - 恢复进程是否成功

**示例**:

```dart
final resumeSuccess = await processManager.resumeProcess(1234);
print('恢复进程: ${resumeSuccess ? '成功' : '失败'}');
```

## 5. SystemInfoService

### 5.1 概述

系统信息服务，用于获取系统基础信息、配置信息和系统健康状态。

### 5.2 类定义

```dart
class SystemInfoService {
  // 工厂构造函数，实现单例模式
  factory SystemInfoService()

  // 方法
  Future<Map<String, dynamic>> getSystemOverview()
  Future<List<DiskInfo>> getDisks()
  Future<Map<String, dynamic>> getSystemHealth()
  Future<DateTime> getBootTime()
  Future<Duration> getUptime()
}
```

### 5.3 方法说明

#### getSystemOverview()

**功能**: 获取系统概览信息，包括操作系统名称、版本信息和运行时间。

**参数**: 无

**返回值**: `Future<Map<String, dynamic>>` - 系统概览信息

**示例**:

```dart
final systemInfoService = SystemInfoService();
final systemOverview = await systemInfoService.getSystemOverview();
print('操作系统: ${systemOverview['osName']} ${systemOverview['osVersion']}');
print('架构: ${systemOverview['architecture']}');
print('运行时间: ${systemOverview['uptime']}');
```

#### getDisks()

**功能**: 获取磁盘信息列表，包括所有逻辑磁盘的详细信息，如容量、使用情况等。

**参数**: 无

**返回值**: `Future<List<DiskInfo>>` - 磁盘信息列表

**示例**:

```dart
final systemInfoService = SystemInfoService();
final disks = await systemInfoService.getDisks();
for (final disk in disks) {
  print('磁盘: ${disk.driveLetter} - 已用: ${disk.usedSize} / 总容量: ${disk.totalSize}');
}
```

#### getSystemHealth()

**功能**: 获取系统健康状态，包括 CPU 温度、风扇速度和电池状态。

**参数**: 无

**返回值**: `Future<Map<String, dynamic>>` - 系统健康状态信息

**示例**:

```dart
final systemInfoService = SystemInfoService();
final health = await systemInfoService.getSystemHealth();
print('CPU温度: ${health['cpuTemperature']}°C (${health['cpuTemperatureStatus']})');
print('风扇速度: ${health['fanSpeed']} RPM (${health['fanSpeedStatus']})');
print('电池: ${health['batteryLevel']}% (${health['batteryStatus']})');
```

#### getBootTime()

**功能**: 获取系统启动时间，返回系统最后一次启动的时间。

**参数**: 无

**返回值**: `Future<DateTime>` - 系统启动时间

**示例**:

```dart
final systemInfoService = SystemInfoService();
final bootTime = await systemInfoService.getBootTime();
print('系统启动时间: $bootTime');
```

#### getUptime()

**功能**: 获取系统运行时间，返回系统从启动到现在的运行时长。

**参数**: 无

**返回值**: `Future<Duration>` - 系统运行时长

**示例**:

```dart
final systemInfoService = SystemInfoService();
final uptime = await systemInfoService.getUptime();
print('系统运行时间: ${uptime.inHours}小时 ${uptime.inMinutes % 60}分钟');
```

## 6. LogManager

### 6.1 概述

日志管理服务，用于统一管理系统日志记录。

### 6.2 类定义

```dart
class LogManager {
  // 构造函数
  LogManager()

  // 方法
  Future<void> initialize()
  Future<void> logInfo(String message, String tag)
  Future<void> logError(String message, String tag)
  void dispose()
}
```

### 6.3 方法说明

#### initialize()

**功能**: 初始化日志管理器。

**参数**: 无

**返回值**: `Future<void>`

**示例**:

```dart
final logManager = LogManager();
await logManager.initialize();
```

#### logInfo(String message, String tag)

**功能**: 记录信息级别的日志。

**参数**:

- `message`: `String` - 日志消息
- `tag`: `String` - 日志标签

**返回值**: `Future<void>`

**示例**:

```dart
final logManager = LogManager();
await logManager.logInfo('应用启动', 'main.dart');
```

#### logError(String message, String tag)

**功能**: 记录错误级别的日志。

**参数**:

- `message`: `String` - 日志消息
- `tag`: `String` - 日志标签

**返回值**: `Future<void>`

**示例**:

```dart
final logManager = LogManager();
await logManager.logError('应用初始化失败', 'main.dart');
```

#### dispose()

**功能**: 释放日志管理器资源。

**参数**: 无

**返回值**: `void`

**示例**:

```dart
final logManager = LogManager();
logManager.dispose();
```

## 7. 服务使用最佳实践

### 7.1 单例模式

所有服务类都实现了单例模式，使用工厂构造函数获取实例：

```dart
// 正确使用方式
final performanceMonitor = PerformanceMonitorService();
final networkMonitor = NetworkMonitorService();
```

### 7.2 资源管理

服务类提供了 `dispose()` 方法，用于释放资源，避免内存泄漏：

```dart
// 在组件销毁时调用
@override
void dispose() {
  performanceMonitor.dispose();
  networkMonitor.dispose();
  super.dispose();
}
```

### 7.3 流订阅管理

对于返回 Stream 的方法，应正确管理订阅：

```dart
StreamSubscription? _performanceSubscription;

// 订阅流
_performanceSubscription = performanceMonitor.performanceStream.listen((data) {
  // 处理性能数据
});

// 取消订阅
_performanceSubscription?.cancel();
```

## 8. 跨平台兼容性

所有服务都实现了跨平台兼容性，使用条件编译处理不同平台的实现：

```dart
if (Platform.isWindows) {
  // Windows 特定实现
} else {
  // 非 Windows 平台默认实现
}
```

## 9. 错误处理

所有服务方法都包含错误处理，确保在发生异常时返回合理的默认值，不会导致应用崩溃：

```dart
try {
  // 实现逻辑
} catch (e) {
  // 错误处理
  return defaultValue;
}
```

## 10. 版本兼容性

| API 版本 | 支持的 SysMaster-Pro 版本 |
| -------- | ------------------------- |
| 1.0.0    | 1.1.0+1 及以上            |

## 11. 变更记录

| 版本  | 日期       | 变更内容                        |
| ----- | ---------- | ------------------------------- |
| 1.0.0 | 2025-12-31 | 初始版本，包含核心服务 API 文档 |

## 12. 联系方式

如有 API 相关问题或建议，请通过以下方式反馈：

- **GitHub Issues**: [https://github.com/sutchan/SysMaster-Pro/issues](https://github.com/sutchan/SysMaster-Pro/issues)
- **电子邮件**: dev@sysmaster.pro

## 13. 许可证

本 API 文档采用 [MIT 许可证](https://opensource.org/licenses/MIT) 发布。

---

**SysMaster-Pro API 文档** - 让开发更简单、更高效！
