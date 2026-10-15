# 模块详细设计规范

**文档版本**: 1.8.166
**更新日期**: 2026-10-15
**作者**: Sut
**对应应用版本**: 1.8.166

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；行为契约（openspec spec + 验证清单）不变，v2.0 切换后本规范按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

> ⚠️ **勘误（2026-10-05）**：本文档为 2026-10-01 重构前的模块设计记录。原 `lib/modules/` 目录已移除，模块逻辑下沉至 `lib/screens/`（页面 UI）与 `lib/services/`（业务逻辑）。下文各模块「文件路径」为重构前记录，当前精确归属以代码为准；模块设计原则（单一职责、不可变模型、明确依赖、测试契约）仍然有效。

## 1. 内存清理模块（MemoryCleaner）
### 1.1 模块概述
- **功能**: 优化 Windows 系统内存使用，释放被占用的物理内存，提高系统性能
- **文件路径**: `lib/modules/memory_cleanup_service.dart`、`lib/modules/memory_cleanup_impl.dart`
- **依赖模块**: 无
- **核心类**: `MemoryMonitorService`、`MemoryCleanupService`、`MemoryOptimizerService`
### 1.2 数据模型
#### 1.2.1 清理级别枚举
```dart
enum CleanupLevel {
  light,  // 轻量级清理
  medium, // 中级清理
  deep,   // 深度清理
}
```
#### 1.2.2 内存使用状态模型
```dart
class MemoryUsage {
  final int totalMemory;         // 总物理内存
  final int availableMemory;     // 可用物理内存
  final int usedMemory;          // 已使用内存
  final int cachedMemory;        // 缓存内存
  final int bufferMemory;        // 缓冲区内存
  final int swapTotal;           // 总虚拟内存
  final int swapUsed;            // 已使用虚拟内存
  final double memoryUsagePercent; // 内存使用率
  final double swapUsagePercent;   // 虚拟内存使用率
}
```
#### 1.2.3 内存清理结果模型
```dart
class MemoryCleanupResult {
  final bool success;              // 清理是否成功
  final int freedMemory;           // 释放的内存大小
  final int beforeCleanupAvailable; // 清理前可用内存
  final int afterCleanupAvailable;  // 清理后可用内存
  final String message;            // 清理结果消息
  final DateTime startTime;        // 清理开始时间
  final DateTime endTime;          // 清理结束时间
  final CleanupLevel level;        // 清理级别
}
```
#### 1.2.4 内存优化结果模型
```dart
class MemoryOptimizationResult {
  final bool success;              // 优化是否成功
  final String optimizationType;   // 优化类型
  final String message;            // 优化结果消息
  final List<String> changesMade;  // 所做的更改
  final DateTime startTime;        // 优化开始时间
  final DateTime endTime;          // 优化结束时间
}
```
#### 1.2.5 内存碎片整理结果模型
```dart
class MemoryDefragResult {
  final bool success;              // 碎片整理是否成功
  final int fragmentedMemoryBefore; // 整理前碎片内存
  final int fragmentedMemoryAfter;  // 整理后碎片内存
  final int defragmentedMemory;     // 整理的碎片内存
  final String message;            // 碎片整理结果消息
  final DateTime startTime;        // 整理开始时间
  final DateTime endTime;          // 整理结束时间
}
```
### 1.3 核心服务
#### 1.3.1 内存监控服务（MemoryMonitorService）
- **功能**: 监控系统内存使用状态
- **核心方法**:
  ```dart
  Future<MemoryUsage> getMemoryUsage() async // 获取内存使用状态
  Future<MemoryDetails> getMemoryDetails() async // 获取内存详细信息
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage() async // 获取进程内存使用列表
  void startMonitoring({int interval = 1000}) // 开始内存监控
  void stopMonitoring() // 停止内存监控
  Stream<MemoryUsage> get memoryUsageStream // 获取内存使用状态流
  ```
#### 1.3.2 内存清理服务（MemoryCleanupService）
- **功能**: 执行系统内存清理操作
- **核心方法**:
  ```dart
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level, {bool simulate = false}) async // 清理内存
  Future<MemoryOptimizationResult> optimizeMemoryAllocation({bool simulate = false}) async // 优化内存分配
  Future<MemoryDefragResult> defragMemory({bool simulate = false}) async // 整理内存碎片
  void setScheduledCleanup(ScheduledCleanupSettings settings) // 设置定时清理
  Future<ScheduledCleanupSettings> getScheduledCleanupSettings() async // 获取定时清理设置
  ```
#### 1.3.3 内存优化服务（MemoryOptimizerService）
- **功能**: 优化系统内存使用和启动项
- **核心方法**:
  ```dart
  Future<MemoryOptimizationResult> optimizeStartupItems() async // 优化启动项
  Future<MemoryOptimizationResult> optimizeServices() async // 优化系统服务
  Future<List<String>> getOptimizationRecommendations() async // 获取优化建议
  ```
### 1.4 实现细节
#### 1.4.1 模拟模式实现
- 提供 `simulate` 参数，用于测试环境
- 模拟模式下不执行实际系统命令，返回模拟结果
- 示例代码：
  ```dart
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level, {bool simulate = false}) async {
    if (simulate) {
      // 模拟清理操作，返回模拟结果
      return MemoryCleanupResult(
        success: true,
        freedMemory: 500 * 1024 * 1024, // 模拟释放500MB内存
        // ... 其他模拟数据
      );
    } else {
      // 执行实际系统命令
      // ...
    }
  }
  ```
#### 1.4.2 系统命令执行
- 使用 `Process.run` 执行 Windows 系统命令
- 支持的命令：
  - `wmic`: 获取系统信息和执行系统操作
  - `rundll32.exe`: 执行 DLL 函数
  - `cleanmgr.exe`: 磁盘清理工具
  - `defrag.exe`: 磁盘碎片整理工具
#### 1.4.3 错误处理
- 使用 try-catch 捕获异常
- 记录错误日志
- 返回包含错误信息的结果对象
## 3. 进程管理模块（ProcessManager）
### 3.1 模块概述
- **功能**: 管理和监控系统进程
- **文件路径**: `lib/modules/process_manager.dart`
- **依赖模块**: 无
- **核心类**: `ProcessManager`
### 3.2 数据模型
#### 3.2.1 进程信息模型
```dart
class ProcessInfo {
  final int pid;                 // 进程 ID
  final String name;             // 进程名称
  final String path;             // 进程路径
  final String commandLine;      // 命令行
  final int parentPid;           // 父进程 ID
  final String username;         // 用户名
  final int priority;            // 优先级
  final double cpuUsage;         // CPU 使用率
  final int memoryUsage;         // 内存使用率
  final int threadCount;         // 线程数
  final DateTime startTime;      // 启动时间
  final DateTime endTime;        // 结束时间
}
```
### 3.3 核心服务
#### 3.3.1 进程管理服务（ProcessManager）
- **功能**: 管理系统进程
- **核心方法**:
  ```dart
  Future<List<ProcessInfo>> getProcesses() async // 获取进程列表
  Future<ProcessInfo> getProcessById(int pid) async // 根据 ID 获取进程
  Future<bool> terminateProcess(int pid) async // 终止进程
  Future<bool> suspendProcess(int pid) async // 挂起进程
  Future<bool> resumeProcess(int pid) async // 恢复进程
  Future<bool> setProcessPriority(int pid, int priority) async // 设置进程优先级
  Future<List<ProcessInfo>> getProcessTree(int rootPid) async // 获取进程树
  ```
## 5. 系统优化模块（SystemOptimizer）
### 5.1 模块概述
- **功能**: 优化系统性能和启动项
- **文件路径**: `lib/modules/system_optimizer.dart`
- **依赖模块**: 无
- **核心类**: `SystemOptimizer`
### 5.2 数据模型
#### 5.2.1 系统优化结果模型
```dart
class SystemOptimizationResult {
  final bool success;              // 优化是否成功
  final String optimizationType;   // 优化类型
  final String message;            // 优化结果消息
  final List<String> changesMade;  // 所做的更改
  final DateTime startTime;        // 优化开始时间
  final DateTime endTime;          // 优化结束时间
}
```
### 5.3 核心服务
#### 5.3.1 系统优化服务（SystemOptimizer）
- **功能**: 优化系统性能
- **核心方法**:
  ```dart
  Future<SystemOptimizationResult> optimizeStartupItems() async // 优化启动项
  Future<SystemOptimizationResult> optimizeServices() async // 优化系统服务
  Future<SystemOptimizationResult> optimizeVisualEffects() async // 优化视觉效果
  Future<SystemOptimizationResult> optimizeNetworkSettings() async // 优化网络设置
  Future<List<String>> getOptimizationRecommendations() async // 获取优化建议
  ```
## 6. 网络监控模块（NetworkMonitor）
### 6.1 模块概述
- **功能**: 监控网络连接和流量
- **文件路径**: `lib/modules/network_monitor.dart`
- **依赖模块**: 无
- **核心类**: `NetworkMonitor`
### 6.2 数据模型
#### 6.2.1 网络速度模型
```dart
class NetworkSpeed {
  final int uploadSpeed;          // 上传速度
  final int downloadSpeed;        // 下载速度
  final int uploadTotal;          // 总上传量
  final int downloadTotal;        // 总下载量
}
```
#### 6.2.2 网络连接模型
```dart
class NetworkConnection {
  final String name;              // 连接名称
  final String ipAddress;         // IP 地址
  final String macAddress;        // MAC 地址
  final int speed;                // 连接速度
  final String status;            // 连接状态
  final String type;              // 连接类型
}
```
### 6.3 核心服务
#### 6.3.1 网络监控服务（NetworkMonitor）
- **功能**: 监控网络连接和流量
- **核心方法**:
  ```dart
  Future<List<NetworkConnection>> getConnections() async // 获取网络连接列表
  Future<NetworkSpeed> getNetworkSpeed() async // 获取网络速度
  Future<Map<String, dynamic>> getNetworkStats() async // 获取网络统计信息
  Future<bool> testInternetConnection() async // 测试互联网连接
  Future<double> getPing(String host) async // 获取 Ping 值
  Stream<NetworkSpeed> get networkSpeedStream // 获取网络速度流
  ```
## 8. 启动项管理模块（StartupManager）
### 8.1 模块概述
- **功能**: 管理系统启动项
- **文件路径**: `lib/modules/startup_manager.dart`
- **依赖模块**: 无
- **核心类**: `StartupManager`
### 8.2 数据模型
#### 8.2.1 启动项模型
```dart
class StartupItem {
  final String id;                // 启动项 ID
  final String name;              // 名称
  final String path;             // 路径
  final String commandLine;      // 命令行
  final StartupLocation location; // 启动位置
  final bool enabled;             // 是否启用
  final String publisher;         // 发布者
  final String description;       // 描述
  final String version;          // 版本
}
```
### 8.3 核心服务
#### 8.3.1 启动项管理服务（StartupManager）
- **功能**: 管理系统启动项
- **核心方法**:
  ```dart
  Future<List<StartupItem>> getStartupItems() async // 获取启动项列表
  Future<bool> enableStartupItem(String id) async // 启用启动项
  Future<bool> disableStartupItem(String id) async // 禁用启动项
  Future<bool> deleteStartupItem(String id) async // 删除启动项
  ```
## 9. 模块间依赖关系
### 9.1 依赖关系图
```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────────┐
│  MemoryCleaner  │────▶│   LogManager    │────▶│ PerformanceMonitor  │
└─────────────────┘     └─────────────────┘     └─────────────────────┘
        │                        │                        │
        ▼                        ▼                        ▼
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│ ProcessManager  │     │ NetworkMonitor  │     │ SystemOptimizer │
└─────────────────┘     └─────────────────┘     └─────────────────┘
        │                        │                        │
        ▼                        ▼                        ▼
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│ StartupManager  │     │  CDriveCleaner  │     │   LogManager    │
└─────────────────┘     └─────────────────┘     └─────────────────┘
```
### 9.2 依赖关系说明
- **MemoryCleaner** 依赖 **LogManager** 记录清理日志
- **ProcessManager** 依赖 **LogManager** 记录操作日志
- **NetworkMonitor** 依赖 **LogManager** 记录网络日志
- **SystemOptimizer** 依赖 **ProcessManager**、**NetworkMonitor** 与 **StartupManager**
- **StartupManager** 依赖 **LogManager** 记录变更日志
- **PerformanceMonitor** 聚合采集 CPU、内存、磁盘、网络性能数据
- 所有模块依赖 **LogManager** 记录日志
## 10. 模块开发规范
### 10.1 模块设计原则
- **单一职责原则**: 每个模块只负责一个功能域
- **高内聚低耦合**: 模块内部紧密相关，模块之间依赖关系清晰
- **可测试性**: 模块设计便于单元测试和集成测试
- **可扩展性**: 模块设计支持功能扩展
### 10.2 模块实现规范
- 每个模块应包含清晰的文档注释
- 每个模块应提供完整的 API 接口
- 每个模块应支持模拟测试模式
- 每个模块应包含错误处理机制
- 每个模块应记录详细的日志
### 10.3 模块测试规范
- 核心功能模块测试覆盖率不低于 80%
- 每个模块应包含单元测试
- 模块间交互应包含集成测试
- 测试用例应覆盖正常情况和异常情况
## 11. 模块演进规划
### 11.1 短期规划（1-2 个月）
- 完善核心模块的功能
- 提高测试覆盖率
- 优化模块性能
### 11.2 中期规划（3-6 个月）
- 增加新的模块功能
- 支持插件扩展
- 优化模块间的协作
### 11.3 长期规划（6 个月以上）
- 支持多平台
- 增加 AI 优化建议
- 支持远程监控
