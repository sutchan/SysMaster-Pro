# SysMaster-Pro

<p align="center">
  <strong>纯 Rust 打造的 Windows 系统监控与清理工具</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows%2010%2F11%20x64-0078D6?logo=windows" alt="Platform: Windows 10/11 x64">
  <img src="https://img.shields.io/badge/Language-Rust-orange?logo=rust" alt="Rust">
  <img src="https://img.shields.io/badge/UI-Iced%200.14-63A9D4" alt="UI: Iced 0.14">
  <img src="https://img.shields.io/badge/Version-v1.8.225--dev-F59E0B" alt="Version: v1.8.225-dev">
  <img src="https://img.shields.io/badge/License-GPL--2.0-blue" alt="License: GPL-2.0-only">
  <img src="https://img.shields.io/badge/Status-WIP-EF4444" alt="Status: WIP">
</p>

> **开发中（WIP）**：UI 为纯 Rust（Iced 0.14，`crates/sm-ui`），后端为 `crates/` 工作区（windows-rs 原生 API）。10 屏已落地，**尚未发布安装包**；`src-tauri/` 为过渡宿主，当前发布产物仍是 `sysmaster-tauri.exe`，能力迁移完成后弃用。

Windows 10/11（x64）上的系统资源监控与清理 / 优化工具：实时查看 CPU、内存、磁盘、网络，清理垃圾文件、管理启动项、释放内存，并提供简单版 / 专家版双界面模式。

---

## 功能

| 模块 | 能力 |
|------|------|
| 系统概览 | CPU 使用率与逐核负载、内存、系统盘占用、网络上下行速率 |
| C 盘清理 | 扫描临时文件 / 缓存 / 日志，删除先入回收站（可恢复） |
| 启动项管理 | 枚举注册表 Run/RunOnce、启动文件夹、服务、计划任务；启用 / 禁用写回（三态 + 二次确认） |
| 内存清理 | 一键释放可回收内存 |
| 系统优化 | 指标快照 + 清理 / 磁盘整理快捷入口 |
| 进程管理（专家版） | 枚举 / 结束进程（二次确认 + 进程名复核） |
| 网络连接（专家版） | 连接枚举 + 测速（目标校验，fail-closed） |
| 日志查看（专家版） | 读取最近 200 行真实日志、关键字过滤、脱敏预览、归档索引（`%LOCALAPPDATA%\SysMaster-Pro\logs`） |
| 定时维护（专家版） | 手动执行清理 / 整理；空闲 30 分钟后自动整理内存（60 秒检查、重入守卫、结果写入日志） |
| 设置 | 简单 / 专家模式、亮 / 暗主题、简繁英三语，偏好跨重启持久化 |

**规划中**：趋势图表与阈值告警、重复文件检测、磁盘 SMART、按进程流量、服务 / 虚拟内存一键优化、托盘与单实例（自 `src-tauri` 迁入 `sm-ui`）。

---

## 系统要求

- Windows 10/11（64 位），x64 CPU，至少 4GB 内存、100MB 可用磁盘
- 源码构建：Rust stable-msvc（MSRV 1.99），无需 Node / WebView2

## 快速开始

```bash
git clone https://github.com/sutchan/SysMaster-Pro.git
cd SysMaster-Pro
cargo run -p sm-ui --locked
```

运行 `sm-ui` 即启动纯 Rust 原生窗口。`src-tauri/` 过渡宿主仅用于能力移植参考：

```bash
cd src-tauri
cargo build --release --features custom-protocol --locked
```

[GitHub Releases](https://github.com/sutchan/SysMaster-Pro/releases) 中的历史 tag 属于旧 Flutter 时代构建，与当前 Rust 主线不兼容；正式产物待切 v2.0.0 后发布。

---

## 技术栈

| 层 | 选型 |
|----|------|
| 桌面 UI | Iced 0.14（纯 Rust，Elm 架构） |
| 系统能力 | `windows-rs` 原生 API（`sm-sys`），少量 PowerShell 兜底 |
| 业务编排 | `sm-core` 契约 / `sm-app` 门面 / `sm-elevate` 最小权限提权骨架 |
| 存储 | JSON + `serde`（界面偏好、窗口状态） |
| CI | GitHub Actions：fmt / clippy / build / test、cargo-deny、版本一致性与语义 Id 门禁 |

```
crates/
├── sm-core/     # 数据模型与业务契约
├── sm-sys/      # 原生采集与系统操作
├── sm-app/      # 编排与采集门面
├── sm-elevate/  # 提权代理（骨架）
└── sm-ui/       # Iced 桌面 UI（10 屏）
src-tauri/       # Tauri 2 过渡宿主（当前发布产物）
site/            # 项目介绍页
docs/            # 文档（任务 SSOT = docs/tasks.md）
```

---

## 文档

- [docs/INDEX.md](docs/INDEX.md) — 文档总导航
- [docs/tasks.md](docs/tasks.md) — 任务与里程碑（SSOT）
- [docs/build/ci-cd.md](docs/build/ci-cd.md) — 构建与发布流程
- [docs/standards/architecture-spec.md](docs/standards/architecture-spec.md) — 架构规范
- [CHANGELOG.md](CHANGELOG.md) — 版本历史

## 许可

GPL-2.0-only，见 [LICENSE](LICENSE)。问题反馈请提 [Issue](https://github.com/sutchan/SysMaster-Pro/issues)。
