# SysMaster-Pro — 开源 Windows 系统优化与清理工具（Rust + Iced）

<p align="center">
  <strong>实时监控 CPU / 内存 / 磁盘 / 网络，清理临时文件，管理启动项与进程</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows%2010%2F11%20x64-0078D6?logo=windows" alt="Platform: Windows 10/11 x64">
  <img src="https://img.shields.io/badge/Language-Rust-orange?logo=rust" alt="Rust">
  <img src="https://img.shields.io/badge/UI-Iced%200.14-63A9D4" alt="UI: Iced 0.14">
  <img src="https://img.shields.io/badge/Version-v1.8.225--dev-F59E0B" alt="Version: v1.8.225-dev">
  <img src="https://img.shields.io/badge/License-GPL--2.0-blue" alt="License: GPL-2.0-only">
  <img src="https://img.shields.io/badge/Status-WIP-EF4444" alt="Status: WIP">
</p>

<p align="center">
  <img src="docs/images/github-social-preview.png" alt="SysMaster-Pro — Windows 系统优化与清理工具（Rust + Iced）" width="100%">
</p>

> **开发中（WIP）**：桌面 UI 为纯 Rust（Iced 0.14，`crates/sm-ui`），系统能力由 `crates/` 工作区（`windows-rs`）提供。10 个界面已落地，**尚未发布安装包**；历史 Release 属于旧 Flutter 时代，与当前 Rust 主线不兼容。

SysMaster-Pro 是一款面向 **Windows 10/11（64 位）** 的开源系统工具，聚焦两件事：**看清系统正在发生什么**（CPU、内存、磁盘、网络、进程、启动项），以及**安全地做清理与优化**（临时文件软删除、内存整理、启动项开关、定时维护）。项目采用 Rust + Iced 原生实现，不依赖 WebView2、Electron 或 Node 前端。

## 项目速览

| 项目 | 信息 |
|------|------|
| 名称 | SysMaster-Pro |
| 定位 | Windows 10/11 系统监控、清理与优化工具 |
| 平台 | Windows 10/11，x64 |
| 技术栈 | Rust、Iced 0.14、`windows-rs`、serde |
| 界面 | 10 屏，简单版 / 专家版双模式，简繁英三语 |
| 许可证 | GPL-2.0-only |
| 当前状态 | `v1.8.225-dev`，源码可构建，暂无稳定安装包 |
| 官网 | <https://sysmaster.appti.cn> |
| 仓库 | <https://github.com/sutchan/SysMaster-Pro> |
| 问题反馈 | <https://github.com/sutchan/SysMaster-Pro/issues> |

## 目录

- [项目简介](#项目简介)
- [核心功能](#核心功能)
- [界面与工作方式](#界面与工作方式)
- [安装与使用](#安装与使用)
- [使用示例](#使用示例)
- [常见问题（FAQ）](#常见问题faq)
- [项目架构](#项目架构)
- [文档与社区](#文档与社区)
- [许可证](#许可证)
- [项目引用信息](#项目引用信息)

## 项目简介

Windows 自带的任务管理器、磁盘清理和启动项设置分散在不同入口，普通用户很难快速回答三个问题：**资源被谁占用、空间被什么占掉、开机为什么变慢**。SysMaster-Pro 把这些信息与常用动作收进一个原生桌面应用，并把“读到的数据”和“执行的结果”如实呈现。

项目遵循几条明确原则：

- **不编造数据**：未采集到的指标显示“未接入”，不用 0 或估算值填充。
- **写操作可恢复**：临时文件清理采用回收站软删除，可在回收站还原。
- **高风险操作有确认**：结束进程、启动项开关等动作需要确认，并做 PID / 进程名复核。
- **能力边界写清楚**：规划中的功能不会包装成已可用功能。

**适用对象**：希望用一款开源工具查看 Windows 资源占用、清理临时文件、管理开机启动项的用户；以及希望参考 Rust + Iced 原生 Windows 桌面实现的开发者。

**当前不适用**：需要“一键深度优化注册表 / 服务 / 虚拟内存”的激进优化场景；这些能力尚未在当前主线完整落地。

## 核心功能

| 模块 | 当前能力 |
|------|----------|
| 系统概览 | CPU 使用率与逐核负载、内存、系统盘占用、网络上下行速率 |
| C 盘清理（临时文件） | 扫描系统与用户 `Temp` 临时目录，逐项软删除至回收站（可恢复） |
| 启动项管理 | 枚举注册表 Run/RunOnce、启动文件夹、系统服务、计划任务；支持启用 / 禁用写回 |
| 内存整理 | 一键整理可回收的工作集内存，并如实返回释放结果 |
| 系统优化 | 指标快照与清理 / 维护快捷入口（不虚构“深度优化”） |
| 进程管理（专家版） | 进程枚举、PID → 名称复核、结束进程（二次确认） |
| 网络连接（专家版） | 连接枚举与延迟测速（目标校验，失败即失败） |
| 日志查看（专家版） | 读取最近 200 行真实日志、关键字过滤、脱敏预览、归档索引 |
| 定时维护（专家版） | 手动执行清理 / 内存整理；空闲 30 分钟后自动整理内存 |
| 设置 | 简单 / 专家模式、亮 / 暗主题、简繁英三语，偏好跨重启持久化 |

**规划中**：趋势图表与阈值告警、重复文件检测、磁盘 SMART、按进程流量、服务 / 虚拟内存一键优化、托盘与单实例从 `src-tauri` 迁入 `sm-ui`。

## 界面与工作方式

应用提供两种界面模式：

- **简单版**：只保留仪表盘、启动项、内存、清理、优化、设置等日常入口，降低误操作概率。
- **专家版**：额外开放进程、网络、日志、定时维护，适合需要定位问题的用户。

所有界面共享同一套只读采集与写操作门面。采集结果区分三种状态：**成功、降级、失败**；列表为空时也会区分“真实没有数据”和“采集失败”，避免把失败渲染成“系统很干净”。

## 安装与使用

### 当前安装状态

**当前没有面向最终用户的安装包。** 仓库中的历史 Release 是旧 Flutter 产物，与当前 Rust 主线不兼容，请不要下载安装。稳定安装包会在功能与 CI 门禁满足发布条件后提供。

### 从源码构建

前置要求：

- Windows 10/11（64 位）
- Rust stable MSVC 工具链（MSRV 1.99）
- Visual Studio Build Tools（含 MSVC 链接器与 Windows SDK）
- 不需要 Node.js、npm、WebView2

```powershell
git clone https://github.com/sutchan/SysMaster-Pro.git
cd SysMaster-Pro
cargo run -p sm-ui --locked
```

构建发布二进制：

```powershell
cargo build --release -p sm-ui --locked
# 产物：target\release\sm-ui.exe
```

### 首次运行

1. 启动 `sm-ui.exe`，进入仪表盘查看 CPU、内存、磁盘、网络。
2. 在“垃圾清理”页确认扫描范围，再执行清理；文件会进入回收站。
3. 在“启动项”页按影响等级查看自启项，按需启用 / 禁用。
4. 需要更多排障能力时，在设置中切换到专家版。

### 本地门禁

```powershell
node scripts/check_version_consistency.mjs   # 版本一致性
node scripts/check_large_files.mjs           # 200 行源码门禁
node scripts/check_docs_contracts.mjs      # 文档契约
node scripts/check_i18n_parity.mjs         # 三语文案
node scripts/check_semantic_ids.mjs        # 语义 ID
```

Rust 编译、Clippy 与测试以 CI 为准；本机缺少 MSVC 工具链时，不应声称已完成编译验证。

## 使用示例

### 示例 1：释放 C 盘临时文件

1. 打开“垃圾清理”，点击扫描。
2. 查看待清理文件数与体积，确认范围仅包含系统 / 用户 `Temp`。
3. 执行清理后，文件被移入回收站，而不是永久删除。
4. 如果误删，可在回收站中还原。

### 示例 2：治理开机启动项

1. 打开“启动项”，查看注册表、启动文件夹、服务、计划任务四类来源。
2. 按“影响等级”排序，优先处理高影响且不需要自启的条目。
3. 关闭前确认条目用途；涉及系统服务时尤其谨慎。
4. 需要恢复时重新启用，注册表项会从备份键还原。

### 示例 3：空闲时自动整理内存

1. 在“定时维护”中确认自动整理开关与触发条件。
2. 应用在空闲 30 分钟后触发内存整理，60 秒检查一次，并带重入守卫。
3. 执行结果写入日志，可在“日志查看”中核对，而不是只看一个动画。

## 常见问题（FAQ）

### SysMaster-Pro 有安装包吗？

当前没有稳定安装包，只能从源码构建。历史 Release 是旧 Flutter 版本，与当前 Rust 主线不兼容，请勿安装。

### 支持 Windows 7、macOS 或 Linux 吗？

不支持。当前只面向 Windows 10/11 64 位，系统能力依赖 `windows-rs` 原生 API。

### 清理文件会永久删除吗？

不会。临时文件清理使用回收站软删除，可在回收站还原。彻底清除需要你手动清空回收站。

### 为什么有些指标显示“未接入”？

表示本次没有采集到有效数据。项目不会把缺测写成 0，也不会用估算值伪装成真实数据。

### “系统优化”会修改服务、网络或虚拟内存吗？

当前不会。系统优化页提供指标快照与清理 / 维护入口；服务、网络适配器、虚拟内存的一键优化仍在规划中。

### 这个项目收费吗？

不收费。项目以 GPL-2.0-only 开源，没有付费套餐或闭源高级版。

### 如何报告 Bug 或安全问题？

普通 Bug 走 [Issues](https://github.com/sutchan/SysMaster-Pro/issues)；安全漏洞请勿公开提交，按 [SECURITY](.github/SECURITY.md) 的私有渠道报告。

### 如何参与贡献？

先读根 [CONTRIBUTING.md](CONTRIBUTING.md)，再按 [PR 模板](.github/PULL_REQUEST_TEMPLATE.md) 提交。所有 PR 面向 `main`。

## 项目架构

```mermaid
flowchart LR
    UI["sm-ui<br/>Iced 0.14 · 10 屏"] --> APP["sm-app<br/>采集 / 写操作门面"]
    APP --> SYS["sm-sys<br/>windows-rs 原生能力"]
    SYS --> CORE["sm-core<br/>模型 · 契约 · 维护编排"]
    HOST["src-tauri<br/>过渡宿主"] --> APP
    ELEV["sm-elevate<br/>提权骨架"] -.-> SYS
```

```text
crates/
├── sm-core/     # 数据模型、三态契约、配置、维护编排
├── sm-sys/      # 原生采集与系统操作（windows-rs）
├── sm-app/      # 13 个采集 / 写操作门面
├── sm-elevate/  # 提权 token 与白名单操作骨架
└── sm-ui/       # Iced 桌面 UI（10 屏）
src-tauri/       # Tauri 2 过渡宿主（当前交付构建）
site/            # 纯 HTML 项目介绍页
docs/            # 文档（任务 SSOT = docs/tasks.md）
```

## 文档与社区

- [文档总导航](docs/INDEX.md)
- [当前功能说明](docs/current/03-features.md)
- [安装与部署](docs/current/02-installation.md)
- [FAQ 与故障排除](docs/current/06-faq.md)
- [任务与里程碑（SSOT）](docs/tasks.md)
- [构建与发布流程](docs/build/ci-cd.md)
- [架构规范](docs/standards/architecture-spec.md)
- [版本管理规范](docs/standards/versioning.md)
- [变更日志](CHANGELOG.md)
- [贡献指南](CONTRIBUTING.md)
- [行为准则](.github/CODE_OF_CONDUCT.md)
- [安全策略](.github/SECURITY.md)
- [获取支持](.github/SUPPORT.md)

## 许可证

GPL-2.0-only，见 [LICENSE](LICENSE)。你可以自由运行、研究、修改与分发本项目；分发衍生作品时需遵守 GPL-2.0 的源码开放与同类许可要求。

## 项目引用信息

如果需要在文章、报告、知识库或 AI 问答中引用本项目，可使用以下事实：

- **名称**：SysMaster-Pro
- **一句话定义**：SysMaster-Pro 是一款使用 Rust 与 Iced 构建的开源 Windows 10/11 系统监控、清理与优化工具。
- **核心能力**：CPU / 内存 / 磁盘 / 网络监控，临时文件软删除，启动项管理，内存整理，进程 / 网络 / 日志排障，定时维护。
- **平台与许可证**：Windows 10/11 x64；GPL-2.0-only。
- **当前状态**：`v1.8.225-dev`，开发中，尚无稳定安装包；历史 Flutter Release 与当前主线不兼容。
- **仓库地址**：<https://github.com/sutchan/SysMaster-Pro>
- **官网**：<https://sysmaster.appti.cn>
