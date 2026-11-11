# 功能模块规范

> **本文档状态**：已于 **v1.8.214 文档同步轮** 更新为 **Rust 现行实现口径**——模块映射表由 Flutter 时代的 `lib/modules/*.dart` 改为 crates 真实路径，模块清单对齐当前 **10 个屏位**。头部「文档版本 / 对应应用版本」按项目约定（`docs/ARCHIVE.md` §5）冻结保留历史原貌，不回刷。
> **当前版本以根 `Cargo.toml` `[workspace.package].version` 为准**（v1.8.214）。现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**: Sut
**对应应用版本**: 1.8.205

> **🟢 纯 Rust 主线（已切换，当前版本以根 `Cargo.toml` 为准）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。

---

## 1. 功能模块概述

SysMaster-Pro 是一款**仅适用于 Windows 平台（Windows 10/11，64 位）**的系统优化工具，功能覆盖 **CPU / 内存 / 磁盘 / 网络**等系统资源监控，以及**临时文件与缓存清理、启动项管理、内存与系统优化**等操作。实现采用模块化设计：UI 侧每屏一个 `State`（Elm 架构：`State` + `Message` + `update` + `view`），系统侧按领域拆分原生模块，跨屏能力（数据契约、维护编排、偏好、连接解析）下沉 `sm-core`。模块间通过清晰接口通信，低耦合、高内聚、可独立测试。

## 2. 现行模块映射（10 屏）

界面按**简单版（6 屏）/ 专家版（4 屏）**分档；专家屏在简单版下不可达（`crates/sm-ui/src/screen.rs::is_expert()`，并由根 `App` 的屏位写入点统一钳制）。

| 屏位 | 分档 | UI 实现（`crates/sm-ui/src`） | 系统层实现（`crates/sm-sys/src`） | 数据契约（`crates/sm-core/src`） | 模块文档 |
| ---- | ---- | --------------------------- | ---------------------------------- | ------------------------------- | -------- |
| 系统概览 | 基础 | `dashboard.rs` | `metrics.rs`、`hardware/mod.rs` | `models/metric.rs`、`models/hardware.rs` | [性能监控模块.md](性能监控模块.md) |
| 启动项管理 | 基础 | `startup.rs`（+ `startup/rows.rs`） | `startup/`（`registry.rs`、`registry_write.rs`、`scheduled.rs`） | `models/startup.rs` | [启动项管理模块.md](启动项管理模块.md) |
| 设置 | 基础 | `settings.rs` | —（仅偏好落盘） | `prefs.rs` | [设置模块.md](设置模块.md)、[界面模式模块.md](界面模式模块.md) |
| C 盘清理 | 基础 | `disk_cleanup.rs` | `cleanup/`（`junk.rs`） | `models/cleaner.rs` | 无独立文档（原「系统清理模块」已移除） |
| 内存清理 | 基础 | `memory.rs` | `cleanup/`（`trim.rs`） | `models/cleaner.rs` | [内存清理模块.md](内存清理模块.md) |
| 系统优化 | 基础 | `optimize.rs` | `cleanup.rs` | `models/cleaner.rs` | [系统优化模块.md](系统优化模块.md) |
| 进程管理 | **专家** | `process.rs`（+ `process/rows.rs`） | `process.rs`（`process/enumerate.rs`、`process/terminate.rs`） | `models/process.rs` | [进程管理模块.md](进程管理模块.md) |
| 网络连接 | **专家** | `network.rs` | `connections_native.rs`（+ `sm-core/net.rs` 解析） | `models/network.rs` | [网络监控模块.md](网络监控模块.md) |
| 日志查看 | **专家** | `logs.rs` | `sm-core/maintenance/log.rs`（归档 + 脱敏） | `models/maintenance.rs` | [日志管理模块.md](日志管理模块.md) |
| 定时维护 | **专家** | `maintenance.rs` | `sm-core/maintenance/idle.rs`（+ `sm-sys/maintenance_probe.rs`） | `models/maintenance.rs` | 无独立文档（原「维护任务模块」已移除） |

> **注**：系统信息监控、磁盘空间分析、系统清理、计划任务、维护任务/结果等**孤儿模块**（未接入导航的 screen 及其 module 链）已于 v1.8.17 一并移除，本文档不再列出。

## 3. 跨层职责（现行分层）

| 层 | crate | 职责 | 关键约束 |
| -- | ----- | ---- | -------- |
| 核心层 | `sm-core` | 数据契约（`models/`）、采样与维护编排（`maintenance/`）、连接解析（`net.rs`）、偏好（`prefs.rs`）、窗口状态（`window_state*.rs`）、`CollectList` 三态（`list_result.rs`） | **零 UI / 零 windows-rs**，可无头单测；缺测返回 `None`，失败上抛 `Err` |
| 系统层 | `sm-sys` | Windows 原生采集与写操作（`native` feature 门控）：清理、硬件、指标、连接、大文件、自启项、进程 | **禁止 shell 字符串拼接**；PID 越界拒绝；复核失败 fail-closed |
| 用例门面 | `sm-app` | 对外用例封装与 `PlatformCall<T>`（`Ok` / `Fallback` / `Failed`）契约 | 破坏性操作强制 `expected_name` 身份复核 |
| UI 层 | `sm-ui` | 10 屏 Elm 架构实现、导航与瞬态管理、三语 i18n、主题令牌 | 二次确认；切屏/切语言失效瞬态；专家屏钳制 |
| 提权层 | `sm-elevate` | 5 类白名单 op、一次性 token 握手、参数与路径校验 | **当前未接线**（`runas` 拉起与 `--elevated` 分发待 M-12），UI 须如实提示 |

## 4. 横向能力

- **偏好与持久化**：界面模式 / 主题 / 语言经 `sm-core/prefs.rs` 落 `sysmaster_prefs.json`，由 `sm-app` 用例统一写入（失败如实提示，不静默吞）。
- **国际化**：三语（简体中文 → 繁体中文 → English）词条表见 `crates/sm-ui/src/i18n/table.rs`，新增文案**三语必须齐全**；静态文案经 `t()`、占位符文案经 `tf()`（单趟插值，插入值不参与二次替换）。
- **不漂移守卫**：`crates/sm-core/tests/no_frontend_drift.rs` 在 CI 拦截 React/TS/Node/Flutter 回流。

## 5. 历史归档说明

- 本目录下各 `<模块名>.md`（9 篇）与 `../openspec/specs/<feature>/spec.md`（R-13 前 Flutter 时代）**均为历史归档**，供回溯用；**现行实现以 `crates/` 为准**。
- 归档文档中的 Dart 类名（如 `system_cleaner.dart`、`elevated_channel.dart`）与旧提权 op 名（`stopService` / `killProcess`）**已弃用**，现行提权模型见 [`technical/安全设计.md`](../technical/安全设计.md) §2.3。

## 6. 模块开发与扩展

1. **新增屏位**：
   - `crates/sm-ui/src/screen.rs` 增加枚举变体并按需标记 `is_expert()`；
   - `crates/sm-ui/src/nav.rs` 增加侧栏项（专家屏按分档隐藏）；
   - `crates/sm-ui/src/app.rs`（或 `app/navigation.rs`）接入路由与瞬态清理；
   - `crates/sm-ui/src/i18n/table.rs` 补齐**三语**词条；
   - `crates/sm-sys/src/<domain>/` 提供原生实现，经 `crates/sm-app` 用例门面暴露；
   - `docs/features/` 增加对应模块文档并更新本文映射表。
2. **扩展现有模块**：在对应 crate 内扩展，更新模块文档与 `openspec` 规范入口，保持向后兼容。
3. **通用约束**：源码单文件 **≤200 行**（`scripts/check_large_files.mjs` 门禁），超限按职责拆分；被改动文件头注释按 §11.3 同步版本。

## 7. 文档索引

- [性能监控模块](性能监控模块.md)、[内存清理模块](内存清理模块.md)、[系统优化模块](系统优化模块.md)
- [启动项管理模块](启动项管理模块.md)、[进程管理模块](进程管理模块.md)、[网络监控模块](网络监控模块.md)
- [日志管理模块](日志管理模块.md)、[设置模块](设置模块.md)、[界面模式模块](界面模式模块.md)
- [UI 组件设计规范](../standards/ui-component-spec.md)、[设计令牌目录](../design/)
- [安全设计（现行 Rust 实现）](../technical/安全设计.md)

## 8. 版本历史

| 版本号 | 更新日期   | 更新内容                                                             | 作者 |
| ------ | ---------- | -------------------------------------------------------------------- | ---- |
| 1.8.214 | 2026-11-12 | 文档同步轮：模块映射表改为 Rust 现行实现（10 屏 + crates 真实路径），补充分层职责、横向能力与扩展指引，标注 Dart 归档与弃用项 | Sut |
| 1.8.17  | 2026-08-21 | 对齐 v1.8.17 代码清理：移除系统信息/磁盘分析/系统清理/计划任务/维护任务等已删孤儿模块条目与关系图 | Sut  |
| 1.8.0   | 2026-08-19 | 重构模块总览：转码 UTF-8、对齐 openspec 15 个 feature、修正废弃路径引用、清理旧模块 | Sut  |
| 1.7.2   | 2026-08-19 | 同步文档版本至 v1.7.2                                                 | Sut  |
| 1.1.0   | 2026-04-13 | 更新功能模块规范，添加计划任务模块，更新模块依赖关系图                | Sut  |
| 1.0.13  | 2026-01-10 | 完善所有功能模块的代码实现，确保文档与代码同步                       | Sut  |
| 1.0.6   | 2025-11-29 | 完善功能模块规范，添加模块关系图和协作流程                           | Sut  |
| 1.0.0   | 2025-03-01 | 初始版本发布，包含核心功能模块                                       | Sut  |
