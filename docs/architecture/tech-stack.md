# SysMaster-Pro 技术栈文档

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**作者**: Sut
**对应应用版本**: 1.8.225

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**Flutter/Dart 时代的技术栈（pubspec 依赖、Provider、Stream、`flutter build` 等）已随 R-13 整体移除**，历史记录见 [`development/windows_app_build_spec.md`](../development/windows_app_build_spec.md) 与 [`rust-migration/rust-migration-plan.md`](../rust-migration/rust-migration-plan.md)。

---

## 1. 项目概览

SysMaster-Pro 是**仅适用于 Windows 10/11（64 位）**的系统性能与优化工具：监控 CPU / 内存 / 磁盘 / 网络，执行临时文件与缓存清理、启动项管理、内存优化、系统优化等；不支持非 Windows 平台。**当前实现为纯 Rust**：系统能力经 `windows-rs` 原生调用（无 PowerShell 拼接），桌面 UI 为 Iced。

## 2. 核心技术栈

| 领域 | 技术 | 版本 / 来源 | 说明 |
|------|------|-------------|------|
| 语言 | **Rust**（stable） | 钉死于 `rust-toolchain.toml`；MSRV 见 `Cargo.toml [workspace.package].rust-version` | edition 2021，`cargo` 工作区 |
| 桌面 UI | **Iced** | `iced = "0.14"`（`crates/sm-ui/Cargo.toml`） | Elm 架构：`iced::application(boot, update, view)` 构建器（`crates/sm-ui/src/main.rs`），`Task<Message>` 副作用；数值参数为 `f32` |
| 系统交互 | **windows**（windows-rs） | `windows = "0.62"`，feature 门控 `native` | PDH / SCM / Toolhelp32 / 注册表 / IFileOperation 等 |
| 序列化 | **serde** + `serde_json` | `sm-core` / `sm-app` | 模型与偏好（`sm-core::prefs` 原子写 JSON） |
| 时间 | **chrono** | `sm-sys` | 时间戳格式化（纯依赖，无需 Windows SDK） |
| 提权 | **`sm-elevate`**（自研） | `crates/sm-elevate` | 主程序侧 `asInvoker` 最小权限；已落地 CSPRNG 一次性 token + 5 类 op 白名单 + 参数校验；⚠️ **`runas` 拉起与宿主 `--elevated` 分发未接线**，`run_elevated` 占位返回 `Err`（见 `tasks.md` §A.1 G-3） |
| 测试 | **`cargo test`** | `#[cfg(test)]` + `tests/*.rs` | 单测 / 集成 / 不漂移守卫 |
| 静态检查 | **`cargo clippy -D warnings`** + **`cargo fmt --check`** | CI `rust` job | 见 [`CONTRIBUTING.md`](../../CONTRIBUTING.md) §3 |
| 依赖审计 | **`cargo-deny`** | `deny.toml`（`[graph] all-features`） | CI 下载官方 Windows 二进制并 SHA256 校验 |
| 门禁脚本 | **Node（仅脚本）** | `scripts/version_sync.mjs`、`scripts/check_version_consistency.mjs`、`scripts/check_large_files.mjs` | 零依赖 `.mjs`；Node **不参与应用构建** |

## 3. 分层架构

```
sm-core（模型 / 契约 / 偏好 / 维护调度骨架，仅 serde）
   ↑
sm-sys（windows-rs 原生采集与写操作，feature = "native"）
   ↑
sm-app（用例编排 / IPC 门面）
   ↑
sm-ui（Iced 桌面 UI）

sm-elevate（独立叶子：提权代理）
```

- 依赖**单向、无环**；`sm-core` 不得反向依赖；Win32 调用仅限 `sm-sys` / `sm-elevate`。
- 详见 [架构总览](README.md) 与 [架构规范](../standards/architecture-spec.md)。

## 4. 关键实现要点

### 4.1 指标采集
- `sm-sys/src/metrics/`（`cpu` / `memory` / `disk` / `network` / `ping`）→ `sm-core::models::metric` 归一化 → `sm-app::collection` 编排 → `sm-ui` State 渲染。
- **缺测即 `None`**：数据不可得时 UI 显式标注「无数据」，**不编 0、不伪造**。
- 网络测速经 `ping.exe` **离散参数**调用（不经 shell），并对目标做**语义校验**（仅主机名 / IPv4 / IPv6，非法形态在派生进程前拒绝）。

### 4.2 启动项管理
- 注册表 Run 键（HKLM/HKCU 双 hive，含 `Wow6432Node`）+ 启动文件夹快捷方式 + 计划任务 / 服务。
- 项 id 采用 `lnk:{scope}:{name}` 形式区分 user / all 来源，避免「全局项禁用无效」类假成功。

### 4.3 清理与维护
- `sm-sys/src/cleanup/`（`junk` / `trim`）：白名单路径 + 环境变量白名单展开，缺失即 `None`（fail-closed）。
- `sm-core::maintenance`：`IdleTrigger` + `MaintenanceExecutor`（Drop 守卫复位 `running`，防 panic 后永久锁死）。
- `sm-ui` 定时维护屏已接 `run_maintenance`；**空闲触发调度尚未接入宿主**（见 `tasks.md` §0）。

### 4.4 持久化
- 界面偏好：`sm-core::prefs`（JSON 原子写；文件缺失/损坏 ⇒ `Ok(None)`，其他 I/O 失败 ⇒ `Err` 上抛）。
- 窗口状态：`sm-core::window_state` / `window_state_io`。

### 4.5 日志
- `sm-core::maintenance::log` 提供 `LogManager::sanitize_line` 脱敏与 `LogArchive` 归档索引结构。
- **当前无日志写入方**，故日志查看屏如实标注「未接入」，不展示虚构日志（见 `tasks.md` §0）。

## 5. 开发工具链

| 工具 | 用途 |
|------|------|
| Rust（stable）+ rustup | `cargo build/run/test/clippy/fmt` |
| VS2022 生成工具 + Windows SDK | 原生链接（`link.exe`、`kernel32.lib` 等），**编译 `sm-sys` / `sm-ui` 必需** |
| Node.js | 仅运行两个门禁脚本 |
| Git | 版本控制（分支 / 提交 / PR 规范见 [`CONTRIBUTING.md`](../../CONTRIBUTING.md)） |
| VS Code（+ rust-analyzer） | 主要编辑器 |

## 6. 构建与部署

```powershell
cargo run -p sm-ui --locked                         # 开发运行（--locked 与 CI 门禁一致）
cargo build -p sm-ui --release --locked             # 发布构建
cargo build --workspace --locked --exclude sm-ui    # 后端全量构建
```

- **发布形态**：main push 且全部门禁绿、**且 `.github/RELEASE_READY` 已置为当前版本**时，`auto-release` job 才自动推 tag（默认 `none` 一律跳过）；`release.yml`（tag `v*.*.*`）构建并发布 GitHub Release（护栏见 [`build/ci-cd.md`](../build/ci-cd.md) §2.4）；破坏性变更切 v2.0.0。
- 历史产物（Flutter 时代）与当前 Rust 主线不兼容，勿混用。
- CI/CD 详情见 [`build/ci-cd.md`](../build/ci-cd.md)。

## 7. 代码质量与测试

| 门禁 | 命令 |
|------|------|
| 格式 | `cargo fmt --all --check` |
| 静态检查 | `cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings` |
| 测试 | `cargo test --workspace --locked --exclude sm-ui`（另跑 `--all-features` 覆盖 native） |
| UI 编译/测试 | CI `sm-ui` job：`cargo build/test -p sm-ui --locked` |
| 依赖审计 | `cargo-deny check`（根 + `src-tauri`） |
| 版本一致性 | `node scripts/check_version_consistency.mjs`（全部登记槽位） |
| 大文件 | `node scripts/check_large_files.mjs`（单文件 ≤200 行） |
| 不漂移 | `cargo test -p sm-core no_frontend_drift` |

规范细则：[测试规范](../standards/testing-standard.md) · [命名与代码风格](../standards/naming-conventions.md) · [错误处理](../standards/error-handling.md)。

## 8. 相关文档

- 架构总览：[README.md](README.md) · 架构规范：[`standards/architecture-spec.md`](../standards/architecture-spec.md)
- 项目定义：[project.md](project.md) · Iced 重构计划：[iced-refactor-plan.md](iced-refactor-plan.md)
- Rust 迁移映射（历史参考）：[`rust-migration/rust-migration-plan.md`](../rust-migration/rust-migration-plan.md)
- 提交 / 分支 / PR / 版本策略：[`CONTRIBUTING.md`](../../CONTRIBUTING.md)
