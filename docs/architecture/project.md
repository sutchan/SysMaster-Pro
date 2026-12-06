# 项目定义（Project Definition）

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**作者**: Sut
**对应应用版本**: 1.8.225

> **🟢 纯 Rust 主线（已切换，当前版本以根 `Cargo.toml` 为准）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。
> 本文只保留**项目定义 / 范围 / 技术栈 / 目录结构 / 非功能预算**；命名、代码风格、测试、错误处理、版本策略等**规范性内容以 `docs/standards/` 与根 `CONTRIBUTING.md` 为准**，本文不重复定义（避免双源漂移）。

---

## 1. 项目概览

SysMaster-Pro 是一款**仅适用于 Windows 10/11（64 位）**的系统性能与优化工具，专注两大能力：

- **系统资源监控**：CPU、内存、磁盘、网络实时指标；进程、启动项、网络连接等运行状态。
- **清理与优化**：临时文件 / 缓存清理、C 盘空间分析、启动项管理、内存优化、系统优化（服务 / 网络适配器 / 虚拟内存）、定时维护。

**定位**：**本地优先、可解释、可审计**的 Windows 桌面工具——不上传用户数据，无云端账号，不做云端推理。

## 2. 技术栈（现行）

| 领域 | 现行实现 |
|------|----------|
| 语言 | **Rust**（stable，MSRV 见 `Cargo.toml [workspace.package].rust-version`） |
| 桌面 UI | **Iced 0.14**（`crates/sm-ui`，Elm 架构） |
| 系统交互 | **windows-rs（`windows` 0.62）**，feature `native` 门控，仅 `sm-sys` / `sm-elevate` 可调用 |
| 序列化 / 存储 | `serde` + `serde_json`（偏好与窗口状态，原子写 JSON） |
| 提权 | `sm-elevate`（主程序 `asInvoker` 最小权限 + CSPRNG 一次性 token + 5 类 op 白名单 + 参数校验）；⚠️ **`runas` 拉起与宿主 `--elevated` 分发未接线**，`run_elevated` 占位返回 `Err`（见 `tasks.md` §A.1 G-3） |
| 目标平台 | Windows 10 / 11（x64） |
| 构建 | `cargo`（工作区）；安装包 MSI/NSIS 待切 v2.0.0 后随 `release.yml` 产出 |

> 详细选型与模块清单见 [tech-stack.md](tech-stack.md) 与 [README.md](README.md)。
> 历史技术栈（Dart 3 / Flutter 3 / Provider / pubspec 依赖）已随 R-13 删除，仅供回溯，见 [development/架构设计.md](../development/架构设计.md)（已归档）。

## 3. 目录结构（现行）

```
.
├── VERSION                 # 版本唯一源（X.Y.Z）
├── Cargo.toml              # 工作区清单（[workspace.package].version 由 VERSION 同步）
├── Cargo.lock              # 根工作区锁（CI 用 --locked）
├── rust-toolchain.toml     # 工具链钉死（本地唯一真源）
├── CONTRIBUTING.md         # 提交 / 分支 / PR / 版本策略单一权威源
├── CHANGELOG.md            # 版本变更记录（门禁要求含当前版本小节）
├── crates/
│   ├── sm-core/            # 模型 / 契约 / 偏好 / 维护调度骨架（仅 serde）
│   ├── sm-sys/             # windows-rs 原生采集与写操作（feature = native）
│   ├── sm-app/             # 用例编排 / IPC 门面
│   ├── sm-elevate/         # 提权代理（独立叶子）
│   └── sm-ui/              # Iced 桌面 UI（main.rs → app.rs → 各屏模块）
├── src-tauri/              # 过渡宿主（独立 workspace，CI 仍构建并交付二进制（过渡宿主））
├── site/                   # 纯 HTML 项目介绍页（非应用前端，不参与构建）
├── scripts/                # 两个零依赖门禁脚本（版本一致性 / 200 行）
├── docs/                   # 项目文档（见 §5）
└── .github/                # CI 工作流与 Community Health Files
```

### 3.1 目录使用规则

- **`crates/<crate>/src/`**：源码。按 crate 分层归置；单文件 **≤200 行**，超限按职责拆分子模块（先例：`sm-ui/src/main.rs` → `app.rs`；`process.rs` → `process/rows.rs`）。
- **`crates/*/tests/`** 或 `#[cfg(test)]` 模块：测试。分集成测试（`tests/*.rs`）与内联单测（`#[cfg(test)] mod tests`）。
- **`docs/`**：文档。根目录仅保留索引级文件（`INDEX.md` / `ARCHIVE.md` / `ROADMAP.md` / `tasks.md` / `tasks-done.md` / `security-regression.md` / `docs-changelog.md`），其余按主题分目录（`architecture/` / `standards/` / `code_review/` / `features/` / `design/` / `development/` / `testing/` / `technical/` / `operations/` / `installation/` / `user-guide/` / `build/` / `openspec/` / `rust-migration/`）。
- **`site/`**：介绍页，**不参与应用构建**，禁止承载应用路由或业务逻辑。
- **`src-tauri/`**：过渡宿主，**CI 仍构建并交付二进制（过渡宿主）**；新增功能不再落此目录。

## 4. 规范归属（避免双源）

| 主题 | 单一权威源 |
|------|-----------|
| 命名 / 代码风格 | [`docs/standards/naming-conventions.md`](../standards/naming-conventions.md) |
| 架构分层 / crate 边界 | [`docs/standards/architecture-spec.md`](../standards/architecture-spec.md) |
| 目录组织 | [`docs/standards/directory-structure.md`](../standards/directory-structure.md) |
| 模块设计契约 | [`docs/standards/module-design-spec.md`](../standards/module-design-spec.md) |
| 状态与数据模型 | [`docs/standards/state-management.md`](../standards/state-management.md) |
| 错误处理与日志 | [`docs/standards/error-handling.md`](../standards/error-handling.md) |
| 测试 | [`docs/standards/testing-standard.md`](../standards/testing-standard.md) |
| UI 组件 / 主题令牌 | [`docs/standards/ui-component-spec.md`](../standards/ui-component-spec.md) |
| 国际化（F-4：三语已接入，zh-CN 默认 → zh-TW → en） | [`docs/standards/l10n-standard.md`](../standards/l10n-standard.md) |
| 文档格式 | [`docs/standards/doc-format.md`](../standards/doc-format.md) |
| 提交 / 分支 / PR / 版本 | [`CONTRIBUTING.md`](../../CONTRIBUTING.md) |
| 代码审查 | [`docs/code_review/`](../code_review/README.md) |

## 5. 常用命令

```powershell
cargo run -p sm-ui --locked                          # 运行桌面应用（需 MSVC 链接器）
cargo fmt --all --check                              # 格式门禁
cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings
cargo test  --workspace --locked --exclude sm-ui      # 后端测试
cargo test  --workspace --all-features --locked --exclude sm-ui   # 含 native
cargo deny check                                     # 依赖审计
node scripts/check_version_consistency.mjs           # 版本一致性（全部登记槽位）
node scripts/check_large_files.mjs                   # 单文件 ≤200 行
```

> 完整门禁与 CI 矩阵见 [`CONTRIBUTING.md`](../../CONTRIBUTING.md) §10 / §12 与 [`build/ci-cd.md`](../build/ci-cd.md)。

## 6. 愿景与目标

SysMaster-Pro 致力于成为 **Windows 平台本地优先的专业系统优化工具**：在不上传任何用户数据的前提下，提供可解释、可审计、安全的性能与优化能力。

- **安全优先**：系统级操作默认参数化、最小权限、可审计（见 [安全设计](../technical/安全设计.md) 与 [安全回归审计](../security-regression.md)）。
- **本地优先**：不依赖云端账号；AI 能力仅基于本地规则/遥测（见 [ROADMAP](../ROADMAP.md) §5 非目标）。
- **可演进**：中长期能力（AI 建议、远程监控、插件、跨平台）以 OpenSpec spec 为需求锚点，渐进交付。

## 7. 非功能需求预算

| 类别 | 预算 / 目标 |
|------|-------------|
| 测试覆盖率 | 目标态：核心模块 ≥ 80%（**当前无覆盖率门禁**；落地任务见 `tasks.md` §1 R-08 / PR-13） |
| 应用体积 | Release 包增量更新优先，避免整包下发（R-09） |
| 兼容性 | Windows 10 / 11（x64）；跨平台为长期目标 R-11 |
| 安全性 | 命令执行 0 注入（SEC-001~004 基线）；其余基线见安全回归审计 |
| 可访问性 | 语义化结构；关键容器与交互元素具稳定标识（iced 侧经 `Tooltip` 文本标识） |
| 性能 | 监控轮询不阻塞 UI；大列表按需渲染；缺测时如实标注，不伪造数据 |

## 8. 相关文档

- 架构总览：[README.md](README.md) · 技术栈：[tech-stack.md](tech-stack.md) · Iced 重构计划：[iced-refactor-plan.md](iced-refactor-plan.md)
- 发展路线图：[ROADMAP.md](../ROADMAP.md) · 任务看板：[tasks.md](../tasks.md) / [tasks-done.md](../tasks-done.md)
- 文档导航：[INDEX.md](../INDEX.md) · 规范索引：[standards/README.md](../standards/README.md)
- 历史（Flutter 时代，已归档）：[development/架构设计.md](../development/架构设计.md) · [development/开发规范.md](../development/开发规范.md)
