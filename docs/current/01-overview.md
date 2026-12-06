# 项目概述

**文档版本**: 1.8.225
**更新日期**: 2026-11-30
**作者**: Sut
**对应应用版本**: 1.8.225

## 1. 背景与问题域

SysMaster-Pro 面向 **Windows 10/11（64 位）** 桌面用户，解决三类问题：系统资源（CPU / 内存 / 磁盘 / 网络）可观测性不足、磁盘垃圾与内存占用缺乏可控治理、启动项 / 进程 / 连接等运行状态难以集中查看。工具为本地桌面应用，不上传用户数据；所有采集与写操作均在本机完成。

## 2. 目标与非目标

**目标**：① 以单一原生桌面应用提供 10 屏监控 / 管理界面；② 以 `windows-rs` 原生 API 实现低开销采集与受控写操作；③ 三语（zh-CN / zh-TW / en）一致；④ 失败如实表达（不伪造成功），为后续生产化留出契约边界。

**非目标**：① 不跨平台（仅 Windows x64）；② 不重新引入 Flutter / React / Node 前端（`crates/sm-core/tests/no_frontend_drift.rs` 守卫）；③ 当前版本**不发布安装包**（`RELEASE_READY=none`，G-1 发布产物错配未解）；④ 不做远程管控 / 遥测。

## 3. 技术栈选型

| 层 | 选型 | 版本 / 约束 | 理由 |
|----|------|-------------|------|
| 桌面 UI | Iced（纯 Rust， Elm 架构） | 0.14 | 原生渲染、无 WebView 依赖；Tooltip 文本作稳定标识（0.14 无 `id()` API） |
| 工作区 | Cargo workspace | 5 crates，`rust-version = "1.99"` | 分层清晰、独立门禁 |
| 系统交互 | `windows-rs` | 0.62，`native` feature 门控 | 原生 API、避免外部进程（唯一例外 `ping.exe`） |
| 序列化 | `serde` / `serde_json` | 1 | 契约类型与配置持久化统一 |
| 发布宿主 | Tauri 2（**过渡**） | 独立 workspace `src-tauri` | 历史交付链路；待 P3 迁移至 `sm-ui` 后弃用 |
| 项目介绍页 | 纯静态 HTML/CSS/JS | `site/`，无 Node 构建 | 落地页与文档，非应用前端 |
| CI 脚本 | Node（无依赖） | `scripts/*.mjs` | 仅版本一致性与 200 行门禁 |

## 4. 架构设计

```mermaid
flowchart TB
    UI[sm-ui · Iced 0.14 · 10 屏] --> APP[sm-app · 用例门面 / PlatformCall]
    UI --> HOST[src-tauri · 过渡宿主 · 13 IPC 命令]
    HOST --> APP
    APP --> CORE[sm-core · 契约 / 采样调度 / 维护编排 / 配置]
    APP --> SYS[sm-sys · windows-rs 原生采集与写操作]
    SYS --> CORE
    APP --> ELEV[sm-elevate · 提权代理（叶子，native 门控）]
    CORE --> CFG[(%USERPROFILE%\Documents\*.json)]
```

**分层约束**（`docs/standards/architecture-spec.md`）：`sm-core`（零 UI / 零 `windows-rs`）→ `sm-sys` → `sm-app` → `sm-ui` 单向依赖；`sm-elevate` 为独立叶子；根 workspace 默认**不启用** `native`，使纯库 crate 在无 MSVC 环境仍可 fmt/clippy。

- `sm-core`：`CollectList<T>` 等数据契约、`SystemMetric` 等模型、`PrefsStore` / `WindowStateService`、维护编排与空闲触发器。
- `sm-sys`：`metrics` / `process` / `connections` / `startup` / `cleanup` / `hardware` 等原生采集与写操作，`native` feature 门控。
- `sm-app`：`collection` 门面统一返回 `PlatformCall<T>`；`ipc.rs` 定义 `INVOKE_COMMANDS`（13 项）与 `EVENT_CHANNELS`（4 项）。
- `sm-ui`：10 屏（6 基础 + 4 专家），三语 i18n；为 binary crate，不提供公共库 API。
- `src-tauri`：系统托盘、单实例锁、窗口状态持久化、13 个 IPC 命令注册；**仍为当前 CI 发布产物**（G-1 待解）。

## 5. 当前实现边界（如实标注）

- `PlatformCall<T>` 定义 `ok` / `fallback` / `failed` 三态，但门面实际产出以 `ok` / `failed` 为主；`neutral()` 表示**未执行**，不等于成功读到数据。
- `collect_hardware` 的 `disks` 为空、`smart.status` 恒为「未接入」；日志读取与空闲调度未接入 UI。
- `sm-elevate` 的原生分支仍为占位错误（宿主 `--elevated` 分发未实现），**不可视作可用提权能力**。
- `EVENT_CHANNELS` 中 `metrics:sample` / `system:notify` 未见发送点；实际仅 `clean:progress` / `largefile:progress` 有 emit。
- 发布链路仍构建 `src-tauri/sysmaster-tauri.exe`，Iced 主线 `sm-ui` 从未进入发布包（G-1，P0）。
