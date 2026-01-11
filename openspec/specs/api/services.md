# SysMaster-Pro API 文档 - 服务层
**更新日期**: 2026-01-10 16:30
**版本**: 1.2.0
**适用范围**: SysMaster-Pro 项目服务层 API

## 说明

SysMaster-Pro 服务层提供了系统性能监控、网络监控、磁盘空间分析、进程管理、内存管理、系统清理等核心功能的 API 接口。本文档详细描述了各个服务类的接口定义、使用方法和参数说明，旨在帮助开发人员理解和使用这些服务。
## 服务列表

| 服务名称                      | 说明             | 主要功能                               |
| ----------------------------- | ---------------- | -------------------------------------- |
| **PerformanceMonitor**        | 性能监控服务     | 实时监控系统 CPU、内存、磁盘、网络和 GPU 性能 |
| **NetworkMonitorService**     | 网络监控服务     | 监控网络速度、流量、连接和适配器      |
| **DiskAnalyzerService**       | 磁盘空间分析服务 | 分析磁盘空间使用情况，定位大文件       |
| **ProcessManagerService**     | 进程管理服务     | 管理系统进程，查看、结束、暂停和恢复进程，以及调整进程优先级 |
| **ProcessAnalyzerService**    | 进程分析服务     | 评估进程风险、分析资源使用和依赖关系 |
| **MemoryMonitorService**      | 内存监控服务     | 监控系统内存使用情况和详细信息 |
| **MemoryCleanupService**      | 内存清理服务     | 清理系统内存、优化内存分配和整理内存碎片 |
| **MemoryOptimizerService**    | 内存优化服务     | 优化启动项和系统服务，提供内存优化建议 |
| **SystemCleaner**             | 系统清理服务     | 清理系统垃圾文件和优化磁盘空间 |
| **SystemInfoService**         | 系统信息服务     | 获取系统配置和硬件信息                |
| **SettingsService**           | 设置管理服务     | 管理应用设置，支持设置的加载、保存和重置 |
| **LogManager**                | 日志管理服务     | 统一管理系统日志记录                   |

## 1. PerformanceMonitor

### 1.1 说明

性能监控服务，用于实时监控系统 CPU、内存、磁盘、网络和 GPU 性能。
### 1.2 类定义
```dart
class PerformanceMonitor {
  // 工厂构造函数，实现单例模式
  factory PerformanceMonitor()

  // 性能数据流，用于订阅性能数据
  Stream<CpuPerformanceData> get cpuDataStream
  Stream<MemoryPerformanceData> get memoryDataStream
  Stream<DiskPerformanceData> get diskDataStream
  Stream<NetworkPerformanceData> get networkDataStream
  Stream<GpuPerformanceData> get gpuDataStream

  // 方法
  Future<void> initialize({int updateInterval = 1000})
  Future<void> startMonitoring()
  Future<void> stopMonitoring()
  Future<void> setUpdateInterval(int milliseconds)
  Future<void> clearHistory()
  List<CpuPerformanceData> getCpuHistory()
  List<MemoryPerformanceData> getMemoryHistory()
  List<DiskPerformanceData> getDiskHistory()
  List<NetworkPerformanceData> getNetworkHistory()
  Future<void> close()
}
```

### 1.3 方法说明

#### initialize({int updateInterval = 1000})

**功能**: 初始化性能监控器，设置更新间隔。
**参数**:

- `updateInterval`: `int` - 性能数据更新间隔（毫秒，默认：1000ms）
**返回值**: `Future<void>`

**示例**:

```dart
final performanceMonitor = PerformanceMonitor();
// 默认每秒更新一次
await performanceMonitor.initialize();

// 自定义更新间隔为 500ms
await performanceMonitor.initialize(updateInterval: 500);
```

#### startMonitoring()

**功能**: 开始性能监控。
**参数**: 无
**返回值**: `Future<void>`

**示例**:

```dart
await performanceMonitor.startMonitoring();
```

#### stopMonitoring()

**功能**: 停止性能监控。
**参数**: 无
**返回值**: `Future<void>`

**示例**:

```dart
await performanceMonitor.stopMonitoring();
```

#### setUpdateInterval(int milliseconds)

**功能**: 设置性能数据更新间隔。
**参数**:

- `milliseconds`: `int` - 更新间隔（毫秒）

**返回值**: `Future<void>`

**示例**:

```dart
await performanceMonitor.setUpdateInterval(2000);
```

#### clearHistory()

**功能**: 清除性能历史数据。
**参数**: 无
**返回值**: `Future<void>`

**示例**:

```dart
await performanceMonitor.clearHistory();
```

#### getCpuHistory()

**功能**: 获取 CPU 性能历史数据。
**参数**: 无
**返回值**: `List<CpuPerformanceData>` - CPU 性能历史数据列表

**示例**:

```dart
final cpuHistory = performanceMonitor.getCpuHistory();
print('CPU 历史数据数量: ${cpuHistory.length}');
```

#### close()

**功能**: 关闭性能监控器，释放资源。
**参数**: 无
**返回值**: `Future<void>`

**示例**:

```dart
await performanceMonitor.close();
```

## 2. ProcessManagerService

### 2.1 说明

进程管理服务，用于管理系统进程，查看、结束、暂停和恢复进程，以及调整进程优先级。
### 2.2 类定义
```dart
class ProcessManagerService {
  // 构造函数
  ProcessManagerService()

  // 方法
  Future<List<ProcessInfo>> getProcessList({bool simulate = false})
  Future<ProcessDetail> getProcessDetail(int pid, {bool simulate = false})
  Future<bool> terminateProcess(int pid, bool force)
  Future<bool> setProcessPriority(int pid, ProcessPriority priority)
  Future<bool> suspendProcess(int pid)
  Future<bool> resumeProcess(int pid)
  Future<List<ProcessTreeItem>> getProcessTree()
}
```

### 2.3 方法说明

#### getProcessList({bool simulate = false})

**功能**: 获取当前系统进程列表。
**参数**:
- `simulate`: `bool` - 是否使用模拟数据
**返回值**: `Future<List<ProcessInfo>>` - 进程信息列表

**示例**:

```dart
final processManager = ProcessManagerService();
final processes = await processManager.getProcessList();
for (final process in processes) {
  print('进程: ${process.name} - PID: ${process.pid} - CPU: ${process.cpuUsage}%');
}
```

#### getProcessDetail(int pid, {bool simulate = false})

**功能**: 获取进程详细信息。
**参数**:
- `pid`: `int` - 进程 ID
- `simulate`: `bool` - 是否使用模拟数据
**返回值**: `Future<ProcessDetail>` - 进程详细信息

**示例**:

```dart
final processDetail = await processManager.getProcessDetail(1234);
print('进程详细信息: ${processDetail.name} - 路径: ${processDetail.path}');
```

#### terminateProcess(int pid, bool force)

**功能**: 终止指定 PID 的进程。
**参数**:

- `pid`: `int` - 进程 ID
- `force`: `bool` - 是否强制终止

**返回值**: `Future<bool>` - 终止进程是否成功

**示例**:

```dart
// 正常终止进程
final success = await processManager.terminateProcess(1234, false);
print('终止进程: ${success ? '成功' : '失败'}');

// 强制终止进程
final forceSuccess = await processManager.terminateProcess(5678, true);
print('强制终止进程: ${forceSuccess ? '成功' : '失败'}');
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

#### getProcessTree()

**功能**: 获取进程树结构。
**参数**: 无
**返回值**: `Future<List<ProcessTreeItem>>` - 进程树结构

**示例**:

```dart
final processTree = await processManager.getProcessTree();
print('进程树根节点数量: ${processTree.length}');
```

## 3. ProcessAnalyzerService

### 3.1 说明

进程分析服务，用于评估进程风险、分析资源使用和依赖关系。
### 3.2 类定义
```dart
class ProcessAnalyzerService {
  // 构造函数
  ProcessAnalyzerService()

  // 方法
  Future<ProcessRiskAssessment> assessProcessRisk(int pid)
  Future<ResourceUsageAnalysis> analyzeResourceUsage(int pid)
  Future<DependencyAnalysis> analyzeDependencies(int pid)
  Future<ProcessReport> generateProcessReport(int pid)
}
```

### 3.3 方法说明

#### assessProcessRisk(int pid)

**功能**: 评估进程风险。
**参数**:
- `pid`: `int` - 进程 ID
**返回值**: `Future<ProcessRiskAssessment>` - 进程风险评估结果

**示例**:

```dart
final analyzer = ProcessAnalyzerService();
final riskAssessment = await analyzer.assessProcessRisk(1234);
print('进程风险评分: ${riskAssessment.riskScore} - 风险等级: ${riskAssessment.riskLevel}');
```

#### analyzeResourceUsage(int pid)

**功能**: 分析进程资源使用情况。
**参数**:
- `pid`: `int` - 进程 ID
**返回值**: `Future<ResourceUsageAnalysis>` - 资源使用分析结果

**示例**:

```dart
final resourceAnalysis = await analyzer.analyzeResourceUsage(1234);
print('内存使用: ${resourceAnalysis.memoryUsage} 字节');
print('CPU 使用: ${resourceAnalysis.cpuUsage}%');
```

#### analyzeDependencies(int pid)

**功能**: 分析进程依赖关系。
**参数**:
- `pid`: `int` - 进程 ID
**返回值**: `Future<DependencyAnalysis>` - 依赖分析结果

**示例**:

```dart
final dependencyAnalysis = await analyzer.analyzeDependencies(1234);
print('依赖模块数量: ${dependencyAnalysis.modules.length}');
```

#### generateProcessReport(int pid)

**功能**: 生成进程综合报告。
**参数**:
- `pid`: `int` - 进程 ID
**返回值**: `Future<ProcessReport>` - 进程报告

**示例**:

```dart
final report = await analyzer.generateProcessReport(1234);
print('进程报告生成时间: ${report.reportTime}');
```

## 4. MemoryMonitorService

### 4.1 说明

内存监控服务，用于监控系统内存使用情况和详细信息。
### 4.2 类定义
```dart
class MemoryMonitorService {
  // 构造函数
  MemoryMonitorService()

  // 方法
  Future<MemoryUsage> getMemoryUsage({bool simulate = false})
  Future<MemoryDetails> getMemoryDetails({bool simulate = false})
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage({bool simulate = false})
  void startMonitoring({int interval = 1000})
  void stopMonitoring()
  Stream<MemoryUsage> get memoryUsageStream
  void dispose()
}
```

### 4.3 方法说明

#### getMemoryUsage({bool simulate = false})

**功能**: 获取内存使用状态。
**参数**:
- `simulate`: `bool` - 是否使用模拟数据
**返回值**: `Future<MemoryUsage>` - 内存使用状态

**示例**:

```dart
final memoryMonitor = MemoryMonitorService();
final memoryUsage = await memoryMonitor.getMemoryUsage();
print('内存使用率: ${memoryUsage.memoryUsagePercent}%');
print('可用内存: ${memoryUsage.availableMemory} 字节');
```

#### getMemoryDetails({bool simulate = false})

**功能**: 获取内存详细信息。
**参数**:
- `simulate`: `bool` - 是否使用模拟数据
**返回值**: `Future<MemoryDetails>` - 内存详细信息

**示例**:

```dart
final memoryDetails = await memoryMonitor.getMemoryDetails();
print('物理内存: ${memoryDetails.physicalMemory} 字节');
print('虚拟内存: ${memoryDetails.virtualMemory} 字节');
```

## 5. MemoryCleanupService

### 5.1 说明

内存清理服务，用于清理系统内存、优化内存分配和整理内存碎片。
### 5.2 类定义
```dart
class MemoryCleanupService {
  // 构造函数
  MemoryCleanupService()

  // 方法
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level, {bool simulate = false})
  Future<MemoryOptimizationResult> optimizeMemoryAllocation({bool simulate = false})
  Future<MemoryDefragResult> defragMemory({bool simulate = false})
  Future<void> setScheduledCleanup(ScheduledCleanupSettings settings)
  Future<ScheduledCleanupSettings> getScheduledCleanupSettings()
  Future<List<MemoryCleanupResult>> getCleanupHistory({int limit = 10})
}
```

### 5.3 方法说明

#### cleanupMemory(CleanupLevel level, {bool simulate = false})

**功能**: 清理内存。
**参数**:
- `level`: `CleanupLevel` - 清理级别
- `simulate`: `bool` - 是否使用模拟数据
**返回值**: `Future<MemoryCleanupResult>` - 内存清理结果

**示例**:

```dart
final cleanupService = MemoryCleanupService();
final result = await cleanupService.cleanupMemory(CleanupLevel.deep);
print('释放内存: ${result.freedMemory} 字节');
print('清理状态: ${result.success ? '成功' : '失败'}');
```

## 6. SystemCleaner

### 6.1 说明

系统清理服务，用于清理系统垃圾文件和优化磁盘空间。
### 6.2 类定义
```dart
class SystemCleaner {
  // 工厂构造函数，实现单例模式
  factory SystemCleaner()

  // 方法
  Future<void> initialize()
  void setProgressCallback(void Function(double) callback)
  Future<List<JunkFile>> scanJunkFiles(List<JunkType> junkTypes)
  Future<CleanupResult> cleanupJunkFiles(List<JunkFile> junkFiles)
  Future<CleanupResult> emptyRecycleBin()
  Future<DiskUsage> getDiskUsage(String driveLetter)
  Future<List<LargeFile>> findLargeFiles(String driveLetter, {int minSizeBytes = 100000000})
  Future<void> close()
}
```

### 6.3 方法说明

#### scanJunkFiles(List<JunkType> junkTypes)

**功能**: 扫描垃圾文件。
**参数**:
- `junkTypes`: `List<JunkType>` - 垃圾文件类型列表
**返回值**: `Future<List<JunkFile>>` - 垃圾文件列表

**示例**:

```dart
final systemCleaner = SystemCleaner();
final junkFiles = await systemCleaner.scanJunkFiles([JunkType.temporaryFiles, JunkType.cacheFiles]);
print('找到垃圾文件数量: ${junkFiles.length}');
```

#### cleanupJunkFiles(List<JunkFile> junkFiles)

**功能**: 清理垃圾文件。
**参数**:
- `junkFiles`: `List<JunkFile>` - 要清理的垃圾文件列表
**返回值**: `Future<CleanupResult>` - 清理结果

**示例**:

```dart
final result = await systemCleaner.cleanupJunkFiles(junkFiles);
print('释放空间: ${result.freedSpace} 字节');
print('成功清理: ${result.successCount} 个文件');
```

## 7. LogManager

### 7.1 说明

日志管理服务，用于统一管理系统日志记录。
### 7.2 类定义
```dart
class LogManager {
  // 构造函数
  LogManager()

  // 方法
  Future<void> logInfo(String message, String tag)
  Future<void> logError(String message, String tag)
}
```

### 7.3 方法说明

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

## 8. 服务使用最佳实践
### 8.1 单例模式

大部分服务类都实现了单例模式，使用工厂构造函数获取实例：

```dart
// 正确使用方式
final performanceMonitor = PerformanceMonitor();
final systemCleaner = SystemCleaner();
```

### 8.2 资源管理

服务类提供了资源释放方法，用于释放资源，避免内存泄漏：
```dart
// 在组件销毁时调用
@override
void dispose() {
  performanceMonitor.close();
  memoryMonitor.dispose();
  super.dispose();
}
```

### 8.3 流订阅管理

对于返回 Stream 的方法，应正确管理订阅：

```dart
StreamSubscription? _cpuSubscription;

// 订阅流
_cpuSubscription = performanceMonitor.cpuDataStream.listen((data) {
  // 处理CPU性能数据
});

// 取消订阅
_cpuSubscription?.cancel();
```

## 9. 跨平台兼容性
所有服务都实现了跨平台兼容性，使用条件编译处理不同平台的实现：

```dart
if (Platform.isWindows) {
  // Windows 特定实现
} else {
  // 非 Windows 平台默认实现
}
```

## 10. 错误处理

所有服务方法都包含错误处理，确保在发生异常时返回合理的默认值，不会导致应用崩溃：
```dart
try {
  // 实现逻辑
} catch (e) {
  // 错误处理
  return defaultValue;
}
```

## 11. 版本兼容性
| API 版本 | 支持的 SysMaster-Pro 版本 |
| -------- | ------------------------- |
| 1.2.0    | 1.0.17 及以上           |
| 1.1.0    | 1.0.13 及以上           |
| 1.0.0    | 1.1.0+1 及以上           |

## 12. 变更记录

| 版本  | 日期       | 变更内容                        |
| ----- | ---------- | ------------------------------- |
| 1.2.0 | 2026-01-10 | 更新API文档，添加新服务类，更新接口定义，确保与代码实现一致 |
| 1.1.0 | 2026-01-09 | 更新API文档，添加SettingsService，修改PerformanceMonitor定义 |
| 1.0.0 | 2025-12-31 | 初始版本，包含核心服务API文档 |

## 13. 联系方式

如有 API 相关问题或建议，请通过以下方式反馈：
- **GitHub Issues**: [https://github.com/sutchan/SysMaster-Pro/issues](https://github.com/sutchan/SysMaster-Pro/issues)
- **电子邮件**: dev@sysmaster.pro

## 14. 许可证
本 API 文档使用 [MIT 许可证](https://opensource.org/licenses/MIT) 发布。
---

**SysMaster-Pro API 文档** - 让开发更简单、更高效！