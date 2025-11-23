# API文档

**版本信息**: v1.0.3
**更新日期**: 2025-11-15
**文档作者**: Sut

## 1. API概述

SysMaster-Pro 提供了多种API接口，包括本地API、命令行接口(CLI)和HTTP REST API，以满足不同使用场景的需求。本文档详细说明这些API的使用方法、参数和返回值。

## 2. 本地API

本地API是SysMaster-Pro内部组件之间通信的接口，也可供第三方插件使用。

### 2.1 核心模块API

#### 2.1.1 SystemInfoManager

```dart
/// 系统信息管理类
class SystemInfoManager {
  /// 获取系统基本信息
  Future<SystemInfo> getSystemInfo();
  
  /// 获取硬件信息
  Future<HardwareInfo> getHardwareInfo();
  
  /// 获取操作系统信息
  Future<OSInfo> getOSInfo();
  
  /// 获取已安装软件列表
  Future<List<SoftwareInfo>> getInstalledSoftware();
}
```

#### 2.1.2 PerformanceMonitor

```dart
/// 性能监控类
class PerformanceMonitor {
  /// 初始化性能监控器
  Future<void> initialize();
  
  /// 检查性能监控器是否已初始化
  bool get isInitialized;
  
  /// 开始性能监控
  void startMonitoring({Duration? interval});
  
  /// 停止性能监控
  void stopMonitoring();
  
  /// 获取当前性能数据
  SystemPerformanceData getCurrentPerformanceData();
  
  /// 获取性能历史数据
  List<SystemPerformanceData> getPerformanceHistory();
  
  /// 获取性能警报流
  Stream<PerformanceAlert> get alertStream;
  
  /// 获取性能警报历史
  List<PerformanceAlert> getAlertHistory();
  
  /// 获取活动警报
  List<PerformanceAlert> getActiveAlerts();
  
  /// 设置性能警报配置
  void setAlertConfig(PerformanceAlertConfig config);
}
```

#### 2.1.3 MemoryCleaner

```dart
/// 内存清理类
class MemoryCleaner {
  /// 内存清理级别枚举
  enum MemoryCleanLevel { light, normal, aggressive }
  
  /// 清理类型枚举
  enum CleanupType {
    fileSystemCache,
    systemServicesCache,
    processWorkingSet,
    pageFile,
    tempFiles,
  }
  
  /// 分析当前内存使用情况
  Future<MemoryInfo> analyzeMemory();
  
  /// 清理内存
  Future<MemoryCleanupResult> cleanMemory(
    MemoryCleanLevel level, {
    List<CleanupType>? types,
    List<String>? targetApps,
  });
  
  /// 获取内存清理历史记录
  Future<List<MemoryCleanupResult>> getCleanupHistory();
  
  /// 设置定时清理配置
  void setScheduledCleanupConfig(ScheduledCleanupConfig config);
  
  /// 启动定时清理
  void startScheduledCleanup();
  
  /// 停止定时清理
  void stopScheduledCleanup();
  
  /// 智能清理策略
  Future<MemoryCleanupResult> performSmartCleanup();
}
```

#### 2.1.4 SystemOptimizer

```dart
/// 系统优化类
class SystemOptimizer {
  /// CPU优化结果类
  class CpuOptimizationResult {
    final bool success;
    final int optimizedProcesses;
    final List<String> failedProcesses;
  }
  
  /// 磁盘清理结果类
  class DiskCleanupResult {
    final bool success;
    final int cleanedFiles;
    final int freedSpaceMB;
    final List<String> cleanedPaths;
  }
  
  /// 优化CPU使用
  Future<CpuOptimizationResult> optimizeCpuUsage();
  
  /// 清理磁盘空间
  Future<DiskCleanupResult> cleanupDiskSpace();
  
  /// 优化启动项
  Future<void> optimizeStartupItems();
  
  /// 优化系统服务
  Future<void> optimizeSystemServices();
  
  /// 优化网络设置
  Future<void> optimizeNetworkSettings();
}
```

#### 2.1.5 ProcessManager

```dart
/// 进程管理类
class ProcessManager {
  /// 获取当前所有进程
  Future<List<ProcessInfo>> getAllProcesses();
  
  /// 获取特定进程信息
  Future<ProcessInfo> getProcessInfo(int pid);
  
  /// 终止进程
  Future<bool> terminateProcess(int pid, {bool force = false});
  
  /// 强制终止进程
  Future<bool> forceTerminateProcess(int pid);
  
  /// 设置进程优先级
  Future<bool> setProcessPriority(int pid, ProcessPriority priority);
  
  /// 获取运行中的进程
  Future<List<ProcessInfo>> getRunningProcesses();
}
```

#### 2.1.6 NetworkMonitor

```dart
/// 网络监控类
class NetworkMonitor {
  /// 初始化网络监控
  Future<void> initialize();
  
  /// 开始网络监控
  void startMonitoring({int updateInterval = 1000});
  
  /// 停止网络监控
  void stopMonitoring();
  
  /// 获取当前网络状态
  Map<String, dynamic> getCurrentStatus();
  
  /// 获取网络接口列表
  List<NetworkInterface> getNetworkInterfaces();
  
  /// 获取下载速度（字节/秒）
  double getDownloadSpeed();
  
  /// 获取上传速度（字节/秒）
  double getUploadSpeed();
  
  /// 获取总下载量（字节）
  int getTotalDownload();
  
  /// 获取总上传量（字节）
  int getTotalUpload();
  
  /// 检查网络连接状态
  Future<bool> checkNetworkConnection();
  
  /// 获取DNS服务器信息
  Future<List<String>> getDnsServers();
  
  /// 设置网络状态变化回调
  void set onNetworkStatusChanged(Function(Map<String, dynamic>)? callback);
}
```

### 2.2 辅助工具类

#### 2.2.1 ConfigManager

```dart
/// 配置管理类
class ConfigManager {
  /// 初始化配置管理器
  Future<void> initialize();
  
  /// 获取配置值
  T? getValue<T>(String key);
  
  /// 设置配置值
  Future<void> setValue<T>(String key, T value);
  
  /// 删除配置项
  Future<void> removeValue(String key);
  
  /// 检查配置项是否存在
  bool hasKey(String key);
  
  /// 清除所有配置
  Future<void> clear();
  
  /// 保存配置到文件
  Future<void> save();
  
  /// 从文件加载配置
  Future<void> load();
}
```

#### 2.2.2 PermissionUtils

```dart
/// 权限工具类
class PermissionUtils {
  /// 检查管理员权限
  static Future<bool> isAdmin();
  
  /// 请求管理员权限
  static Future<bool> requestAdminRights();
  
  /// 检查特定权限
  static Future<bool> checkPermission(PermissionType type);
  
  /// 请求特定权限
  static Future<bool> requestPermission(PermissionType type);
}
```

#### 2.2.3 LogManager

```dart
/// 日志管理类
class LogManager {
  /// 日志级别枚举
  enum LogLevel { debug, info, warning, error, critical }
  
  /// 初始化日志管理器
  Future<void> initialize();
  
  /// 记录调试日志
  void debug(String message, {String? tag});
  
  /// 记录信息日志
  void info(String message, {String? tag});
  
  /// 记录警告日志
  void warning(String message, {String? tag});
  
  /// 记录错误日志
  void error(String message, {Object? error, StackTrace? stackTrace});
  
  /// 记录严重错误日志
  void critical(String message, {Object? error, StackTrace? stackTrace});
  
  /// 获取日志历史
  Future<List<LogEntry>> getLogHistory({
    LogLevel? minLevel,
    DateTime? startTime,
    DateTime? endTime,
    int? limit,
  });
  
  /// 设置日志级别
  void setLogLevel(LogLevel level);
  
  /// 添加日志监听器
  void addLogListener(LogListener listener);
  
  /// 移除日志监听器
  void removeLogListener(LogListener listener);
  
  /// 清除日志
  Future<void> clearLogs();
}
```

#### 2.2.4 UpdateManager

```dart
/// 更新管理类
class UpdateManager {
  /// 初始化更新管理器
  Future<void> initialize();
  
  /// 检查更新
  Future<UpdateInfo?> checkForUpdates();
  
  /// 下载更新
  Future<DownloadResult> downloadUpdate(UpdateInfo updateInfo);
  
  /// 安装更新
  Future<bool> installUpdate(String updateFilePath);
  
  /// 获取当前版本信息
  VersionInfo getCurrentVersion();
  
  /// 设置自动更新
  void setAutoUpdate(bool enabled);
  
  /// 获取更新历史
  Future<List<UpdateHistory>> getUpdateHistory();
}
```

#### 2.2.5 BackupManager

```dart
/// 备份管理类
class BackupManager {
  /// 创建备份
  Future<BackupResult> createBackup({
    List<String>? paths,
    BackupType? type,
    String? destination,
  });
  
  /// 恢复备份
  Future<bool> restoreBackup(String backupPath);
  
  /// 列出所有备份
  Future<List<BackupInfo>> listBackups();
  
  /// 删除备份
  Future<bool> deleteBackup(String backupId);
  
  /// 设置自动备份
  void setAutoBackupConfig(AutoBackupConfig config);
  
  /// 启动自动备份
  void startAutoBackup();
  
  /// 停止自动备份
  void stopAutoBackup();
}
```

## 3. 数据模型

### 3.1 系统信息模型

```dart
/// 系统信息
class SystemInfo {
  final String computerName;
  final String osName;
  final String osVersion;
  final String osArchitecture;
  final int totalMemoryMB;
  final int freeMemoryMB;
  final String processorInfo;
  final int processorCount;
  final DateTime bootTime;
}

/// 硬件信息
class HardwareInfo {
  final String motherboard;
  final String biosVersion;
  final List<DiskInfo> disks;
  final List<GraphicsCard> graphicsCards;
  final List<NetworkAdapter> networkAdapters;
}

/// 操作系统信息
class OSInfo {
  final String name;
  final String version;
  final String buildNumber;
  final String architecture;
  final String language;
  final DateTime installDate;
  final DateTime lastBootTime;
}

/// 软件信息
class SoftwareInfo {
  final String name;
  final String version;
  final String publisher;
  final DateTime installDate;
  final int sizeMB;
  final String installPath;
}
```

### 3.2 性能监控模型

```dart
/// 系统性能数据
class SystemPerformanceData {
  final DateTime timestamp;
  final double cpuUsage;
  final int memoryUsageMB;
  final double memoryUsagePercent;
  final int totalMemoryMB;
  final List<ProcessPerformance> processes;
  final List<DiskPerformance> disks;
  final List<NetworkPerformance> networks;
}

/// 进程性能数据
class ProcessPerformance {
  final int pid;
  final String name;
  final double cpuUsage;
  final int memoryUsageMB;
  final double memoryUsagePercent;
  final int threadCount;
  final int handleCount;
  final DateTime startTime;
}

/// 磁盘性能数据
class DiskPerformance {
  final String driveLetter;
  final double readRateMBps;
  final double writeRateMBps;
  final double totalReadRateMBps;
  final double totalWriteRateMBps;
  final double queueLength;
  final int freeSpaceMB;
  final int totalSpaceMB;
}

/// 网络性能数据
class NetworkPerformance {
  final String adapterName;
  final double downloadRateMBps;
  final double uploadRateMBps;
  final int totalDownloadMB;
  final int totalUploadMB;
  final bool isConnected;
}

/// 性能警报
class PerformanceAlert {
  final String id;
  final String title;
  final String description;
  final AlertLevel level;
  final DateTime timestamp;
  final bool isActive;
  final Map<String, dynamic> details;
}

/// 警报级别
enum AlertLevel { info, warning, error, critical }

/// 性能警报配置
class PerformanceAlertConfig {
  final double cpuThreshold;
  final double memoryThreshold;
  final double diskQueueThreshold;
  final Duration alertCooldown;
}
```

### 3.3 内存清理模型

```dart
/// 内存信息
class MemoryInfo {
  final int totalMemoryMB;
  final int availableMemoryMB;
  final int usedMemoryMB;
  final double usagePercent;
  final Map<String, int> processMemoryUsage;
  final List<MemoryRegion> memoryRegions;
}

/// 内存区域
class MemoryRegion {
  final String name;
  final int sizeMB;
  final String type;
  final bool isFree;
}

/// 内存清理结果
class MemoryCleanupResult {
  final bool success;
  final int freedMemoryMB;
  final int freedMemoryPercent;
  final List<CleanupDetail> details;
  final DateTime timestamp;
  final MemoryCleanLevel level;
  final List<CleanupType> types;
}

/// 清理详情
class CleanupDetail {
  final CleanupType type;
  final int freedMemoryMB;
  final bool success;
  final String? errorMessage;
}

/// 清理类型
enum CleanupType {
  fileSystemCache,
  systemServicesCache,
  processWorkingSet,
  pageFile,
  tempFiles,
}

/// 内存清理级别
enum MemoryCleanLevel { light, normal, aggressive }

/// 定时清理配置
class ScheduledCleanupConfig {
  final bool enabled;
  final MemoryCleanLevel level;
  final List<CleanupType> types;
  final Duration interval;
  final TimeOfDay? timeOfDay;
}
```

### 3.4 系统优化模型

```dart
/// CPU优化结果
class CpuOptimizationResult {
  final bool success;
  final int optimizedProcesses;
  final List<String> failedProcesses;
}

/// 磁盘清理结果
class DiskCleanupResult {
  final bool success;
  final int cleanedFiles;
  final int freedSpaceMB;
  final List<String> cleanedPaths;
}

/// 启动项信息
class StartupItem {
  final String name;
  final String path;
  final bool isEnabled;
  final String publisher;
  final String command;
  final String arguments;
}

/// 系统服务信息
class SystemService {
  final String name;
  final String displayName;
  final bool isRunning;
  final ServiceStartType startType;
  final String description;
}

/// 服务启动类型
enum ServiceStartType { auto, demand, disabled }
```

### 3.5 进程管理模型

```dart
/// 进程信息
class ProcessInfo {
  final int pid;
  final String name;
  final String path;
  final int memoryUsageMB;
  final double cpuUsage;
  final int threadCount;
  final int handleCount;
  final DateTime startTime;
  final ProcessPriority priority;
  final bool is64Bit;
  final String? parentProcessName;
}

/// 进程优先级
enum ProcessPriority { idle, low, normal, high, realTime }
```

### 3.6 网络监控模型

```dart
/// 网络接口
class NetworkInterface {
  final String name;
  final String description;
  final String type;
  final bool isActive;
  final String? ipAddress;
  final String? subnetMask;
  final String? gateway;
  final List<String> dnsServers;
  final double downloadSpeed;
  final double uploadSpeed;
  final long totalDownload;
  final long totalUpload;
}

/// 网络状态
class NetworkStatus {
  final bool isConnected;
  final String connectionType;
  final String? ssid;
  final int signalStrength;
  final String? ipAddress;
  final DateTime timestamp;
}
```

## 4. 命令行接口(CLI)

SysMaster-Pro 提供了命令行接口，方便通过脚本或命令行工具调用核心功能。

### 4.1 基本用法

```bash
# 基本格式
sysmaster [命令] [选项]
```

### 4.2 常用命令

#### 4.2.1 内存优化

```bash
# 执行内存清理
sysmaster memory clean [--mode=standard|deep|custom] [--target=<应用列表>]

# 分析内存使用情况
sysmaster memory analyze

# 整理内存碎片
sysmaster memory defragment
```

#### 4.2.2 系统清理

```bash
# 扫描垃圾文件
sysmaster cleanup scan [--types=temp,cache,logs]

# 清理垃圾文件
sysmaster cleanup clean [--types=all] [--dry-run]

# 执行预定义清理方案
sysmaster cleanup profile --name=<方案名>
```

#### 4.2.3 性能监控

```bash
# 获取当前性能指标
sysmaster performance current

# 开始性能监控
sysmaster performance monitor --duration=<秒> --interval=<秒>

# 获取性能历史数据
sysmaster performance history --days=<天数>
```

#### 4.2.4 进程管理

```bash
# 列出所有进程
sysmaster process list

# 终止进程
sysmaster process kill <pid> [--force]

# 设置进程优先级
sysmaster process priority <pid> <low|normal|high|realtime>
```

#### 4.2.5 网络监控

```bash
# 获取网络统计信息
sysmaster network stats

# 列出活动连接
sysmaster network connections

# 获取应用网络使用情况
sysmaster network apps
```

#### 4.2.6 系统信息

```bash
# 获取系统信息
sysmaster system info

# 获取硬件信息
sysmaster system hardware

# 获取已安装软件列表
sysmaster system software
```

### 4.3 通用选项

```bash
--help, -h            # 显示帮助信息
--version, -v         # 显示版本信息
--output, -o <格式>    # 输出格式 (text, json, csv)
--log-level <级别>    # 日志级别 (debug, info, warning, error)
--silent              # 静默模式，不输出除错误外的信息
```

## 4. HTTP REST API

SysMaster-Pro 提供了HTTP REST API，允许通过网络远程调用系统功能。

### 4.1 认证方式

API使用API密钥进行认证，在每个请求的Authorization头中提供：

```
Authorization: Bearer <API密钥>
```

### 4.2 基础URL

```
http://localhost:8080/api/v1/
```

### 4.3 主要API端点

#### 4.3.1 系统信息

```
GET /system/info
返回系统基本信息
```

**响应示例：**
```json
{
  "status": "success",
  "data": {
    "os": "Windows 10 Pro",
    "version": "10.0.19045",
    "architecture": "x64",
    "uptime": 3600
  }
}
```

#### 4.3.2 性能监控

```
GET /performance/current
返回当前性能指标
```

**响应示例：**
```json
{
  "status": "success",
  "data": {
    "cpuUsage": 45.2,
    "memoryUsage": 72.5,
    "diskUsage": 68.3,
    "network": {
      "downloadSpeed": 12.5,
      "uploadSpeed": 2.3
    },
    "timestamp": "2024-10-21T10:30:00Z"
  }
}
```

#### 4.3.3 内存优化

```
POST /memory/clean
参数: {"mode": "standard"}
执行内存清理
```

**响应示例：**
```json
{
  "status": "success",
  "data": {
    "freedMemory": 1536,
    "memoryBefore": 7800,
    "memoryAfter": 6264,
    "timestamp": "2024-10-21T10:35:00Z"
  }
}
```

#### 4.3.4 进程管理

```
GET /processes
返回进程列表
```

**响应示例：**
```json
{
  "status": "success",
  "data": [
    {
      "pid": 1234,
      "name": "chrome.exe",
      "cpuUsage": 15.2,
      "memoryUsage": 512,
      "path": "C:\\Program Files\\Google\\Chrome\\chrome.exe"
    },
    // 更多进程...
  ],
  "total": 150
}
```

```
DELETE /processes/{pid}
终止指定进程
```

**响应示例：**
```json
{
  "status": "success",
  "message": "Process terminated successfully"
}
```

#### 4.3.5 配置管理

```
GET /config
获取所有配置
```

```
PUT /config/{key}
更新指定配置
```

```
POST /config/export
导出配置
```

```
POST /config/import
导入配置
```

## 5. COM接口

SysMaster-Pro 提供了COM接口，方便在Windows平台上与其他应用程序集成。

### 5.1 接口注册

```
ProgID: SysMasterPro.Application
```

### 5.2 主要接口

```
ISysMasterApplication
ISystemInfoManager
IPerformanceMonitor
IMemoryOptimizer
ISystemCleaner
IProcessManager
```

### 5.3 使用示例

#### C# 示例

```csharp
// 添加引用: com.sysmasterpro
using SysMasterPro;

var app = new SysMasterPro.Application();
var memoryOptimizer = app.MemoryOptimizer;

// 执行内存清理
var freedMemory = memoryOptimizer.CleanMemory(CleanMode.Standard);
Console.WriteLine($"释放了 {freedMemory} MB 内存");
```

#### VB.NET 示例

```vbnet
' 添加引用: com.sysmasterpro
Dim app As New SysMasterPro.Application
Dim memoryOptimizer = app.MemoryOptimizer

' 执行内存清理
Dim freedMemory = memoryOptimizer.CleanMemory(CleanMode.Standard)
Console.WriteLine($"释放了 {freedMemory} MB 内存")
```

## 6. 插件开发API

SysMaster-Pro 提供了插件开发API，允许第三方开发者扩展系统功能。

### 6.1 插件接口

```dart
/// 插件接口
abstract class SysMasterPlugin {
  /// 插件信息
  PluginInfo get info;
  
  /// 初始化插件
  Future<bool> initialize(PluginContext context);
  
  /// 插件启动
  Future<void> start();
  
  /// 插件停止
  Future<void> stop();
  
  /// 卸载插件
  Future<void> unload();
  
  /// 处理命令
  Future<dynamic> handleCommand(String command, Map<String, dynamic>? parameters);
}
```

### 6.2 PluginContext

```dart
/// 插件上下文，提供插件访问核心功能的接口
class PluginContext {
  /// 获取核心服务
  T getService<T>();
  
  /// 注册UI组件
  void registerUIComponent(String id, WidgetBuilder builder);
  
  /// 注册命令
  void registerCommand(String name, CommandHandler handler);
  
  /// 显示通知
  void showNotification(String title, String message, {NotificationType type});
  
  /// 获取配置
  T? getConfig<T>(String key, {T? defaultValue});
  
  /// 保存配置
  Future<void> saveConfig(String key, dynamic value);
}
```

### 6.3 插件开发示例

```dart
class ExamplePlugin implements SysMasterPlugin {
  late PluginContext _context;
  
  @override
  PluginInfo get info => PluginInfo(
    id: 'com.example.myplugin',
    name: '示例插件',
    version: '1.0.0',
    description: '一个SysMaster-Pro示例插件',
    author: '示例作者',
  );
  
  @override
  Future<bool> initialize(PluginContext context) async {
    _context = context;
    return true;
  }
  
  @override
  Future<void> start() async {
    _context.registerUIComponent('example_widget', (context) => ExampleWidget());
    _context.registerCommand('example_command', _handleCommand);
    _context.showNotification('示例插件', '插件已启动', type: NotificationType.info);
  }
  
  Future<dynamic> _handleCommand(Map<String, dynamic>? parameters) async {
    // 处理命令逻辑
    return {'success': true, 'message': '命令执行成功'};
  }
  
  @override
  Future<void> stop() async {
    // 清理资源
  }
  
  @override
  Future<void> unload() async {
    // 卸载清理
  }
}
```

---

**最后更新时间**: 2024-10-21
