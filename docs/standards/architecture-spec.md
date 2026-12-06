# 项目架构规范（纯 Rust 工作区）

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**作者**: Sut
**对应应用版本**: 1.8.225

> **当前主线：纯 Rust（Iced 0.14 桌面 UI + `crates/` 后端工作区 + windows-rs 原生 API）**。本文取代 v1.8.x（Flutter/Dart）时代的旧架构规范。旧版中 `lib/`、`modules/`、`providers/`、`screens/`、`Provider` 分层等 Flutter 描述**已全部作废**，仅作历史留痕。
>
> 架构硬约束（不漂移）见 `docs/openspec/AGENTS.md §0`：`sm-core/tests/no_frontend_drift.rs` 在 CI 拦截 React/TS/Node 前端回流。

## 1. 项目概述

SysMaster-Pro 是一款**仅适用于 Windows 10/11（64 位）**的系统性能优化工具，聚焦**系统资源监控**（CPU / 内存 / 磁盘 / 网络 / 进程 / 启动项）与**系统清理 / 优化**（临时文件清理、启动项管理、内存释放、系统优化）。当前唯一实现为纯 Rust 工作区，无 Web 前端。

- **系统语言**：Rust（edition 2021，`windows-rs` 原生 API）
- **桌面 UI（主线）**：Iced 0.14（纯 Rust，Elm 架构，`crates/sm-ui`）
- **过渡宿主**：Tauri 2（`src-tauri/`，独立 Cargo workspace；CI 仍构建并交付二进制，能力待 P3 移植进 `sm-ui` 后弃用）
- **介绍页**：`site/` 纯 HTML/CSS/JS，经 Tauri `frontendDist=../site` 作为资源内嵌，**不是应用前端**
- **版本唯一源**：仓库根 `VERSION`（纯文本 `X.Y.Z`）；`Cargo.toml`、双锁文件、站点/原型/文档头均为自动同步的消费者，正文不写死版本号（见 [`versioning.md`](versioning.md)）

## 2. 工作区与 crate 分层

根 `Cargo.toml` 的 `[workspace]` 成员：`sm-core` / `sm-sys` / `sm-elevate` / `sm-app` / `sm-ui`（均为 `version.workspace = true`）。各 crate 职责：

| crate | 层级 | 职责 | 依赖 |
|-------|------|------|------|
| `sm-core` | 核心层（底座） | 数据契约（`models`）、采样调度、维护编排（`IdleTrigger` / `MaintenanceExecutor` / `LogManager` / `LogArchive`）、网络解析（`net`）。**零 UI 依赖、零 windows-rs 依赖**，可无头单测 | serde / serde_json |
| `sm-sys` | 系统交互层 | Windows 采集（指标 / 进程 / 连接 / 硬件 / 启动项 / 清理 / 大文件 / 维护探针）。**已全部经 `windows-rs` 原生化**，不再有 PowerShell 调用；唯一外部进程是测速用的 `ping.exe`（参数经 `Command::arg` 独立传入，无注入面） | sm-core（+ `windows` 仅 `native` feature） |
| `sm-elevate` | 提权代理层 | 最小权限提权：白名单 op + 参数校验 + 一次性 token 握手（CSPRNG，SEC-012） | serde / getrandom（+ `windows` 仅 `native`） |
| `sm-app` | 业务编排层 | 应用用例组装、提权通道、`collection` IPC 门面，供宿主调用 | sm-core / sm-sys |
| `sm-ui` | 桌面 UI 层 | Iced 原生窗口（Elm 架构）。已落 10 屏：6 个基础屏（仪表盘 / 启动项 / 内存 / C 盘清理 / 系统优化 / 设置）+ 4 个专家屏（进程 / 网络连接 / 日志 / 定时维护）；`i18n/` 提供三语文案 | sm-core / sm-app / sm-sys(`native`) |

> `sm-sys` 与 `sm-elevate` 的 `windows` 依赖由 `native` feature 门控：根 workspace 纯 crate 可在无 Windows SDK 环境用 `cargo clippy/fmt` 验证；仅宿主 / `sm-ui` 开启 `native` 做实采。

## 3. 依赖方向（单向向下，禁止反向）

```
sm-ui  ──▶  sm-app  ──▶  sm-sys  ──▶  sm-core  （底座，零依赖）
   │           │
   └───────────┘（sm-ui 直接依赖 sm-core / sm-sys 以取模型与采集）
sm-elevate  ──▶ 被 sm-app 调用（独立叶子，仅依赖 serde / getrandom）
```

**规则**：

- 🔴 下层（`sm-core` / `sm-sys`）**不得**反向依赖上层（`sm-app` / `sm-ui`）；`sm-ui` 不被任何 crate 依赖。
- 🔴 无循环依赖；依赖以直接路径引入，不做全局单例滥用。
- 🟡 跨 crate 公开 API 经各 crate `lib.rs` 的 `pub use` 再导出，调用方从 crate 根引入。
- 🟡 `sm-core` 保持「零 UI / 零 windows-rs」契约，便于无头单测与复用（见 `sm-core/src/lib.rs` 头注释）。

## 4. 目录结构（现状）

```
SysMaster-Pro/
├── Cargo.toml              # 工作区成员 + [workspace.package]（版本消费者，由根 VERSION 同步）
├── crates/
│   ├── sm-core/  src/      # list_result · maintenance/（idle·log·mod·tests）· models/（7 模型）
│   │                      #   · net · prefs · window_state · window_state_io
│   ├── sm-sys/   src/      # cleanup/ · hardware/ · startup/ 子目录
│   │                      #   + cleanup.rs · connections.rs · connections_native.rs · metrics.rs
│   │                      #   + large_file.rs · maintenance_probe.rs · process.rs
│   ├── sm-elevate/ src/    # token.rs（CSPRNG 一次性握手）· ops.rs · validate.rs（`run_elevated` 占位，runas 未接线）
│   ├── sm-app/   src/      # collection IPC 门面 · ipc 契约（PlatformCall）· 用例编排
│   └── sm-ui/    src/      # main.rs · app.rs · screen.rs · nav.rs · prefs.rs · theme.rs
│                          #   · P1 六屏 dashboard/startup/memory/disk_cleanup/optimize/settings
│                          #   · P2 四屏 process(+rows/)·network·logs·maintenance · i18n/（mod·table）
├── src-tauri/             # Tauri 2 过渡宿主（独立 workspace；CI 仍构建并交付二进制）
├── site/                  # 纯 HTML 介绍页（Tauri 内嵌资源，非应用前端）
├── scripts/               # CI 门禁：version_sync/check_version_consistency · check_large_files
├── docs/                  # 项目文档（INDEX.md / ROADMAP.md / docs-changelog.md + 子目录）
└── .github/               # workflows · CONTRIBUTING.md · PULL_REQUEST_TEMPLATE.md
```

## 5. 模块设计原则

- **单一职责**：每个 crate / 模块只负责一个领域（采集、编排、UI、提权）。
- **核心零依赖**：`sm-core` 不引入 UI 框架或 Windows SDK，保证可无头测试与稳定复用。
- **原生优先 + 容错降级**：`sm-sys` 优先 windows-rs 原生；`native` 关闭或采集失败时返回 `Result<_, String>` 的 `Err`，缺测字段为 `None`；`sm-app` 门面以 `PlatformCall` 的 `Failed` / `Fallback` 上抛，禁止伪造数据（见 §7）。
- **可测试性**：采集与编排逻辑与 Iced 渲染解耦，便于 `#[cfg(test)]` 与 `tests/` 集成测试。
- **200 行拆分**：单源文件 >200 行按职责拆分为子模块 / 子目录（CI 拦截）。

## 6. 通信与状态机制（Iced / Elm 架构）

- **UI 架构**：`sm-ui` 采用 Iced 的 Elm 模式——`struct State` + 消息枚举 + `update()` + `view()`；异步用 `Task` / `Command` 发消息回主循环，**禁止在 `view()` 内阻塞或做 IO**。
- **数据采集**：`sm-app`/`sm-ui` 经 `sm-sys` 采集；`sm-core` 提供数据契约与采样/维护骨架，UI 状态由 Iced 各屏 `State` 承载。
- **不漂移**：无 React/TS/Node 前端；桌面 UI 仅 Rust（Iced），由 `no_frontend_drift.rs` 守卫。
- **用户偏好**：界面模式（简单 / 专家）、主题与界面语言在 `settings.rs` / `theme.rs` / `i18n/`，经 `sm-core::prefs` 以 JSON 原子写跨重启持久化（F-1 / F-4，`sysmaster_prefs.json`）。

## 7. 安全架构（最小权限）

- **命令执行**：一律 `Command::args` 参数数组，禁止 shell 拼接（防注入）；含外部路径的调用禁止命令行拼接，必要 PowerShell 走 base64 通道（`sm-sys/src/lib.rs` 安全契约）。
- **缺测诚实**：指标缺测返回 `None`，UI 显式标注「无数据」，禁止以 `0` / 占位值伪装（对应代码审查头号反模式「静默回退 / 虚假成功」）。
- **提权**：`sm-elevate` 一次性 token 由 OS CSPRNG（`getrandom`）生成（SEC-012），参数校验 + 白名单 op，最小权限。
- **输入校验**：PID `4 ≤ pid ≤ 65535` 且非系统进程；路径防 `..` / 根遍历 / 白名单；环境变量展开仅白名单键（`validate::expand_env`，SEC-013）。
- **密钥**：代码与日志不含密钥 / Token；敏感信息不入库。

## 8. 部署与 CI 架构

- **CI**：`.github/workflows/build.yml` 四个 job——`rust`（fmt / clippy / build / test / `--all-features` native 测试 / cargo-deny / 版本一致性 / 200 行 / 不漂移守卫）、`sm-ui`（Iced 独立重编译 job）、`windows-app`（构建 `src-tauri` release 产物，过渡宿主）、`auto-release`（三门禁全绿且 `main` push 时校验就绪门后推 tag）。
- **发布**：`release.yml` 在打 `v*.*.*` tag 时构建并发布 GitHub Release；`auto-release` 的**显式就绪门** `.github/RELEASE_READY` 当前为 `none`，WIP 版本不会自动发布；置位须与权威版本逐字符相等并经 PR 评审（见根 `CONTRIBUTING.md` §11.4）。
- **版本门禁**：根 `VERSION` 为唯一源；`scripts/version_sync.mjs` 自动同步 `Cargo.toml` / `src-tauri/Cargo.toml` / 双 `Cargo.lock` / README / CHANGELOG 锚点 / 原型×3 / site×2 / tauri.conf.json / 现行文档头，`scripts/check_version_consistency.mjs` 校验全部槽位。

## 9. 与既有规范的分工

- 架构 / 目录边界：本文 + `directory-structure.md`
- 命名 / 风格：`naming-conventions.md`
- 提交 / 分支 / PR / 版本：`CONTRIBUTING.md`
- 审查标准 / 流程 / 清单：`docs/code_review/`
- 迁移映射（Dart→Rust）：`docs/rust-migration/rust-migration-plan.md`

## 10. 术语统一

| 旧（Flutter，已作废） | 现（Rust 主线） |
|----------------------|------------------|
| `lib/screens` + `lib/services` + `lib/modules` | `crates/*/src` 模块（如 `sm-sys/src/metrics.rs`） |
| Provider / ChangeNotifier 状态层 | Iced 各屏 `State`（根 Model 在 `app.rs`）+ `sm-core` 模型/`prefs` |
| 原生采集 = `lib/services/*_io.dart` | `sm-sys`（windows-rs 原生为主；PowerShell 仅保留 base64 兜底通道，SEC-002） |
| Tauri 宿主 = 应用交付路径 | Tauri 宿主 = 过渡宿主（独立 workspace，CI 仍构建并交付 `sysmaster-tauri.exe`，待 P3 移植进 `sm-ui` 后弃用） |

## 11. 版本历史

| 版本 | 更新日期 | 更新内容 | 作者 |
|------|----------|----------|------|
| 1.8.225 | 2026-12-06 | 版本唯一源改为根 `VERSION`；新增同步/校验脚本与槽位清单，现行文档头纳入自动同步 | Sut |
| 1.8.203 | 2026-11-05 | PowerShell 兜底表述与 SEC-002 对齐；全仓文档同步轮（头部元信息随权威版本刷新） | Sut |
| 1.8.202 | 2026-11-04 | 由 Flutter/Dart 架构规范重写为纯 Rust 工作区架构（crates 分层 / 依赖方向 / Iced 状态 / 安全架构） | Sut |
| 1.8.166 | 2026-10-15 | 旧版：Flutter 架构规范（已作废） | Sut |
