# SysMaster-Pro

<p align="center">
  <strong>专业的 Windows 系统性能优化工具</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows%2010%2F11%20x64-0078D6?logo=windows" alt="Platform: Windows 10/11 x64">
  <img src="https://img.shields.io/badge/Language-Rust-orange?logo=rust" alt="Rust">
  <img src="https://img.shields.io/badge/UI-Iced%200.14-63A9D4?logo=rust" alt="UI: Iced 0.14 (pure Rust)">
  <img src="https://img.shields.io/badge/Version-v1.8.223--dev-F59E0B" alt="Version: v1.8.223-dev">
  <img src="https://img.shields.io/badge/License-GPL--2.0-blue" alt="License: GPL-2.0-only">
  <img src="https://img.shields.io/badge/Status-WIP%20%E9%87%8D%E6%9E%84%E4%B8%AD-EF4444" alt="Status: WIP rewrite in progress">
</p>

> 🔧 **纯 Rust 主线（已切换）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（windows-rs 原生 API）。
> **原 React/TS/Node 前端已彻底移除**，并由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防止回流（架构硬约束见 `docs/openspec/AGENTS.md §0`）。
> `src-tauri/`（Tauri 2 宿主）为**过渡宿主**：UI 主线已切至 `sm-ui`，但 CI `windows-app` job 与 `release.yml` 当前仍构建并交付 `sysmaster-tauri.exe`，待 P3 能力移植完成后弃用；`site/` 仅为纯 HTML 项目介绍页。**发布产物契约**（交付二进制目标态 = `sm-ui`，能力迁移清单）见 [`docs/ARCHIVE.md §5.1`](docs/ARCHIVE.md)。
> 任务拆分与里程碑见 **[docs/tasks.md §0](docs/tasks.md)**，路线图见 [docs/ROADMAP.md](docs/ROADMAP.md)。
> 当前版本号 v1.8.223 为**开发中版本**（10 屏已落地；CI 全绿且正式发版准备完成后切 v2.0.0），下方功能清单已标注「已落地 / 后续增强」。

---

## 简介

**SysMaster-Pro 是一款仅适用于 Windows 平台（Windows 10/11，64 位）的系统优化工具**，专注于**系统资源监控**与**系统清理 / 优化**，帮助 Windows 用户保持系统高效、稳定运行。下文罗列的能力范围包含已落地能力与规划目标，逐项可用状态见「主要功能」章节的 ✅ / 🚧 标注。

- **监控的系统资源类型**（以 `SystemMetric` 真实字段为准）：CPU 使用率与逐核心负载、内存（已用 / 总量 / 可用）、磁盘（系统盘已用 / 总量 / 可用）、网络上下行速率；另可枚举进程与启动项。**尚未接入**：GPU / 显存、CPU 温度与频率、页面文件、磁盘读写活动、按进程与适配器流量、重复文件检测、趋势图表（字段即使存在也恒为空，逐项状态见「主要功能」）。
- **清理与优化功能范围**：
  - **临时文件 / 缓存清理**：清理系统与应用程序产生的临时文件、缓存、日志及垃圾文件，释放磁盘空间（软删除至回收站，可恢复）。
  - **启动项管理**：查看并启用 / 禁用开机自启动程序，加快系统启动速度。
  - **内存优化**：一键释放可回收内存，提升系统响应速度。
  - **系统优化**：系统服务、网络适配器、虚拟内存等优化建议与一键执行。
  - **磁盘与维护**：磁盘空间分析、系统文件校验、碎片整理等维护任务。

界面简洁美观、操作便捷，支持面向普通用户与进阶用户的**双界面模式（简单版 / 专家版）**，是保持 Windows 系统高效稳定运行的得力助手。

> ⚠️ **仅支持 Windows 环境**：底层能力通过 `windows-rs` 原生 API 调用 Windows 系统接口（少量无法原生化的操作保留 PowerShell），**无法在 macOS、Linux 或其他非 Windows 操作系统上运行**，请确保在 Windows 10/11（64 位）环境下使用。

---

## 主要功能

> **状态口径**：✅ 已落地 = 后端采集能力 + Iced 屏已落盘（编译/运行以 CI `sm-ui` job 回传为准）；🚧 后续增强 = 产品目标功能，尚未实现，不代表当前可用。

### ✅ 已落地（Rust 主线当前能力）

**系统概览 / 实时指标（`dashboard.rs`）**
- 实时采集 CPU 使用率、内存（物理/可用）、磁盘（系统盘占用）、网络上下行速率（`windows-rs` 原生调用；GPU / CPU 频率 / 温度字段已预留、来源待接入，恒为空）

**内存清理（`memory.rs`）**
- 一键释放可回收内存（`trim_memory`），提升系统响应速度

**C 盘 / 系统清理（`disk_cleanup.rs`）**
- 扫描临时文件、缓存、日志等垃圾项并清理；删除先入回收站（软删除，可恢复）

**启动项管理（`startup.rs`）**
- 枚举注册表 Run/RunOnce、启动文件夹、服务、计划任务等来源
- 启用 / 禁用写回：三态如实显示 + 破坏性操作二次确认

**系统优化（`optimize.rs`）**
- 当前指标快照 + 清理 / 磁盘整理快捷动作入口

**设置（`settings.rs`）**
- 简单版 / 专家版界面模式切换、亮 / 暗主题切换、三语界面语言切换（F-4）
- 模式 / 主题 / 语言偏好跨重启持久化（F-1，`sysmaster_prefs.json`）

**专家版四屏（P2，v1.8.203 已落地）**
- 进程管理（`process.rs`）：枚举 / 结束进程（二次确认 + `expected_name` 身份复核）
- 网络连接（`network.rs`）：连接枚举 + 测速（目标语义校验，fail-closed）
- 日志查看（`logs.rs`）：归档索引 + 脱敏预览（日志文件读取未接入，如实标注）
- 定时维护（`maintenance.rs`）：清理 / 整理维护动作真实执行（空闲触发调度未接入，如实标注）

**后端系统能力（`crates/sm-sys`，供 UI 调用）**
- 进程枚举与结束（`terminate`，需谨慎操作）
- 大文件扫描、网络连接枚举、`ping` 连通性探测（离散参数调用，无 shell 拼接）
- 提权代理**骨架**（`sm-elevate`：CSPRNG 一次性 token + 5 类 op 白名单 + 参数校验）；⚠️ **`runas` 拉起与宿主 `--elevated` 分发尚未接线**，`run_elevated` 当前占位返回 `Err`，**不可视为已可用**（见 `docs/tasks.md` §A.1 G-3 / PR-08~11）

### 🚧 后续增强（目标功能，尚未实现）

**后续增强项**
- 资源使用趋势图表、性能阈值告警（声音 / 通知提醒）、性能分析报告导出
- 自定义清理规则、按内存阈值自动清理
- 重复文件检测、磁盘 SMART 健康度
- 按进程 / 适配器维度的流量统计、网络诊断工具增强
- 系统服务、网络适配器、虚拟内存的优化建议与一键执行
- 计划任务 CRUD 界面；维护任务（磁盘检查、系统文件校验、碎片整理）实时状态与结果
- 托盘图标、单实例、窗口状态记忆等能力由过渡宿主 `src-tauri` 移植进 `sm-ui`（P3）

### 界面模式（简单版 / 专家版）
- **简单版**：精简导航，仅展示核心高频功能，适合普通用户
- **专家版**：完整 10 屏（含 4 个专家专属屏），面向进阶用户
- 顶栏 / 设置页可即时切换；位于专家专属屏时切回简单版自动回到仪表盘，避免空屏
- 注：模式切换与偏好（模式 / 主题 / 语言）跨重启持久化均已落地（F-1 / F-4）

---

## 系统要求

| 项目 | 要求 |
|------|------|
| 操作系统 | Windows 10/11 (64 位) |
| 内存 | 至少 4GB RAM |
| 磁盘空间 | 至少 100MB 可用空间 |
| 处理器 | 支持 SSE2 指令集的 x64 处理器（现代 CPU 普遍满足） |
| Rust 版本 | MSRV **1.99**（`Cargo.toml` `[workspace.package].rust-version`；`rust-toolchain.toml` 锁 stable 通道） |
| 源码构建 | Rust stable-msvc 工具链（含 MSVC 链接器）；`cargo run -p sm-ui --locked` 运行 Iced 原生窗口，无需 WebView2 / Node |

---

## 快速开始

### 获取与运行（当前为开发版）

> ⚠️ **当前 v1.8.223 处于开发 WIP 阶段，尚未发布可用桌面安装包。**
> [GitHub Releases](https://github.com/sutchan/SysMaster-Pro/releases) 中的历史 tag（如 v1.8.11）属于**旧 Flutter 时代构建**，与当前 Rust 主线不兼容，请勿用于当前源码。CI 全绿且正式发版准备完成后将切 **v2.0.0** 并由 `release.yml` 发布正式产物（版本政策见 [docs/tasks.md §0.3](docs/tasks.md)）。

**从源码体验 Iced 桌面 UI**（推荐路径；需 Rust stable-msvc 工具链，无需 Node / WebView2）：

```bash
git clone https://github.com/sutchan/SysMaster-Pro.git
cd SysMaster-Pro
cargo run -p sm-ui --locked   # 启动纯 Rust 原生窗口（Iced 0.14）；--locked 与 CI 门禁一致
```

**过渡宿主 `src-tauri`**（Tauri 2 过渡宿主，仅供参考/能力移植；CI 仍构建并交付其 exe）：

```bash
cd src-tauri
cargo build --release --features custom-protocol --locked   # 与 CI windows-app / release.yml 一致
# 产物：src-tauri/target/release/sysmaster-tauri.exe（内嵌 site/ 静态介绍页，需 WebView2 Runtime，Win11 默认自带）
# 如需 NSIS 安装包，另装 tauri-cli 后执行 cargo tauri build
```

### 构建（GitHub Actions）

项目采用 **GitHub Actions 云端构建**，无需本地构建。两条流水线：

| 工作流 | 触发 | 作用 |
|---|---|---|
| `build.yml` | push `main`、PR → `main` | `cargo fmt/clippy/build/test`（含 `--all-features` native 测试）；`sm-ui`（Iced/wgpu）独立 job 隔离编译；cargo-deny 依赖审计；版本一致性门禁；不漂移守卫（禁止 React/TS/Node 回流）；**全绿后仍须 `.github/RELEASE_READY` 置为当前版本，`auto-release` 才推 tag** |
| `release.yml` | tag push（由 `auto-release` 自动触发）/ 手动 | 校验 tag 与 `Cargo.toml` 版本一致后构建、打包 zip + SHA256、发布 GitHub Release（正式用户下载入口；自动发布护栏：`RELEASE_READY` 已置位、`CHANGELOG.md` 须含该版本小节、tag 已存在则幂等跳过） |

> 项目介绍落地页 `site/` 部署主通道为 **EdgeOne Pages**；原 `pages.yml`（GitHub Pages 备用）已移除。

发布流程与细节见 [docs/build/ci-cd.md](docs/build/ci-cd.md)。

---

## 技术栈

| 领域 | 技术选型 |
|------|----------|
| 系统语言 | **Rust**（edition 2021，`windows-rs` 原生 API，`crates/` Cargo workspace） |
| 桌面 UI（主线） | **Iced 0.14**（纯 Rust、Elm 架构，`crates/sm-ui`） |
| 过渡宿主 | Tauri 2（`src-tauri`：过渡宿主，CI 仍构建交付二进制；托盘/单实例等能力待 P3 移植进 `sm-ui` 后弃用） |
| 后端分层 | `sm-core` 数据契约 / `sm-sys` 原生采集 / `sm-app` 编排门面 / `sm-elevate` 最小权限提权 |
| Web 前端 | **已移除 React/TS/Node**；由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫拦截回流（架构硬约束） |
| 本地存储 | JSON 文件（`serde`）：界面偏好 `sysmaster_prefs.json`（F-1/F-4）、窗口状态；过渡宿主侧 Tauri store 仅供参考 |
| 系统交互 | `windows-rs` 原生调用；PowerShell 仅保留无法原生化者 |
| 目标平台 | Windows 10/11 64 位 |
| 持续集成 | GitHub Actions：cargo fmt/clippy/build/test、`sm-ui` 独立 job、cargo-deny 依赖审计、版本一致性门禁、不漂移守卫 |

> 详细选型与迁移方案见 [docs/tasks.md §0](docs/tasks.md)；UI 不漂移硬约束见 [docs/openspec/AGENTS.md §0](docs/openspec/AGENTS.md)。

---

## 项目架构

> 以下为 **当前纯 Rust（Iced）主线** 的目录结构（React/TS 前端已移除；详见 [docs/tasks.md §0.1](docs/tasks.md) 与 [docs/openspec/AGENTS.md §0](docs/openspec/AGENTS.md)）。

```
SysMaster-Pro/
├── crates/
│   ├── sm-core/      # 无 UI 依赖：数据模型、指标/网络/进程/启动项契约、维护编排
│   ├── sm-sys/       # windows-rs 原生采集：指标(CPU/内存/磁盘/网络/ping)、进程、启动项、清理、大文件、连接
│   ├── sm-app/       # 业务编排与采集门面（collection / ipc 聚合）
│   ├── sm-elevate/   # 最小权限提权代理：一次性 token、白名单、参数校验
│   └── sm-ui/        # 桌面 UI 主线：Iced 0.14 原生窗口（10 屏已落盘：6 基础屏 + 4 专家屏）
├── src-tauri/        # Tauri 2 过渡宿主（CI 仍构建交付二进制；内嵌 site/ 介绍页，独立 Cargo workspace）
├── site/             # 纯 HTML/CSS/JS 项目介绍落地页（EdgeOne Pages 部署，非应用前端）
├── scripts/          # CI 门禁脚本（版本一致性、大文件检查等；Node 仅服务于门禁）
├── docs/             # 项目文档（任务 SSOT = docs/tasks.md；规范 = standards/；OpenSpec = openspec/）
├── docs/openspec/    # OpenSpec 行为契约（屏幕 ↔ Rust 模块映射）
└── docs/design/      # 设计系统与原型归档
```

> 详细架构规范见 [docs/standards/architecture-spec.md](docs/standards/architecture-spec.md)，Rust 迁移映射见 [docs/rust-migration/rust-migration-plan.md](docs/rust-migration/rust-migration-plan.md)。

---

## 界面预览（屏位状态）

> ✅ = `crates/sm-ui` 已落盘（编译以 CI `sm-ui` job 为准）；🚧 = 后续增强目标，尚未实现。

| 页面 | 说明 | 状态 |
|------|------|------|
| 系统概览（仪表盘） | 系统状态总览，核心指标实时呈现 | ✅ 已落地 |
| 启动项管理 | 枚举并启用/禁用开机自启动项（三态 + 二次确认） | ✅ 已落地 |
| 内存清理 | 一键释放可回收内存 | ✅ 已落地 |
| C 盘清理（系统清理） | 垃圾项扫描与一键清理（软删除入回收站） | ✅ 已落地 |
| 系统优化 | 指标快照 + 清理/整理快捷动作 | ✅ 已落地 |
| 设置 | 界面模式（简单/专家）、亮暗主题、三语切换 + 偏好持久化 | ✅ 已落地 |
| 进程管理 | 查看和管理运行中的进程（二次确认） | ✅ 已落地（专家版） |
| 网络连接 / 网络监控 | 连接枚举与测速 | ✅ 已落地（专家版） |
| 日志查看 | 归档索引 + 脱敏预览（日志文件读取未接入） | ✅ 已落地（部分） |
| 定时维护 | 清理 / 整理维护动作真实执行（空闲调度未接入） | ✅ 已落地（部分） |
| 磁盘深度分析 | 空间可视化、大文件定位、重复文件检测 | 🚧 规划中（后续增强） |
| 清理历史 | 历史清理记录回溯 | 🚧 规划中（后续增强） |
| 关于 | 版本信息与开源说明 | 🚧 规划中（后续增强） |

---

## 界面语言

- **语言优先级（全局规范）**：1. 简体中文（`zh-CN`，默认）→ 2. 繁体中文（`zh-TW`）→ 3. English（`en`）
- F-4（v1.8.204）已接入三语 i18n：文案集中于 `crates/sm-ui/src/i18n/` 字符串表，**新增文案三语必须齐全**（单测保证非空）
- 设置屏提供语言切换，**即时生效**并随界面偏好跨重启持久化（`sysmaster_prefs.json` 的 `language` 键）
- 日期与数字按系统区域格式显示

---

## 功能亮点

**已具备**
- **实时监控**: CPU / 内存 / 磁盘 / 网络指标持续采集，及时发现资源占用异常
- **安全清理**: 识别临时文件与缓存并释放磁盘空间；清理项先入回收站（软删除），可恢复
- **内存释放**: 一键回收可复用内存，提升响应速度
- **简洁界面**: 纯 Rust 原生窗口，亮 / 暗主题，操作直观
- **双界面模式**: 简单版 / 专家版完整 10 屏，兼顾易用与进阶

**目标特性（规划中）**
- **一键全面优化**: 聚合服务、网络、虚拟内存等建议并一键执行
- **定时维护**: 计划任务与系统维护定期自动运行
- **深度磁盘分析 / 历史回溯 / 日志文件读取**: 后续增强逐步补齐

---

## 文档导航

| 文档 | 说明 |
|------|------|
| [docs/INDEX.md](docs/INDEX.md) | 项目文档总导航 |
| [docs/standards/architecture-spec.md](docs/standards/architecture-spec.md) | 架构分层与模块规范 |
| [docs/features/README.md](docs/features/README.md) | 功能模块总览与映射 |
| [docs/openspec/README.md](docs/openspec/README.md) | OpenSpec 规范体系索引 |
| [交互原型（归档）](docs/design/prototype/prototype.html) | 交互原型（已归档至 docs/design/prototype/） |
| [CHANGELOG.md](CHANGELOG.md) | 版本更新日志 |

---

## 常见问题

### Q: 内存清理安全吗？
A: 是的。内存清理功能只会释放已分配但可回收的内存，不会影响正在运行的程序。

### Q: 结束进程会有什么后果？
A: 结束系统关键进程可能导致系统不稳定。请仅结束您确认安全的进程。

### Q: 如何禁用开机自启动？
A: 在"启动项管理"页面，找到要禁用的程序，将开关关闭即可。

### Q: 误删了文件怎么办？
A: 清理功能删除的文件和目录会先移入 Windows 回收站（软删除），可从回收站恢复。如需彻底释放空间，请在清理完成后手动清空回收站；当前「C 盘清理」屏仅提供「开始清理」按钮，**没有「清空回收站」勾选项**。

---

**版本**: v1.8.223-dev（开发中 WIP；正式发布待切 v2.0.0）
**状态**: 纯 Rust 主线（Iced，10 屏已落地；尚未发布安装包）
**许可证**: GPL-2.0-only（见 [LICENSE](LICENSE)）
**界面语言**: 简体中文（默认）→ 繁体中文 → English（`crates/sm-ui/src/i18n/` 三语表，设置屏可切换）

---

## 版本历史

详见 [CHANGELOG.md](CHANGELOG.md)

---

## 反馈与支持

- 问题反馈: [GitHub Issues](https://github.com/sutchan/SysMaster-Pro/issues)
- 项目地址: [GitHub](https://github.com/sutchan/SysMaster-Pro)
- 详细文档: [docs/INDEX.md](docs/INDEX.md)

---

**SysMaster-Pro** - 让您的 Windows 系统更高效、更稳定！
