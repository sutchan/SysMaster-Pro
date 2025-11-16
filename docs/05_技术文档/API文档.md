# API文档

**版本信息**: v1.0.0
**更新日期**: 2024-10-21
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
  /// 开始性能监控
  void startMonitoring({Duration? interval});
  
  /// 停止性能监控
  void stopMonitoring();
  
  /// 获取当前性能指标
  Future<PerformanceMetrics> getCurrentMetrics();
  
  /// 获取历史性能数据
  Future<List<PerformanceMetrics>> getMetricsHistory({
    DateTime? startTime,
    DateTime? endTime,
    int? limit,
  });
  
  /// 添加性能数据监听器
  void addMetricsListener(MetricsListener listener);
  
  /// 移除性能数据监听器
  void removeMetricsListener(MetricsListener listener);
}
```

#### 2.1.3 MemoryOptimizer

```dart
/// 内存优化类
class MemoryOptimizer {
  /// 内存清理模式枚举
  enum CleanMode {
    standard, // 标准清理
    deep,     // 深度清理
    custom,   // 自定义清理
  }
  
  /// 分析当前内存使用情况
  Future<MemoryInfo> analyzeMemory();
  
  /// 清理内存
  Future<int> cleanMemory(CleanMode mode, {List<String>? targetApps});
  
  /// 整理内存碎片
  Future<void> defragmentMemory();
  
  /// 获取内存使用历史记录
  Future<List<MemoryInfo>> getMemoryHistory(int days);
}
```

#### 2.1.4 SystemCleaner

```dart
/// 系统清理类
class SystemCleaner {
  /// 垃圾文件类型枚举
  enum JunkType {
    temp,       // 临时文件
    cache,      // 缓存文件
    logs,       // 日志文件
    browser,    // 浏览器数据
    uninstall,  // 卸载残留
    all,        // 所有类型
  }
  
  /// 扫描系统垃圾文件
  Stream<ScanProgress> scanForJunk({List<JunkType>? types});
  
  /// 清理指定的垃圾文件
  Future<CleanupResult> cleanJunk(List<FileInfo> files);
  
  /// 获取清理历史记录
  Future<List<CleanupHistory>> getCleanupHistory();
  
  /// 预定义清理方案
  Future<CleanupResult> runPredefinedCleanup(String profileName);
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
  
  /// 设置进程优先级
  Future<bool> setProcessPriority(int pid, ProcessPriority priority);
  
  /// 监控进程
  void monitorProcess(int pid, ProcessMonitorCallback callback);
}
```

#### 2.1.6 NetworkMonitor

```dart
/// 网络监控类
class NetworkMonitor {
  /// 开始网络监控
  void startMonitoring();
  
  /// 停止网络监控
  void stopMonitoring();
  
  /// 获取当前网络统计信息
  Future<NetworkStats> getNetworkStats();
  
  /// 获取活动连接列表
  Future<List<ConnectionInfo>> getActiveConnections();
  
  /// 获取应用程序网络使用情况
  Future<List<AppNetworkUsage>> getAppNetworkUsage();
  
  /// 设置网络监控回调
  void setNetworkStatsCallback(NetworkStatsCallback callback);
}
```

### 2.2 辅助工具类

#### 2.2.1 ConfigManager

```dart
/// 配置管理类
class ConfigManager {
  /// 保存配置
  Future<bool> saveConfig(String key, dynamic value);
  
  /// 读取配置
  Future<T?> getConfig<T>(String key);
  
  /// 删除配置
  Future<bool> removeConfig(String key);
  
  /// 导出所有配置
  Future<Map<String, dynamic>> exportConfig();
  
  /// 导入配置
  Future<bool> importConfig(Map<String, dynamic> config);
}
```

#### 2.2.2 PermissionUtils

```dart
/// 权限管理工具类
class PermissionUtils {
  /// 检查是否有指定权限
  Future<bool> checkPermission(PermissionType permission);
  
  /// 请求指定权限
  Future<PermissionResult> requestPermission(PermissionType permission);
  
  /// 检查并请求所需权限
  Future<Map<PermissionType, PermissionResult>> checkAndRequestPermissions(
    List<PermissionType> permissions,
  );
}
```

#### 2.2.3 LogManager

```dart
/// 日志管理类
class LogManager {
  /// 日志级别枚举
  enum LogLevel {
    debug,
    info,
    warning,
    error,
    critical,
  }
  
  /// 设置日志级别
  void setLogLevel(LogLevel level);
  
  /// 记录调试日志
  void logDebug(String message, {String? module});
  
  /// 记录信息日志
  void logInfo(String message, {String? module});
  
  /// 记录警告日志
  void logWarning(String message, {String? module, dynamic error});
  
  /// 记录错误日志
  void logError(String message, {String? module, dynamic error, StackTrace? stackTrace});
  
  /// 记录严重错误日志
  void logCritical(String message, {String? module, dynamic error, StackTrace? stackTrace});
}
```

## 3. 命令行接口(CLI)

SysMaster-Pro 提供了命令行接口，方便通过脚本或命令行工具调用核心功能。

### 3.1 基本用法

```bash
# 基本格式
sysmaster [命令] [选项]
```

### 3.2 常用命令

#### 3.2.1 内存优化

```bash
# 执行内存清理
sysmaster memory clean [--mode=standard|deep|custom] [--target=<应用列表>]

# 分析内存使用情况
sysmaster memory analyze

# 整理内存碎片
sysmaster memory defragment
```

#### 3.2.2 系统清理

```bash
# 扫描垃圾文件
sysmaster cleanup scan [--types=temp,cache,logs]

# 清理垃圾文件
sysmaster cleanup clean [--types=all] [--dry-run]

# 执行预定义清理方案
sysmaster cleanup profile --name=<方案名>
```

#### 3.2.3 性能监控

```bash
# 获取当前性能指标
sysmaster performance current

# 开始性能监控
sysmaster performance monitor --duration=<秒> --interval=<秒>

# 获取性能历史数据
sysmaster performance history --days=<天数>
```

#### 3.2.4 进程管理

```bash
# 列出所有进程
sysmaster process list

# 终止进程
sysmaster process kill <pid> [--force]

# 设置进程优先级
sysmaster process priority <pid> <low|normal|high|realtime>
```

#### 3.2.5 网络监控

```bash
# 获取网络统计信息
sysmaster network stats

# 列出活动连接
sysmaster network connections

# 获取应用网络使用情况
sysmaster network apps
```

#### 3.2.6 系统信息

```bash
# 获取系统信息
sysmaster system info

# 获取硬件信息
sysmaster system hardware

# 获取已安装软件列表
sysmaster system software
```

### 3.3 通用选项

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
