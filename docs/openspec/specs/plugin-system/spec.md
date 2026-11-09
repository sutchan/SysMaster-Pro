# 插件机制 规范（占位）

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

**feature**: plugin-system
**状态**: planned（尚未启动，路线图中 R-10）
**原型屏幕**: 待定
**Flutter 文件**: 待定
**依赖**: `design-system`、`../../../ROADMAP.md` R-10

> 本 spec 为**占位**，仅描述目标与约束。启动开发前需补全 Requirements/Scenarios。

## 目标

允许第三方以**声明式 OpenSpec spec** 形式扩展功能模块，宿主按白名单授予权限，禁止运行时任意代码执行。

## 约束（安全基线）

- 插件禁止 `dart:mirrors` / `eval` 等动态执行（见 `security_best_practices_report.md` 攻击面 A）。
- 插件权限由宿主白名单控制，遵循最小权限原则。
- 插件 UI 须遵循 `design-system` 令牌，保证视觉一致。

## Requirements（规划中）

### Requirement: 声明式注册
插件应仅通过 spec 描述其功能与所需权限，由宿主加载。

#### Scenario: 注册插件
- **Given** 用户安装一个合规插件包
- **When** 宿主解析其 spec
- **Then** 按白名单授予权限并在界面注册入口

### Requirement: 权限隔离
宿主应拒绝超出白名单的插件能力请求。

#### Scenario: 越权拒绝
- **Given** 某插件请求白名单外权限
- **When** 宿主加载
- **Then** 拒绝加载并提示原因
