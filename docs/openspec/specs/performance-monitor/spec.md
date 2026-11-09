# Performance Monitor 规范

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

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
