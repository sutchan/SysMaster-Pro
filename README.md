# SysMaster-Pro

<p align="center">
  <strong>专业的 Windows 系统性能优化工具</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows%2010%2F11-blue?logo=windows" alt="Platform: Windows">
  <img src="https://img.shields.io/badge/Rust-重构进行中-dea584?logo=rust" alt="Rust Rewrite">
  <img src="https://img.shields.io/badge/Tauri-2-24C8DB?logo=tauri" alt="Tauri 2">
  <img src="https://img.shields.io/badge/Version-v1.8.199-brightgreen" alt="Version">
  <img src="https://img.shields.io/badge/License-MIT-green" alt="License">
  <img src="https://img.shields.io/badge/Status-Stable-blueviolet" alt="Status">
</p>

> 🔧 **Rust 重构进行中（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 重写（一次性重写策略）。
> 任务拆分与里程碑见 **[docs/tasks.md §0](docs/tasks.md)**，路线图见 [docs/ROADMAP.md](docs/ROADMAP.md)。
> 当前仓库主线为 **Rust (crates) + Tauri 2 (src-tauri)** 重写实现；**React/TS 前端（`src/`）规划中、尚未落地**——当前 Web 产物为静态落地页 `site/`。Flutter/Dart 栈（lib/、test/、windows/、web/、pubspec.yaml 等）已在 M-24 移除。

---

## 简介

**SysMaster-Pro 是一款仅适用于 Windows 平台（Windows 10/11，64 位）的系统优化工具**，专注于**系统资源监控**与**系统清理 / 优化**，帮助 Windows 用户保持系统高效、稳定运行。

- **监控的系统资源类型**：实时观测 CPU（使用率 / 频率 / 进程占用）、内存（物理内存 / 可用内存 / 虚拟内存页面文件）、磁盘（各分区空间占用 / 读写活动 / 大文件与重复文件）、网络（实时上传下载速率 / 连接状态 / 按进程与适配器流量），以及进程、启动项等系统运行状态。
- **清理与优化功能范围**：
  - **临时文件 / 缓存清理**：清理系统与应用程序产生的临时文件、缓存、日志及垃圾文件，释放磁盘空间（软删除至回收站，可恢复）。
  - **启动项管理**：查看并启用 / 禁用开机自启动程序，加快系统启动速度。
  - **内存优化**：一键释放可回收内存，提升系统响应速度。
  - **系统优化**：系统服务、网络适配器、虚拟内存等优化建议与一键执行。
  - **磁盘与维护**：磁盘空间分析、系统文件校验、碎片整理等维护任务。

界面简洁美观、操作便捷，支持面向普通用户与进阶用户的**双界面模式（简单版 / 专家版）**，是保持 Windows 系统高效稳定运行的得力助手。

> ⚠️ **仅支持 Windows 环境**：本工具依赖 Windows 系统 API 与 PowerShell 命令实现底层能力，**无法在 macOS、Linux 或其他非 Windows 操作系统上运行**，请确保在 Windows 10/11（64 位）环境下使用。

---

## 主要功能

### 性能监控
- 实时监控 CPU、内存、磁盘和网络的使用情况
- 查看系统资源使用趋势图表
- 设置性能阈值告警，支持声音和通知提醒
- 生成系统性能分析报告

### 系统清理
- 一键释放内存，优化系统响应速度
- 清理临时文件、缓存文件、日志文件和垃圾文件
- 支持自定义清理规则
- 自动清理功能，可设置内存阈值

### 进程与启动项管理
- 查看和管理系统进程
- 管理开机自启动程序
- 禁用不需要的启动项，加快系统启动速度
- 结束进程（需谨慎操作）

### 磁盘管理
- 可视化磁盘空间使用情况
- 快速定位占用空间大的文件和文件夹
- 重复文件检测
- 大文件扫描和清理建议

### 网络监控
- 实时监控网络连接状态
- 按应用程序查看网络使用情况
- 下载/上传速度监控
- 网络诊断工具

### 系统优化
- 系统服务优化建议
- 网络适配器优化
- 虚拟内存优化
- 一键全面优化

### 日志管理
- 系统日志查看和管理
- 日志筛选和搜索
- 日志导出功能

### 计划任务与维护任务
- 计划任务：创建定时执行的系统任务（周期扫描、清理、备份、健康检查），支持频率配置与下次运行时间展示
- 维护任务：执行磁盘检查、系统文件校验、碎片整理等系统级维护，实时展示运行状态与结果

### 界面模式（简单版 / 专家版）
- **简单版**: 精简导航，仅展示核心高频功能（仪表盘、内存清理、磁盘分析、系统清理、系统优化、进程管理、启动项管理、设置），适合普通用户
- **专家版**: 显示全部功能与高级选项（性能监控、网络监控、性能优化器、清理历史、日志管理、关于等），面向进阶用户
- 支持顶栏一键切换与设置页"界面与体验"分组切换，即时生效并持久化
- 位于专家版专属页面时切换到简单版会自动回到仪表盘，避免空屏幕

---

## 系统要求

| 项目 | 要求 |
|------|------|
| 操作系统 | Windows 10/11 (64位) |
| 内存 | 至少 4GB RAM |
| 磁盘空间 | 至少 100MB 可用空间 |
| 其他 | 支持 SSE2 指令集的处理器 |

---

## 快速开始

### 运行应用

1. 从 [GitHub Releases](https://github.com/sutchan/SysMaster-Pro/releases) 下载最新版本
2. 解压到任意目录
3. 双击 `sysmaster-tauri.exe` 运行（需系统装有 WebView2 Runtime，Windows 11 默认自带）

### 构建（GitHub Actions）

项目采用 **GitHub Actions 云端构建**，无需本地构建。两条流水线（build + release）：

| 工作流 | 触发 | 作用 |
|---|---|---|
| `build.yml` | push `main`、PR → `main` | Rust(cargo fmt/clippy/build/test，含 `--all-features` native 测试) + Tauri 宿主门禁 + cargo-deny 依赖审计（根+宿主） + 版本一致性门禁 |
| `release.yml` | push tag `v*.*.*` / 手动 | 校验 tag 与 `Cargo.toml` 版本一致后构建（`--features custom-protocol`）、打包 zip + SHA256、发布 **GitHub Release**（用户下载入口） |

> 落地页 `site/` 部署主通道为 **EdgeOne Pages**；原 `pages.yml`（GitHub Pages 备用）已移除，部署不再经 GitHub Actions。

发布流程与细节见 [docs/build/ci-cd.md](docs/build/ci-cd.md)。

如需在本地源码构建（Tauri 桌面应用）：

> ⚠️ **前端 `src/`（React 18 + TS + Vite）尚未落地**——Rust 重写进行中，当前仓库主线为
> `crates/`（Rust 系统能力）+ `src-tauri/`（Tauri 2 宿主）+ `site/`（静态落地页，零依赖 HTML/CSS/JS，
> 由 `src-tauri/tauri.conf.json` 的 `frontendDist: ../site` 载入）。下述第 2/3 步在 `src/` 落地前不适用。

```bash
# 1. 克隆项目
git clone https://github.com/sutchan/SysMaster-Pro.git
cd SysMaster-Pro

# 2. 安装前端依赖（仅当 src/ React 前端落地后）
npm install

# 3. 运行前端开发服务器（仅当 src/ 落地后；否则直接打开 site/index.html）
npm run dev

# 4. 构建并打包 Windows 安装包（需 Rust 工具链与 WebView2）
cd src-tauri && cargo tauri build
```

产物位于 `src-tauri/target/release/`（可执行文件）或 `src-tauri/target/release/bundle/`（安装包）。

---

## 技术栈

| 领域 | 技术选型 |
|------|----------|
| 系统语言 | **Rust**（`windows-rs` 原生 API，crates/ 工作区） |
| 宿主框架 | **Tauri 2**（src-tauri） |
| 前端 | **React 18 + TypeScript + Vite**（`src/`，规划中，尚未落地） |
| 状态管理 | Zustand（前端）+ Tauri 命令/事件通道 |
| 本地存储 | JSON 文件（`serde`）+ Tauri store |
| 系统交互 | windows-rs 原生调用（PowerShell 仅保留无法原生化者） |
| 目标平台 | Windows 10/11 64 位 |
| 持续集成 | GitHub Actions（cargo fmt/clippy/build/test + Tauri 宿主门禁 + cargo-deny + 版本一致性门禁） |

> 详细选型与迁移方案见 [docs/tasks.md §0](docs/tasks.md)。

---

## 项目架构

> 以下为 **当前 Rust + Tauri 主线** 的目录结构（React 前端 `src/` 规划中、尚未落地；详见 [docs/tasks.md §0.1](docs/tasks.md)）。

```
SysMaster-Pro/
├── src/                # React 18 + TS + Vite 前端（规划中，尚未落地）
├── src-tauri/          # Tauri 2 宿主（窗口/托盘/命令注册，独立 Cargo workspace）
├── crates/             # Rust 系统能力层四 crate（sm-core/sm-sys/sm-elevate/sm-app）
├── docs/               # 项目文档
├── docs/openspec/      # OpenSpec 规范（原型屏幕↔代码↔规范对齐）
├── docs/design/        # 设计系统与原型归档
└── site/               # 落地页（零依赖 HTML/CSS/JS）
```

> 详细架构规范见 [docs/standards/architecture-spec.md](docs/standards/architecture-spec.md)。

---

## 界面预览

| 页面 | 说明 |
|------|------|
| 仪表盘 | 系统状态总览，核心指标一目了然 |
| 性能监控 | 实时性能数据，支持历史趋势查看 |
| 内存清理 | 一键释放内存，多种清理级别可选 |
| 磁盘分析 | 磁盘空间可视化，快速定位大文件 |
| 进程管理 | 查看和管理运行中的进程 |
| 启动项管理 | 管理开机自启动程序 |
| 网络监控 | 监控网络连接和流量 |
| 性能优化器 | 一键系统优化建议与执行 |
| 系统清理 | C 盘垃圾扫描与一键清理 |
| 清理历史 | 查看历史清理记录 |
| 日志管理 | 查看系统日志和操作记录 |
| 设置 | 自定义应用外观和行为 |
| 关于 | 版本信息与开源说明 |
| 界面模式 | 简单版/专家版一键切换，按需精简或显示全部功能 |

---

## 界面语言

- 界面文案为**中文简体**，内置于前端组件源码（前端落地后）；应用未接入 i18n 框架，运行时无翻译查找表
- 日期与数字按系统区域格式显示；**暂无应用内语言切换入口**

---

## 功能亮点

- **一键优化**: 单击按钮即可执行全面的系统优化
- **智能清理**: 自动识别可清理的文件，释放磁盘空间
- **实时监控**: 持续监控系统状态，及时发现和处理问题
- **定时维护**: 设置自动执行的任务，保持系统最佳状态
- **简洁界面**: 现代化 UI 设计，操作直观简便
- **双界面模式**: 简单版/专家版随时切换，兼顾新手易用与进阶深度
- **删除安全**: 清理文件先入回收站（软删除），可恢复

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

**最后更新**: 2026-10-18
**版本**: v1.8.199
**状态**: 稳定版
**许可证**: MIT
**界面语言**: 中文简体（文案内置于源码，暂无多语言切换）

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
