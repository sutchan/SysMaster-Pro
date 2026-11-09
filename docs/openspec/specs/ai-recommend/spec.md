# AI 优化建议引擎 规范（占位）

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

**feature**: ai-recommend
**状态**: planned（尚未启动，路线图中 R-05）
**原型屏幕**: 待定
**Flutter 文件**: 待定
**依赖**: `design-system`、`../../../ROADMAP.md` R-05

> 本 spec 为**占位**，仅描述目标与约束，不含实现细节。启动开发前需补全 Requirements/Scenarios。

## 目标

基于**本地遥测与规则库**为用户提供系统调优建议，不向任何外部服务发送系统数据（本地优先原则，见 `../../../ROADMAP.md` §5 非目标）。

## 约束（安全基线）

- 建议模型仅消费本地采集的指标，禁止外发（见 `security_best_practices_report.md` 攻击面 C）。
- 任何建议动作须经用户**显式确认**方可执行，不得静默自动应用。

## Requirements（规划中）

### Requirement: 本地规则推荐
系统应基于本地指标与规则库生成优化建议列表。

#### Scenario: 生成建议
- **Given** 用户进入优化建议视图
- **When** 系统分析本地遥测
- **Then** 返回按优先级排序的建议，且每条标注依据与风险

### Requirement: 建议需确认执行
系统不应在未获确认时自动修改系统状态。

#### Scenario: 确认执行
- **Given** 用户查看某条建议
- **When** 用户点击「应用」
- **Then** 执行对应优化并写入操作日志
