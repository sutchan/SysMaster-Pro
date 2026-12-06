# 系统架构（Architecture）

**文档版本**: 1.8.225
**更新日期**: 2026-11-09
**作者**: Sut
**对应应用版本**: 1.8.225

> **🟢 纯 Rust 主线（已切换，当前版本以根 `Cargo.toml` 为准）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。本文描述**现行实现**；Flutter 时代的架构分层（`lib/`、Provider、`screens/`）已随 R-13 删除，历史版本见 [`development/架构设计.md`](../development/架构设计.md)（已归档）。

---

## 1. 分层与依赖方向

Cargo 工作区，**单向依赖、无环**：

```
sm-core（零业务依赖底座：模型 / 结果类型 / 偏好 / 维护调度骨架）
   ↑
sm-sys（Windows 原生：windows-rs，feature = "native" 门控）
   ↑
sm-app（用例编排 / IPC 门面）
   ↑
sm-ui（Iced 桌面 UI，Elm 架构）

sm-elevate（独立叶子：提权代理；serde / getrandom 0.3 + windows 0.62(native)）
```

- **`sm-core` 不得依赖任何下游 crate**，也不直接调用 Win32；仅 `serde` / `serde_json`。
- **主采集层仅 `sm-sys` 调用 Windows API**（经 `windows` 0.62，`native` feature 门控）；`sm-elevate` 的提权相关调用为白名单例外，且当前 `runas` 未接线。
- **`sm-app` 聚合 `sm-core` + `sm-sys`**，对外提供用例级入口与 IPC 契约。
- **`sm-ui` 只消费下层**，不含系统调用，可被替换（当前 Iced）。
- **`sm-elevate` 独立**，由提权场景单独拉起，不进入 UI 依赖链。

## 2. crate 职责与真实模块

| crate | 职责 | 主要模块（`crates/<name>/src/`） |
|-------|------|----------------------------------|
| `sm-core` | 模型与契约、无平台依赖 | `models/`（`metric` / `process` / `network` / `startup` / `cleaner` / `hardware` / `maintenance`）、`list_result.rs`、`net.rs`、`prefs.rs`、`window_state.rs`、`window_state_io.rs`、`maintenance/`（`idle` / `log` / `mod`） |
| `sm-sys` | Windows 原生采集与写操作 | `metrics/`（`cpu` / `memory` / `disk` / `network` / `ping`）、`process/`（`enumerate` / `terminate`）、`startup/`（`registry` / `registry_write` / `reg_io` / `run_hive` / `folder` / `scheduled` / `service`）、`cleanup/`（`junk` / `trim`）、`connections.rs` / `connections_native.rs`、`hardware/`、`large_file.rs`、`maintenance_probe.rs` |
| `sm-app` | 用例编排与 IPC 门面 | `collection.rs`（采集编排）、`ipc.rs`（命令契约）、`lib.rs` |
| `sm-elevate` | 提权代理（最小权限） | `ops.rs`（白名单操作）、`token.rs`（CSPRNG 一次性 token）、`validate.rs`（路径 / env 白名单校验） |
| `sm-ui` | Iced 桌面 UI | `main.rs`（入口）→ `app.rs`（根 Model/Message）→ 10 屏：`dashboard` / `startup` / `memory` / `disk_cleanup` / `optimize` / `settings` / `process`（+`process/rows.rs`）/ `network` / `logs` / `maintenance`；公共：`screen.rs` / `nav.rs` / `theme.rs` / `prefs.rs` |

## 3. 数据流

**只读采集（监控类）**
```
sm-sys 采集 → sm-core::models 归一化 → sm-app::collection 编排 → sm-ui State → view 渲染
```
- 采集**失败**以 `Result<_, String>` 的 `Err` 上抛；字段**缺测**为 `Option::None`，UI **显式标注「无数据」**，**禁止编 0**。

**写操作（清理 / 结束进程 / 启动项开关）**
```
sm-ui 交互（含二次确认）→ sm-app 用例 → sm-sys 原生写
   ├─ 标准权限可完成 ⇒ 直接执行
   └─ 需管理员 ⇒ sm-elevate（一次性 token + 白名单 op；⚠️ `runas` 拉起与宿主分发未接线，`run_elevated` 占位返回 `Err`）
```
- 破坏性操作须**二次确认**；结束进程须 `expected_name` **身份复核**（防 TOCTOU）。
- 错误以 `Result` 上抛，UI 如实呈现失败原因，**禁止「假成功」**。

## 4. `sm-ui` 的 Elm 架构

- `main.rs`（约 39 行）仅做装配：`iced::application(App::new, App::update, App::view).title(..).theme(..).run()`。
- `app.rs` 为根 Model：保存当前 `Screen`、主题、模式、10 屏各自 `State`、偏好读写；根 `Message` 聚合各屏消息，`update` 返回 `Task<Message>`。
- 每屏独立 `State` + `Message` + `update` + `view`，屏内状态不外泄；跨屏共享数据经 `sm-app` 查询。
- **简单版 / 专家版**：`screen.rs::is_expert()` 决定侧栏可见性；简单版下切回自动回到「系统概览」，不留空屏。
- **元素标识**：iced 0.14 **无通用 `Id`/`id()` API**（仅 `container` / `scrollable` / `text_input` 具备），故以 `Tooltip` 文本作为稳定标识（`nav:<id>` / `btn:<screen>:<action>` / `screen:<id>`），文本进入无障碍树、可被 UI 测试定位，并与原型侧标识保持一致。

## 5. 边界与过渡物

| 路径 | 定位 | 说明 |
|------|------|------|
| `src-tauri/` | **过渡宿主**（独立 workspace） | Tauri 2 时代外壳，CI 仍构建并交付二进制（过渡宿主）；清理登记为 `tasks.md` §0 N-1（需可编译环境） |
| `site/` | 项目介绍页 | 纯 HTML/JS，**非应用前端**，不参与应用构建 |
| `scripts/*.mjs` | CI 门禁脚本 | 仅「版本一致性」与「200 行」两个零依赖脚本，Node 不参与应用构建 |
| `docs/design/prototype/` | 原型归档 | 高保真原型，供产品评审，不参与构建 |

## 6. 架构硬约束

1. **不漂移**：禁止重新引入 React / TypeScript / Vite / Node 前端；`crates/sm-core/tests/no_frontend_drift.rs` 在 CI 拦截。
2. **依赖单向**：`sm-core` → `sm-sys` → `sm-app` → `sm-ui`，禁止反向或跨层捷径；`sm-elevate` 独立。
3. **平台收敛**：Win32 调用只允许出现在 `sm-sys`（及提权代理 `sm-elevate`）。
4. **如实原则**：缺测返回 `None`、失败上抛 `Err`、未接入功能在 UI 显式标注，禁止伪造数据与假成功。
5. **单文件 ≤200 行**（源码），超限按职责拆分（先例：`main.rs` → `app.rs`；`process.rs` → `process/rows.rs`）。
6. **文档不拆分**：`.md` 保持单文件完整。

## 7. 相关文档

- 架构规范：[`docs/standards/architecture-spec.md`](../standards/architecture-spec.md) · [目录结构规范](../standards/directory-structure.md) · [模块设计规范](../standards/module-design-spec.md)
- 技术栈：[tech-stack.md](tech-stack.md) · 项目定义：[project.md](project.md) · Iced 重构计划：[iced-refactor-plan.md](iced-refactor-plan.md)
- 任务看板：[`tasks.md`](../tasks.md)（未完成） · [`tasks-done.md`](../tasks-done.md)（已完成）
- 提交 / 分支 / PR / 版本策略：[`CONTRIBUTING.md`](../../CONTRIBUTING.md)
- 历史（Flutter 时代，已归档）：[`development/架构设计.md`](../development/架构设计.md)
