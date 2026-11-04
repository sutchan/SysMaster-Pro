# SysMaster-Pro

<p align="center">
  <strong>专业的 Windows 系统性能优化工具</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows%2010%2F11%20x64-0078D6?logo=windows" alt="Platform: Windows 10/11 x64">
  <img src="https://img.shields.io/badge/Language-Rust-orange?logo=rust" alt="Rust">
  <img src="https://img.shields.io/badge/UI-Iced%200.13-63A9D4?logo=rust" alt="UI: Iced 0.13 (pure Rust)">
  <img src="https://img.shields.io/badge/Version-v1.8.201--dev-F59E0B" alt="Version: v1.8.201-dev">
  <img src="https://img.shields.io/badge/License-GPL--2.0-blue" alt="License: GPL-2.0-only">
  <img src="https://img.shields.io/badge/Status-WIP%20%E9%87%8D%E6%9E%84%E4%B8%AD-EF4444" alt="Status: WIP rewrite in progress">
</p>

> 🔧 **纯 Rust 重构进行中**：桌面 UI 已锁定 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（windows-rs 原生 API）。
> **原 React/TS/Node 前端已彻底移除**，并由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防止回流（架构硬约束见 `docs/openspec/AGENTS.md §0`）。
> `src-tauri/`（Tauri 2 宿主）暂留作过渡参考、已退出应用交付路径；`site/` 仅为纯 HTML 项目介绍页。
> 任务拆分与里程碑见 **[docs/tasks.md §0](docs/tasks.md)**，路线图见 [docs/ROADMAP.md](docs/ROADMAP.md)。
> 当前版本号 v1.8.201 为**开发中版本**（CI 全绿且 P2 屏落地后才切 v2.0.0 并发布），下方功能清单已标注「已落地 / 规划中」。

---

## 简介

**SysMaster-Pro 是一款仅适用于 Windows 平台（Windows 10/11，64 位）的系统优化工具**，专注于**系统资源监控**与**系统清理 / 优化**，帮助 Windows 用户保持系统高效、稳定运行。下文罗列的能力范围包含已落地能力与规划目标，逐项可用状态见「主要功能」章节的 ✅ / 🚧 标注。

- **监控的系统资源类型**：实时观测 CPU（使用率 / 频率 / 进程占用）、内存（物理内存 / 可用内存 / 虚拟内存页面文件）、磁盘（各分区空间占用 / 读写活动 / 大文件与重复文件）、网络（实时上传下载速率 / 连接状态 / 按进程与适配器流量），以及进程、启动项等系统运行状态。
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

> **状态口径**：✅ 已落地 = 后端采集能力 + Iced 屏已落盘（编译/运行以 CI `sm-ui` job 回传为准）；🚧 规划中 = 产品目标功能，尚未在 Iced 主线实现，不代表当前可用。

### ✅ 已落地（Rust 主线当前能力）

**系统概览 / 实时指标（`dashboard.rs`）**
- 实时采集 CPU 使用率/频率、内存（物理/可用/页面文件）、磁盘分区占用、网络上下行速率（`windows-rs` 原生调用）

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
- 简单版 / 专家版界面模式切换、亮 / 暗主题切换

**后端系统能力（`crates/sm-sys`，供 UI 调用）**
- 进程枚举与结束（`terminate`，需谨慎操作）
- 大文件扫描、网络连接枚举、`ping` 连通性探测（离散参数调用，无 shell 拼接）
- 提权代理（`sm-elevate`：一次性 token + 白名单 + 参数校验，最小权限）

### 🚧 规划中（目标功能，尚未在 Iced 主线落地）

**P2 四屏（专家版屏位）**
- 进程管理屏、网络连接屏、日志查看屏、定时维护屏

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
- **专家版**：预留全部功能位（含上述 P2 专家屏），面向进阶用户
- 顶栏 / 设置页可即时切换；位于专家专属屏时切回简单版自动回到仪表盘，避免空屏
- 注：模式切换框架已落地；用户偏好的跨次启动持久化列入 P2（见 `docs/tasks.md` F-1）

---

## 系统要求

| 项目 | 要求 |
|------|------|
| 操作系统 | Windows 10/11 (64 位) |
| 内存 | 至少 4GB RAM |
| 磁盘空间 | 至少 100MB 可用空间 |
| 处理器 | 支持 SSE2 指令集的 x64 处理器（现代 CPU 普遍满足） |
| 源码构建 | Rust stable-msvc 工具链；`cargo run -p sm-ui` 运行 Iced 原生窗口无需 WebView2 / Node |

---

## 快速开始

### 获取与运行（当前为开发版）

> ⚠️ **当前 v1.8.201 处于纯 Rust 重构 WIP 阶段，尚未发布可用桌面安装包。**
> [GitHub Releases](https://github.com/sutchan/SysMaster-Pro/releases) 中的历史 tag（如 v1.8.11）属于**旧 Flutter 时代构建**，与当前 Rust 主线不兼容，请勿用于当前源码。待 P2 屏落地、CI 全绿后将切 **v2.0.0** 并由 `release.yml` 发布正式产物（版本政策见 [docs/tasks.md §0.3](docs/tasks.md)）。

**从源码体验 Iced 桌面 UI**（推荐路径；需 Rust stable-msvc 工具链，无需 Node / WebView2）：

```bash
git clone https://github.com/sutchan/SysMaster-Pro.git
cd SysMaster-Pro
cargo run -p sm-ui        # 启动纯 Rust 原生窗口（Iced 0.13）
```

**过渡宿主 `src-tauri`**（Tauri 2，已退出应用交付路径，仅供参考/能力移植）：

```bash
cd src-tauri
cargo tauri build         # 内嵌 site/ 静态介绍页；需 WebView2 Runtime（Win11 默认自带）
# 产物：src-tauri/target/release/ 可执行文件；bundle/ 安装包（NSIS）
```

### 构建（GitHub Actions）

项目采用 **GitHub Actions 云端构建**，无需本地构建。两条流水线：

| 工作流 | 触发 | 作用 |
|---|---|---|
| `build.yml` | push `main`、PR → `main` | `cargo fmt/clippy/build/test`（含 `--all-features` native 测试）；`sm-ui`（Iced/wgpu）独立 job 隔离编译；cargo-deny 依赖审计；版本一致性门禁；不漂移守卫（禁止 React/TS/Node 回流） |
| `release.yml` | push tag `v*.*.*` / 手动 | 校验 tag 与 `Cargo.toml` 版本一致后构建、打包 zip + SHA256、发布 GitHub Release（正式用户下载入口；当前 WIP 阶段不触发） |

> 项目介绍落地页 `site/` 部署主通道为 **EdgeOne Pages**；原 `pages.yml`（GitHub Pages 备用）已移除。

发布流程与细节见 [docs/build/ci-cd.md](docs/build/ci-cd.md)。

---

## 技术栈

| 领域 | 技术选型 |
|------|----------|
| 系统语言 | **Rust**（edition 2021，`windows-rs` 原生 API，`crates/` Cargo workspace） |
| 桌面 UI（主线） | **Iced 0.13**（纯 Rust、Elm 架构，`crates/sm-ui`） |
| 过渡宿主 | Tauri 2（`src-tauri`：暂留参考、已退出交付路径；托盘/单实例等能力待 P3 移植进 `sm-ui` 后弃用） |
| 后端分层 | `sm-core` 数据契约 / `sm-sys` 原生采集 / `sm-app` 编排门面 / `sm-elevate` 最小权限提权 |
| Web 前端 | **已移除 React/TS/Node**；由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫拦截回流（架构硬约束） |
| 本地存储 | JSON 文件（`serde`）+ Tauri store（过渡宿主侧） |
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
│   └── sm-ui/        # 桌面 UI 主线：Iced 0.13 原生窗口（6 屏已落盘，P2 四屏规划中）
├── src-tauri/        # Tauri 2 过渡宿主（已退出交付路径；内嵌 site/ 介绍页，独立 Cargo workspace）
├── site/             # 纯 HTML/CSS/JS 项目介绍落地页（EdgeOne Pages 部署，非应用前端）
├── scripts/          # CI 门禁脚本（版本一致性、大文件检查等；Node 仅服务于门禁）
├── docs/             # 项目文档（任务 SSOT = docs/tasks.md；规范 = standards/；OpenSpec = openspec/）
├── docs/openspec/    # OpenSpec 行为契约（屏幕 ↔ Rust 模块映射）
└── docs/design/      # 设计系统与原型归档
```

> 详细架构规范见 [docs/standards/architecture-spec.md](docs/standards/architecture-spec.md)，Rust 迁移映射见 [docs/rust-migration/rust-migration-plan.md](docs/rust-migration/rust-migration-plan.md)。

---

## 界面预览（屏位状态）

> ✅ = `crates/sm-ui` 已落盘（编译以 CI `sm-ui` job 为准）；🚧 = 产品目标屏位，尚未在 Iced 主线实现。

| 页面 | 说明 | 状态 |
|------|------|------|
| 系统概览（仪表盘） | 系统状态总览，核心指标实时呈现 | ✅ 已落地 |
| 启动项管理 | 枚举并启用/禁用开机自启动项（三态 + 二次确认） | ✅ 已落地 |
| 内存清理 | 一键释放可回收内存 | ✅ 已落地 |
| C 盘清理（系统清理） | 垃圾项扫描与一键清理（软删除入回收站） | ✅ 已落地 |
| 系统优化 | 指标快照 + 清理/整理快捷动作 | ✅ 已落地 |
| 设置 | 界面模式（简单/专家）、亮暗主题切换 | ✅ 已落地 |
| 进程管理 | 查看和管理运行中的进程 | 🚧 规划中（P2） |
| 网络连接 / 网络监控 | 连接状态、上下行速率与按进程流量 | 🚧 规划中（P2） |
| 日志查看 | 系统日志查看、筛选与导出 | 🚧 规划中（P2） |
| 定时维护 | 计划任务、维护任务编排与结果展示 | 🚧 规划中（P2） |
| 磁盘深度分析 | 空间可视化、大文件定位、重复文件检测 | 🚧 规划中（后续增强） |
| 清理历史 | 历史清理记录回溯 | 🚧 规划中（后续增强） |
| 关于 | 版本信息与开源说明 | 🚧 规划中（后续增强） |

---

## 界面语言

- 界面文案为**中文简体**，内置于 `crates/sm-ui` Rust 源码；当前未接入 i18n 框架，运行时无翻译查找表
- 日期与数字按系统区域格式显示；**暂无应用内语言切换入口**（列入后续增强）

---

## 功能亮点

**已具备**
- **实时监控**: CPU / 内存 / 磁盘 / 网络指标持续采集，及时发现资源占用异常
- **安全清理**: 识别临时文件与缓存并释放磁盘空间；清理项先入回收站（软删除），可恢复
- **内存释放**: 一键回收可复用内存，提升响应速度
- **简洁界面**: 纯 Rust 原生窗口，亮 / 暗主题，操作直观
- **双界面模式**: 简单版 / 专家版框架已就位，兼顾易用与进阶

**目标特性（规划中）**
- **一键全面优化**: 聚合服务、网络、虚拟内存等建议并一键执行
- **定时维护**: 计划任务与系统维护定期自动运行
- **深度磁盘分析 / 历史回溯 / 日志查看**: 随 P2 屏位逐步补齐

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
A: 清理功能删除的文件和目录会先移入 Windows 回收站（软删除），可从回收站恢复。如需彻底释放空间，请在清理完成后手动清空回收站；也可在「C 盘清理」中勾选"清空回收站"项主动清除。

---

**版本**: v1.8.201-dev（开发中 WIP；正式发布待切 v2.0.0）
**状态**: 纯 Rust 重构中（Iced 主线，尚未发布安装包）
**许可证**: GPL-2.0-only（见 [LICENSE](LICENSE)）
**界面语言**: 中文简体（文案内置于 `crates/sm-ui` 源码，暂无多语言切换）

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
