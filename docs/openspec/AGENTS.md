# OpenSpec 协作指南（AGENTS）

> **🟢 纯 Rust 主线（已切换，当前版本以根 `Cargo.toml` 为准）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

> `specs/*/spec.md` 是**历史需求锚点**（R-13 前的行为契约，部分行为已与现行实现脱节，**不构成现行实现契约**；实现状态以 [tasks.md §0.1](../tasks.md) 与 `crates/` 源码为准）；实现锚点为 Flutter 文件路径，仅供历史回溯；`src/`（React/TS）已删除。**本文件 §0 的架构硬约束与 i18n 语言约束为现行有效**，不在归档冻结范围内。

本文件为跨会话协作（含 AI 代理）提供 OpenSpec 规范的编写与对齐 SOP。规范格式权威定义见 [README.md](README.md)。

## 0. 架构硬约束（不漂移 · 2026-10-24 锁定）

> **桌面应用 UI 仅用 Rust（Iced），禁止 React/TS/Node 前端。** 违反示例（任一出现即视为漂移，CI 不漂移守卫会判失败）：仓库根 `package.json` / `vite.config.ts` / `tsconfig.json` / `src/*.tsx` / `node_modules` / 根 `index.html` / 根 `src/`。
> - **允许**：`site/`（纯 HTML 介绍页，独立保留）、`docs/design/prototype/`（原型静态资产）、`src-tauri/`、`crates/*/src/`（Rust 源码）、`scripts/*.mjs`（两个零依赖 CI 门禁脚本：版本一致性 + 200 行检查）。
> - **状态**：`src-tauri`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制）；其托盘/单实例/窗口状态能力待 P3 移植进 `sm-ui` 后弃用。
> - **守卫**：`crates/sm-core/tests/no_frontend_drift.rs` 由 CI `cargo test` 自动执行，拦截上述漂移。
> - **语言（F-4，2026-11-07 锁定）**：界面语言优先级 **简体中文（默认）→ 繁体中文 → English**；所有用户可见文案必须集中于 `crates/sm-ui/src/i18n/`（`mod.rs` + `table.rs`）字符串表且**三语齐全**，屏代码禁止硬编码文案。
> - **依据**：用户 2026-10-23 决策「删除所有 Node 文件」+ 2026-10-24 决策「完全重构、只用 Rust」；规格见 `docs/architecture/iced-refactor-plan.md`。

## 1. 目录约定

- 每个 feature 一个目录：`specs/<feature>/spec.md`。
- `<feature>` 使用 **kebab-case**（如 `scheduled-tasks`、`ai-recommend`）。
- 配套文档在 `../`（项目文档根目录）：`../features/<模块名>.md`、`../design/*`。

## 2. spec.md 结构

```
# <Feature 名称> 规范

**feature**: <kebab-case>
**状态**: planned | in-progress | done
**原型屏幕**: screen-<id> 或 待定
**Rust 实现锚点**: crates/<crate>/src/<module>.rs（真实 API）
**依赖**: design-system、component_library、interaction_standards

## Requirements
### Requirement: <需求标题>
系统应 <行为描述>。

#### Scenario: <场景名>
- **Given** <前置>
- **When** <动作>
- **Then** <结果>
```

## 3. 对齐原则（不可违背）

- **原型 ↔ 代码 ↔ 规范** 最小颗粒度对齐：spec 的 Requirement 必须来自 `crates/*/src` 真实 API 与 `prototype.html` 实际交互。
- 修改 spec 时同步检查 `prototype.html` 对应 `screen-<id>` 交互是否一致。
- 新增 feature 必须在 `../features/` 有对应文档，并在 `../INDEX.md` §2.4 功能模块表登记。

## 4. 占位 spec 规则

- 仅 `status: planned` 的 spec 允许"不含实现约束"。
- 占位 spec 必须引用 `../ROADMAP.md` 对应条目，并声明安全约束（如涉及 AI/远程/插件）。
- 启动开发（转 `in-progress`）前必须补全 Requirements/Scenarios。

## 5. 版本与变更

- spec 文档头注释版本随应用版本（`Cargo.toml` [workspace.package].version）同步，仅被改文件更新。
- 交付的功能在 `../docs-changelog.md` 与根 `CHANGELOG.md` 记录版本。

## 6. 校验清单（提交前）

- [ ] 目录名 kebab-case，含 `spec.md`
- [ ] Requirement 来自真实代码 API
- [ ] 原型 screen-id 存在且交互一致
- [ ] 若新功能：已登记 `../INDEX.md` 与 `../ROADMAP.md`
- [ ] 未批量刷写无关文档头注释
