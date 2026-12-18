# SysMaster-Pro 文档导航

**文档版本**: 1.8.225
**更新日期**: 2026-12-07
**作者**: Sut
**对应应用版本**: 1.8.225

> **🟢 纯 Rust 主线（已切换，当前版本以仓库根 `VERSION` 为准）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为**过渡宿主**（独立 workspace）：UI 主线已切至 `sm-ui`，但 **CI `windows-app` job 与 `release.yml` 当前仍构建并上传 `sysmaster-tauri.exe`**，待 P3 移植完成后才弃用；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见根 [`CONTRIBUTING.md`](../CONTRIBUTING.md) 与 [`standards/README.md`](standards/README.md)，归档清单见 [`ARCHIVE.md`](ARCHIVE.md)，任务追踪见 [`tasks.md`](tasks.md)。

> 2026-10-01 目录结构重构：docs/ 子目录索引文档统一改名为 `README.md`（原 `spec.md`，避免与 `openspec/specs/*/spec.md` 同名歧义），规范类文档集中到 `docs/standards/`，docs 根目录只保留 `INDEX.md` / `ROADMAP.md` / `docs-changelog.md` 三个索引级文件。

---

## 1. 项目简介

SysMaster-Pro 是一款**仅适用于 Windows 平台（Windows 10/11，64 位）**的系统性能与优化工具，专注于**系统资源监控**与**系统清理 / 优化**两大核心能力。

- **监控的系统资源**：CPU、内存、磁盘、网络的实时使用情况，以及进程、启动项等系统运行状态。
- **清理与优化范围**：临时文件 / 缓存清理、启动项管理、内存优化、系统优化（系统服务 / 网络适配器 / 虚拟内存）、磁盘空间分析与系统维护。

原基于 Flutter 框架开发（v1.8.x 主线）；现已完成**纯 Rust 重构**：桌面 UI 为 Iced 0.14（`crates/sm-ui`），后端为 `crates/` 工作区（`sm-core`/`sm-sys`/`sm-elevate`/`sm-app`），Dart/Flutter 栈、npm 工程与 React/TS 前端已整体移除。`src-tauri/`（Tauri 2）为**过渡宿主**（独立 workspace，CI 仍构建交付二进制，待 P3 移植进 `sm-ui` 后弃用）；`site/` 仅为纯 HTML 介绍页。**仅支持 Windows 10/11（64 位）**。

### 1.1 主要功能

| 功能 | 说明 |
|------|------|
| 性能监控 | 实时监控 CPU、内存、磁盘和网络性能 |
| 内存清理 | 智能清理系统与应用程序内存，释放物理内存 |
| 系统优化 | 优化系统设置，提升启动和运行速度 |
| 系统清理 | 清理系统垃圾文件，释放磁盘空间 |
| 进程管理 | 管理和监控系统进程，优化资源使用 |
| 系统维护 | 定期执行维护任务，保持系统健康 |

---

## 2. 文档目录

### 2.0 现行文档集（L2 · 用户与接口文档，优先阅读）

> 本组为**描述当前代码实现的现行文档**，权威链：`CONTRIBUTING.md`（SSOT）→ `ARCHIVE.md`（归档治理）→ 本文件（总导航）。历史 Flutter / React 文档见 §2.3 / §2.4（L3 冻结档案，**不得作为现行实现依据**）。

| 文档 | 说明 |
|------|------|
| [**现行文档集索引**](current/README.md) | L2 入口、版本控制信息、使用约定 |
| [项目概述](current/01-overview.md) | 背景、目标 / 非目标、技术栈选型、架构设计、实现边界 |
| [安装部署](current/02-installation.md) | 环境依赖、配置步骤、多环境方案、验证方法 |
| [功能模块](current/03-features.md) | 10 屏、13 个 IPC 命令、业务流程图、关键逻辑 |
| [API 接口](current/04-api.md) / [OpenAPI 3.1](current/openapi.yaml) | 调用约定、返回封装、错误码、13 个命令、事件契约 |
| [用户操作指南](current/05-user-guide.md) | 角色权限、操作流程图、逐屏步骤、结果判读 |
| [FAQ 与故障排除](current/06-faq.md) | 症状索引、常见问题、排查工作流 |
| [优化建议 / 未来展望](current/07-optimization.md) | 背景 / 方案 / 预期效果 / 优先级标准化建议 |

### 2.1 项目总览

| 文档 | 说明 |
|------|------|
| [项目定义和规范](architecture/project.md) | 项目定义和规范 |
| [技术栈](architecture/tech-stack.md) | 技术栈与依赖说明（纯 Rust crates 工作区 + Iced；`site/` 仅为介绍页） |
| [应用变更日志](../CHANGELOG.md) | 应用版本变更记录（最新小节为准） |
| [**开发规范（唯一权威 SSOT）**](../CONTRIBUTING.md) | 术语基线 / 编码风格 / 命名 / 目录 / 提交 / 分支 / 审查 / 版本 / CI 矩阵 / 文档治理 / 安全红线 |
| [**文档结构与归档治理**](ARCHIVE.md) | 三层文档模型、L3 归档清单、冻结规则、统一横幅模板、受保护对象 |
| [规范细则地图](standards/README.md) | `docs/standards/` 12 份细则 + 1 份地图（README）的入口与更新触发 |
| [安全回归审计](security-regression.md) | SEC-001~013 逐条对照实现状态 |
| [项目状态（STATE）](STATE.md) | 跨轮状态与已知坑唯一入口（当前任务 / 待 CI / 下一步） |
| [文档格式规范](standards/doc-format.md) | 文档编写格式规范（头部四字段、模板用 `X.Y.Z` 占位符） |

### 2.2 系统架构

| 文档 | 说明 |
|------|------|
| [系统架构](architecture/README.md) | 系统整体架构设计 |
| [项目架构规范](standards/architecture-spec.md) | 架构分层规范 |
| [模块详细设计规范](standards/module-design-spec.md) | 模块设计细则 |

### 2.3 开发文档（R-13 前 Flutter 历史归档）

> 📌 **归档提示**：`development/` 下文档为 **R-13 前的 Flutter/Dart 开发文档**，已随重构归档，非现行规范；现行以 `crates/`（纯 Rust Iced 主线）为准，`src-tauri/` 为过渡参考、`site/` 仅为介绍页。

| 文档 | 说明 |
|------|------|
| [开发指南](development/README.md) | 开发流程和规范（历史） |
| [开发规范](development/开发规范.md) | 编码与协作规范（历史） |
| [UI 规范](development/ui_specification.md) | 用户界面设计规范（历史） |
| [Windows 应用构建规范](development/windows_app_build_spec.md) | Windows 平台构建指南（历史） |
| [开发者指南](development/developer-guide.md) | 开发者使用指南（历史） |
| [架构设计](development/架构设计.md) | 详细架构设计（历史） |
| [VS2026 支持](development/VS2026_SUPPORT.md) / [Flutter VS2026 升级](development/UPGRADE_FLUTTER_VS2026.md) | Windows 10/11 兼容说明（历史，Flutter 相关） |

### 2.4 功能模块（R-13 前 Flutter 历史归档）

> 📌 **归档提示**：`features/`、`openspec/` 均为 **R-13 前的 Flutter/Dart 历史文档**，已随重构归档，非现行规范；现行以 `crates/`（纯 Rust Iced 主线）为准，`src-tauri/` 为过渡参考、`site/` 仅为介绍页。

| 模块文档 | 对应 openspec feature |
|----------|----------------------|
| [功能模块概述](features/README.md) | 功能模块总览与映射（历史） |
| [内存清理模块](features/内存清理模块.md) | memory-cleaner（历史） |
| [启动项管理模块](features/启动项管理模块.md) | startup-manager（历史） |
| [性能监控模块](features/性能监控模块.md) | performance-monitor（历史） |
| [日志管理模块](features/日志管理模块.md) | log-viewer（历史） |
| [系统优化模块](features/系统优化模块.md) | system-optimizer（历史） |
| [网络监控模块](features/网络监控模块.md) | network-monitor（历史） |
| [进程管理模块](features/进程管理模块.md) | process-manager（历史） |
| [设置模块](features/设置模块.md) | settings（历史） |
| [界面模式模块](features/界面模式模块.md) | design-system（全局约束，历史） |

> 各模块历史规范见 `openspec/specs/<feature>/spec.md`（共 10 个历史 feature + 3 个占位 spec，R-13 前 Flutter 时代，已归档）。

#### 当前 Iced 主线屏位（`crates/sm-ui`）

桌面应用为纯 Rust Iced UI（每屏一个 `.rs` 模块），屏位状态与功能清单以根 `README.md`「主要功能 / 界面预览」为准：

| 屏 | 实现文件 | 状态 |
|----|----------|------|
| 系统概览 | `sm-ui/src/dashboard.rs` | ✅ 已落地 |
| 启动项管理 | `sm-ui/src/startup.rs` | ✅ 已落地 |
| 内存清理 | `sm-ui/src/memory.rs` | ✅ 已落地 |
| C 盘清理 | `sm-ui/src/disk_cleanup.rs` | ✅ 已落地 |
| 系统优化 | `sm-ui/src/optimize.rs` | ✅ 已落地 |
| 设置 | `sm-ui/src/settings.rs` | ✅ 已落地 |
| 进程管理 | `sm-ui/src/process.rs`（行渲染拆至 `process/rows.rs`） | ✅ 已落地（CI `sm-ui` job 编译 + 单测） |
| 网络连接 | `sm-ui/src/network.rs` | ✅ 已落地（CI `sm-ui` job 编译 + 单测） |
| 日志查看 | `sm-ui/src/logs.rs` | ✅ 已落地（**日志文件读取未接入**，UI 如实标注） |
| 定时维护 | `sm-ui/src/maintenance.rs` | ✅ 已落地（**空闲触发调度未接入**，UI 如实标注） |

> 公共模块：`sm-ui/src/main.rs`（入口）· `app.rs`（根 Model + 根 Message）· `screen.rs`（10 屏位枚举 + `is_expert()`）· `nav.rs`（令牌配色侧栏）· `prefs.rs`（偏好类型化映射）· `theme.rs`（主题令牌）。
> 元素标识：iced 0.14 无通用 `Id`/`id()` API，稳定标识改用 `Tooltip` 文本（`nav:*` / `btn:*` / `screen:*`）。

> 历史说明：早期 Tauri 宿主过渡期的 `site/` 路由表（`/system-info` 等 18 条）已随纯 Rust 重构作废；`site/` 现仅为纯 HTML 项目介绍页（经 Tauri 内嵌），不再承载应用导航。

### 2.5 安装部署（R-13 前 Flutter 历史归档）

> 📌 **归档提示**：`installation/` 下文档为 **R-13 前的 Flutter/Dart 安装部署文档**，已随重构归档；现行安装 / 发布以 GitHub Actions 构建与发布流程（见 [CI/CD 与发布分发](build/ci-cd.md)）为准（正式 Release 待切 v2.0.0 后开启）。

| 文档 | 说明 |
|------|------|
| [安装部署](installation/README.md) | 安装部署总览（历史） |
| [安装说明](installation/安装说明.md) | 系统安装说明（历史） |
| [配置指南](installation/配置指南.md) | 系统配置指南（历史） |

### 2.6 运维文档

| 文档 | 说明 |
|------|------|
| [运维文档](operations/README.md) | 运维文档总览 |
| [性能优化指南](operations/性能优化指南.md) | 性能优化建议 |
| [故障排查指南](operations/故障排查指南.md) | 常见故障定位与解决 |
| [日常维护指南](operations/日常维护指南.md) | 日常维护操作 |
| [版本恢复指南](operations/版本恢复指南.md) | 版本升级与回滚 |
| [系统监控指南](operations/系统监控指南.md) | 系统监控配置 |

### 2.7 技术文档

| 文档 | 说明 |
|------|------|
| [技术总览](technical/README.md) | 技术文档总览 |
| [安全设计](technical/安全设计.md) | 安全架构与最佳实践 |
| [开发环境搭建](technical/开发环境搭建.md) | 开发环境配置（历史归档；现行仅需 Rust stable-msvc，见 README「快速开始」） |
| [数据存储与访问](technical/数据存储与访问.md) | 数据持久化设计 |
| [测试策略与方法](technical/测试策略与方法.md) | 测试方法论（Rust：cargo test） |

### 2.8 测试文档

| 文档 | 说明 |
|------|------|
| [测试文档](testing/README.md) | 测试文档总览 |
| [功能测试指南](testing/功能测试指南.md) | 功能测试方法 |
| [单元测试指南](testing/单元测试指南.md) | 单元测试规范 |
| [性能测试指南](testing/性能测试指南.md) | 性能测试方法 |
| [测试执行流程](testing/测试执行流程.md) | 测试执行流程 |
| [测试用例设计](testing/测试用例设计.md) | 用例设计规范 |
| [集成测试指南](testing/集成测试指南.md) | 集成测试方法 |
| [测试报告模板](testing/测试报告模板.md) | 测试报告填写模板 |

### 2.9 用户指南

| 文档 | 说明 |
|------|------|
| [用户指南总览](user-guide/README.md) | 用户指南索引 |
| [使用指南](user-guide/user_guide.md) | 全面使用说明 |
| [使用技巧](user-guide/使用技巧.md) | 实用技巧 |
| [常见问题](user-guide/常见问题.md) | 常见问题解答 |
| [操作指南](user-guide/操作指南.md) | 分步操作指引 |

### 2.10 规范文档（docs/standards/）

全局编码、架构、设计、国际化、测试与错误处理规范集中收纳于此目录，正文一律中文、文件名英文。各规范职责/约束/更新流程见 **[规范总览 README](standards/README.md)**。

| 文档 | 说明 |
|------|------|
| [规范总览（地图）](standards/README.md) | 12 项规范的职责/约束/更新流程地图 + 文档维护总流程 |
| [项目架构规范](standards/architecture-spec.md) | 架构分层与 crate 边界（纯 Rust 工作区分层） |
| [模块详细设计规范](standards/module-design-spec.md) | 各功能模块设计契约（Rust 实现锚点映射） |
| [目录结构规范](standards/directory-structure.md) | 源码（`crates/`）与文档目录组织规范（现行） |
| [文档格式规范](standards/doc-format.md) | Markdown 格式与元信息 |
| [版本号管理规范](standards/versioning.md) | 根 `VERSION` 唯一源、槽位同步、发布门禁与回滚规则 |
| [GitHub SEO/GEO 规范](standards/github-seo.md) | About / Topics / README / Release / Wiki 口径与体检脚本 |
| [命名与代码风格规范](standards/naming-conventions.md) | 命名与风格约定（Rust：snake_case / UpperCamelCase） |
| [测试规范](standards/testing-standard.md) | 测试分类、位置、命名（Rust：cargo test） |
| [国际化(L10n)规范](standards/l10n-standard.md) | 国际化规范（F-4：三语已接入，简体中文默认 → 繁体 → 英语） |
| [数据模型与状态管理规范](standards/state-management.md) | 数据与状态管理（`sm-core` 模型 + Iced `State`） |
| [错误处理与日志规范](standards/error-handling.md) | 错误与日志规范（`Result<T, String>` / `PlatformCall<T>` / `Option`；无 `thiserror`，日志写入方未接入） |
| [UI 组件设计规范](standards/ui-component-spec.md) | UI 组件层次与目录（Iced 屏 / 组件 / 主题令牌） |
| [代码审查速查清单](code_review/checklist.md) | 代码审查要点（配合 standard.md/process.md） |

---

## 3. OpenSpec 规范（已归档）

OpenSpec 规范体系（**R-13 前的 Flutter/Dart 规范，已归档，仅供回溯**）索引见 [openspec/README.md](openspec/README.md)；含 10 个历史 feature 的 `spec.md`（位于 `openspec/specs/<feature>/`）与 3 个 `status: planned` 占位 spec（`ai-recommend` / `remote-monitor` / `plugin-system`）。**定位为历史需求锚点**：其中行为描述（如三档清理级别、趋势图、2s/60s 分层刷新）为当年需求，**不构成现行实现契约**，实现状态以 [tasks.md](tasks.md) 与 `crates/` 源码为准。跨会话协作 SOP 见 [openspec/AGENTS.md](openspec/AGENTS.md)。

---

## 4. 设计文档

| 文档 | 说明 |
|------|------|
| [设计系统](design/design_system.md) | 设计令牌与主题规范 |
| [组件库](design/component_library.md) | UI 组件规范 |
| [交互标准](design/interaction_standards.md) | 交互行为规范 |
| [交互原型（归档）](design/prototype/prototype.html) | 高保真交互原型（M-24 后归档至 docs/design/prototype/） |

---

### 4.1 发展与运维文档

| 文档 | 说明 |
|------|------|
| [发展路线图](ROADMAP.md) | 战略方向 / 非目标 / 状态定义（路线图）；任务追踪见 tasks.md §0 / §1；R-13 已完成 |
| [任务清单](tasks.md) | **未完成任务清单（活跃视图）**：7 项工程任务（5 项为门控）+ 10 项开放路线图（R-02/R-03/R-05/R-06/R-07/R-08/R-09/R-10/R-11/R-12），含第 62 轮起轮次摘要；已完成明细与第 1~61 轮审查史归档于 [`tasks-done.md`](tasks-done.md) |
| [Rust 迁移规格](rust-migration/rust-migration-plan.md) | Rust 迁移映射参考（Dart→Rust 分层映射、行为契约、Windows API 对照）；进度以 tasks.md §0 为准 |
| [CI/CD 与发布分发](build/ci-cd.md) | GitHub Actions 流水线、产物与签名策略（纯 Rust cargo 门禁，无 Node 前端） |

---

## 5. 文档更新

文档会定期更新以反映系统最新状态。重要变更记录在 [CHANGELOG.md](../CHANGELOG.md)，文档层变更单独记录于 [docs-changelog.md](docs-changelog.md)。

---

## 6. 联系方式

| 渠道 | 地址 |
|------|------|
| 项目地址 | [GitHub](https://github.com/sutchan/SysMaster-Pro) |
| 问题反馈 | [GitHub Issues](https://github.com/sutchan/SysMaster-Pro/issues)（优先） |
| 讨论区 | [GitHub Discussions](https://github.com/sutchan/SysMaster-Pro/discussions) |
| 开发者 | Sut |

---

**SysMaster-Pro** - 为您的 Windows 系统提供专业的性能优化解决方案。
