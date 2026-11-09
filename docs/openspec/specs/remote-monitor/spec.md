# 远程监控 规范（占位）

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

**feature**: remote-monitor
**状态**: planned（尚未启动，路线图中 R-06）
**原型屏幕**: 待定
**Flutter 文件**: 待定
**依赖**: `design-system`、`../../../ROADMAP.md` R-06

> 本 spec 为**占位**，仅描述目标与约束。启动开发前需补全 Requirements/Scenarios。

## 目标

在同局域网内汇总多台机器的状态（CPU/内存/磁盘/进程）到集中看板，便于批量运维。

## 约束（安全基线）

- 节点间通信强制 mTLS 或预共享密钥（见 `security_best_practices_report.md` 攻击面 B）。
- 默认仅监听回环或指定网段，不暴露公网。
- 传输内容不得携带凭据。

## Requirements（规划中）

### Requirement: 节点发现与注册
系统应支持在同网段内发现并注册被监控节点。

#### Scenario: 注册节点
- **Given** 用户在主机端
- **When** 输入节点预共享密钥
- **Then** 节点出现在监控列表且连接状态可见

### Requirement: 指标聚合展示
系统应在看板汇总各节点核心指标。

#### Scenario: 查看看板
- **Given** 至少 1 个已注册节点在线
- **When** 用户打开远程监控视图
- **Then** 展示各节点 CPU/内存/磁盘实时状态
