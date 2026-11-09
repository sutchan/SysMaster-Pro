# Network Monitor 规范

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

**feature**: network-monitor
**原型屏幕**: `screen-network`
**Flutter 文件**: 模块 `lib/modules/network_monitor.dart`（`NetworkMonitorService`）；Screen `lib/screens/network_monitor_screen.dart`
**依赖**: `design_system.md` §2.2(Info 语义色)、`component_library.md` §3、`interaction_standards.md` §1/§3

## Requirements

### Requirement: 实时速率与流量
系统应提供实时网络速率与历史流量。

#### Scenario: 速率
- **Given** 网络页打开
- **When** 调用 `getNetworkSpeed()` 或 `startSpeedMonitoring()` 订阅 `Stream<NetworkSpeed>`
- **Then** 以速率仪表（Info 色）实时展示上下行；`stopSpeedMonitoring(stream)` 可停止

#### Scenario: 流量历史
- **Given** 用户选择时间范围
- **When** 调用 `getNetworkTraffic(TimeRange)`
- **Then** 返回 `NetworkTraffic`，绘制趋势图（令牌配色）

### Requirement: 连接与适配器管理
系统应列出网络连接与适配器并支持控制。

#### Scenario: 连接列表
- **Given** 用户查看连接
- **When** 调用 `getNetworkConnections()`
- **Then** 返回 `NetworkConnection` 列表（IP/端口/状态，Mono 字体）

#### Scenario: 关闭连接
- **Given** 用户关闭某连接
- **When** 调用 `closeConnection(connection)`
- **Then** 二次确认后执行，Toast 反馈；失败脱敏（SEC-009）

#### Scenario: 适配器启停
- **Given** 用户切换适配器
- **When** 调用 `getNetworkAdapters()` / `setAdapterEnabled(adapterId, enabled)`
- **Then** 以 Switch 控制，变更经参数化命令执行（SEC-003）

### Requirement: 端口扫描与 Ping
系统应支持端口占用扫描与连通性测试。

#### Scenario: 端口扫描
- **Given** 用户扫描端口
- **When** 调用 `scanPorts(...)` / `getPortOccupancies()`
- **Then** 返回 `PortInfo` / `PortOccupancy`，以 `PortRow` 展示

#### Scenario: Ping 测试
- **Given** 用户输入主机执行 Ping
- **When** 调用 `ping(host, count:4)`
- **Then** 返回 `PingResult`；超时（默认 30s）触发 error Toast（SEC-010），不暴露原始命令
