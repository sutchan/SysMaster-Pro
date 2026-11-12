# 技术文档

> **本文档状态**：已于 **v1.8.214 文档同步轮** 更新为 **Rust 现行实现口径**——技术栈表由 Dart/Flutter/Provider/dio/fl_chart 改为 Rust/Iced/windows-rs，存储与测试章节改为指向子文档（消除重复），删除占位联系方式。头部「文档版本 / 对应应用版本」按项目约定（`docs/ARCHIVE.md` §5）冻结保留历史原貌，不回刷。
> **当前版本以根 `Cargo.toml` `[workspace.package].version` 为准**（v1.8.214）。现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**: Sut
**对应应用版本**: 1.8.205

> **🟢 纯 Rust 主线（已切换）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。

---

## 1. 技术文档概述

本目录收录 SysMaster-Pro 的核心技术文档，面向开发与测试人员，覆盖**开发环境搭建、安全设计、数据存储与访问、测试策略与方法**四个主题。各子文档是**唯一权威细节来源**，本文仅作索引与概览，避免与子文档重复而逐渐失真。

## 2. 技术文档结构

| 文档 | 主要内容 | 目标读者 |
| ---- | -------- | -------- |
| [开发环境搭建.md](开发环境搭建.md) | Rust 工具链、MSVC + Windows SDK、克隆构建、**与 CI 对齐的门禁命令**、常见问题 | 开发人员 |
| [安全设计.md](安全设计.md) | 安全原则、现行 Rust 分层、`sm-elevate` 提权模型（白名单 op + 一次性 token）、PID 复核 fail-closed、注册表契约 | 开发人员、架构师 |
| [数据存储与访问.md](数据存储与访问.md) | 两类落盘 JSON（偏好 / 窗口状态）、原子写与宽容解析语义、已弃用存储方案 | 开发人员 |
| [测试策略与方法.md](测试策略与方法.md) | 测试分层与门禁、单测约定、不漂移守卫 | 测试人员、开发人员 |

## 3. 核心技术栈（现行）

| 分类 | 技术 | 用途 |
| ---- | ---- | ---- |
| 开发语言 | **Rust 2021**（MSRV 1.99，工具链 `stable`） | 全栈唯一实现语言 |
| 桌面 UI | **Iced 0.14**（`crates/sm-ui`） | 10 屏原生窗口（Elm 架构：`State` + `Message` + `update` + `view`） |
| 系统交互 | **windows-rs**（`native` feature 门控） | 指标 / 进程 / 连接 / 硬件 / 启动项 / 清理 / 大文件采集 |
| 序列化 | **serde + serde_json** | 数据契约与落盘（`serde_json::to_string_pretty`） |
| 随机数 | **getrandom**（CSPRNG） | 提权一次性令牌生成 |
| 宿主 | **Tauri 2**（`src-tauri/`，独立 workspace） | 过渡宿主，CI 仍构建并交付二进制 |
| 站点 | **纯 HTML/CSS/JS**（`site/`） | 项目介绍页，无构建链、非应用前端 |
| 质量门禁 | **cargo fmt / clippy / cargo-deny / Node 门禁脚本** | 格式、静态检查、依赖许可与漏洞、版本一致性、200 行上限 |
| CI | **GitHub Actions**（`build.yml` 四 job + `release.yml`） | `rust` / `sm-ui` / `windows-app` / `auto-release` |

> 详细版本与依赖矩阵见 [`architecture/tech-stack.md`](../architecture/tech-stack.md)。

## 4. 开发流程

1. **需求分析**：对照 [`tasks.md`](../tasks.md) 确认范围与验收口径；
2. **设计与分层**：遵守 [`standards/architecture-spec.md`](../standards/architecture-spec.md) 的依赖方向（`sm-ui → sm-app → sm-sys → sm-core`，禁止反向）；
3. **开发**：实现 + 单元测试（同文件 `#[cfg(test)] mod tests` 或 `tests/` 集成测试）；
4. **自检**：格式 / clippy / 测试 / 两道 Node 门禁（命令见 [开发环境搭建.md](开发环境搭建.md) §4）；
5. **文档同步**：按 `CONTRIBUTING.md` §11 同步版本展示位、CHANGELOG 与受影响文档；
6. **提交与审查**：提交信息遵循项目规范，PR 描述含变更总结 + 动机 + 测试说明。

## 5. 文档维护

- **准确性优先**：文档内容必须与实际代码一致；与代码冲突时以代码为准并立即修订文档。
- **单一来源**：同一事实只在权威文档维护一处，其余位置改为链接，避免多处副本各自漂移。
- **不膨胀**：架构类文档不随功能 PR 膨胀，只在架构决策变更时更新。
- **历史留痕**：被取代的实现（如 Flutter/Dart 时代方案）保留在归档文档中并**显式标注归档**，不删除、不与现行规范混排。

## 6. 反馈渠道

- 问题反馈与需求：https://github.com/sutchan/SysMaster-Pro/issues
- 安全问题：请按仓库 Security Policy（`.github/SECURITY.md`）私下报告。
