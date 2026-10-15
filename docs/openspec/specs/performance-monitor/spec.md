# Performance Monitor 规范

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

**feature**: performance-monitor
**原型屏幕**: `screen-monitoring`
**Flutter 文件**: 模块 `lib/modules/performance_monitor.dart`（`PerformanceMonitor`）；Provider `lib/providers/performance_monitor_provider.dart`；Screen `lib/screens/performance_monitor_screen.dart`
**依赖**: `design_system.md` §2/§3、`component_library.md` §2.2 MetricCard、§1.5 Progress、`interaction_standards.md` §8

## Requirements

### Requirement: 实时性能数据
系统应提供 CPU/内存/磁盘/GPU/网络五类实时性能数据。

#### Scenario: 获取实时数据
- **Given** 性能监控已初始化
- **When** 调用 `getCpuData()` / `getMemoryData()` / `getDiskData()` / `getGpuData()` / `getNetworkData()`
- **Then** 返回对应 `CpuPerformanceData` / `MemoryPerformanceData` / `DiskPerformanceData` / `GpuPerformanceData` / `NetworkPerformanceData`

### Requirement: 历史趋势
系统应保留并暴露各类性能历史序列供趋势图绘制。

#### Scenario: 读取历史
- **Given** 监控运行中
- **When** 调用 `getCpuHistory()` / `getMemoryHistory()` / `getDiskHistory()` / `getNetworkHistory()`
- **Then** 返回对应类型的有界历史列表，供 `fl_chart` 迷你趋势图渲染

### Requirement: 监控启停与间隔
用户应可控制监控生命周期与采样间隔。

#### Scenario: 启停
- **Given** 监控处于停止态
- **When** 调用 `startMonitoring()` / `stopMonitoring()`
- **Then** 开始/停止后台采样（不阻塞 UI 线程）

#### Scenario: 调整间隔
- **Given** 用户修改刷新频率
- **When** 调用 `setUpdateInterval(milliseconds)`
- **Then** 采样间隔更新为新值（`initialize(updateInterval)` 亦可设定初始值）

### Requirement: 失焦降频
窗口失焦时应降低轮询频率以省资源。

#### Scenario: 失焦降频
- **Given** 窗口失焦 ≥ 30s
- **When** 监控系统继续运行
- **Then** 高频轮询停止，降为每分钟 1 次；窗口重新聚焦后恢复

### Requirement: 可视化令牌一致
性能图表须复用设计令牌，不硬编码颜色。

#### Scenario: 图表配色
- **Given** 渲染 MetricCard / 趋势图
- **When** 选择系列色
- **Then** 使用 primary/success/warning/info 令牌，正常态 success 描边、C 盘>75% 用 warning
