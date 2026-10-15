# Network Monitor 规范

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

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
