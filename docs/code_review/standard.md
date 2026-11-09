# SysMaster-Pro 代码审查标准（Code Review Standard · Rust 主线）

**文档版本**: 1.8.210
**更新日期**: 2026-11-09
**作者**: Sut
**对应应用版本**: 1.8.210

> **当前主线：纯 Rust（Iced 0.14 桌面 UI + `crates/` 后端工作区 + windows-rs）**。本文取代 v1.8.x（Flutter/Dart）时代的审查标准。旧版中 `lib/**`、`Provider`、`analysis_options.yaml`、`pubspec.yaml`、`CommandExecutor`/`PathValidator` 等 Flutter/Dart 表述**已全部作废**，安全意图已迁移到 `sm-sys` / `sm-elevate` 真实模块。
>
> 配套：本文与 [`process.md`](process.md)（流程）、[`checklist.md`](checklist.md)（速查）、[`../../.github/PULL_REQUEST_TEMPLATE.md`](../../.github/PULL_REQUEST_TEMPLATE.md)（自查）配合使用。技术基线：Rust stable（edition 2021）、Iced 0.14、`windows-rs` 0.62（仅 `native` feature）。

---

## 0. 优先级体系（评审统一用语）

每位评审者必须用以下标记给每条意见定级，作者据此排序处理：

- 🔴 **Blocker（必须修）**：安全漏洞、数据丢失/损坏风险、崩溃、破坏既有契约、关键路径无错误处理。
- 🟡 **Suggestion（应当修）**：缺输入校验、可读性差、明显性能问题、缺测试、重复代码应抽取。
- 💭 **Nit（可选）**：命名微调、注释、非关键风格；可后续统一清理，不阻塞合并。

**良好代码也要被点名表扬**（如 `sm-sys/src/lib.rs` 的「缺测返回 `None`」安全契约、`sm-elevate` 的 CSPRNG 一次性 token）。评审是一堂课，不是门禁。

> **Rust 特有检查点**（凡涉及 `crates/**` 的变更追加核对）：
> - `cargo clippy -D warnings` 警告是否清零；`unsafe` 块是否带 `// SAFETY:` 注释并说明理由。
> - `Command` 调用是否参数数组化（`Command::new(exe).args([...])`），无 shell 字符串拼接。
> - 原生调用（`native` feature）是否已替代 PowerShell 字符串拼接；含外部路径的调用是否禁命令行拼接。

## 1. 架构与分层（crates 项目约定）

本项目分层（依赖单向向下，禁止反向）：

```
sm-ui  ──▶  sm-app  ──▶  sm-sys  ──▶  sm-core  （底座，零 UI / 零 windows-rs）
sm-elevate  ──▶  被 sm-app 调用（独立叶子）
```

🔴 **依赖方向**：下层（`sm-core`/`sm-sys`）**不得**反向依赖上层（`sm-app`/`sm-ui`）；`sm-ui` 不被任何 crate 依赖。
🟡 **公开边界**：跨 crate API 经各 crate `lib.rs` 的 `pub use` 再导出，调用方从 crate 根引入，避免深层路径。
🟡 **核心零依赖**：`sm-core` 不得引入 UI 框架 / Windows SDK，保证可无头单测（见 `sm-core/src/lib.rs` 头注释）。

## 2. 设计令牌与 UI 规范（Iced）

`sm-ui` 采用 Iced，主题令牌集中在 `theme.rs`。

🔴 **颜色 / 间距 / 圆角**：一律来自主题令牌（亮/暗两套），禁止硬编码 hex / 魔法数字（`padding: 12`）。
🔴 **明暗兼容**：所有界面必须在暗色主题下可读，不得假设浅色背景。
🟡 **稳定标识**：`sm-ui` 用 `Tooltip` 文本（`nav:*` / `btn:*` / `screen:*`）作稳定标识；Iced 0.14 无 `id()` API，`site/` 静态页仍用 DOM `id`（见 `ui-component-spec.md`）。
🟡 **语义色**：成功/警告/信息取自主题令牌，勿用主色充当语义色。

```rust
// 🔴 BAD：魔法数字 + 硬编码颜色
container.style(|_| container::Style { background: Some(Color::from_rgb(0.0, 0.5, 0.0).into()), .. })
// 🟢 GOOD：取自主题令牌
let theme = ...; // 经 theme.rs 解析
container.style(move |t| theme.card(t))
```

## 3. Rust 语言陷阱（clippy / strict 对应）

🔴 **`unwrap` / `expect` 滥用**：库代码（`sm-core`/`sm-sys`/`sm-app`）关键路径禁止 `unwrap()` 未处理错误；仅在测试或启动期不可恢复配置可用 `expect` 并写明原因。
🔴 **`unsafe` 无 `// SAFETY`**：每个 `unsafe` 块必须注释说明不变式与安全性依据（windows-rs FFI 合法，但须说明）。
🔴 **`todo!()` / `unimplemented!()` 在生产路径**：禁止在可达生产逻辑中使用（CI 安全扫描已查）。
🟡 **`Result` vs `panic`**：可预期错误返回 `Result<T,E>` 并用 `?` 传播；`panic` 仅用于不可恢复的程序 bug。
🟡 **`Option` 表达缺测**：指标缺测返回 `None`（缺键 ≠ 零），禁止以 `0` / 占位值兜底。
💭 优先迭代器 / `?` / `match`；局部能 `let` 不可变就不可变；避免过长函数（>200 行拆分）。

## 4. UI 与性能（Iced / Elm 架构）

🔴 **`view()` 纯净**：禁止在 `view()` 内做 IO / 重计算 / 阻塞；异步一律经 `Task` / `Command` 发消息回主循环。
🟡 **消息驱动**：状态变更经消息 `update()` 处理，不在 `view` 直接改 `State` 字段后重建。
🟡 **拆分**：单屏 `.rs`（`dashboard.rs` 等）保持聚焦；过长的屏逻辑抽成子模块 / 私有函数（≤200 行）。
🟡 **重建范围**：大列表用 Iced 虚拟滚动 / 键控，避免每帧重建全树。
💭 `iced::widget::*` 优先复用，避免裸重建。

## 5. 状态管理（Iced `State` + `sm-core` 模型 / `prefs`）

🟡 **业务逻辑外置**：UI 不直接调用系统 API，经 `sm-app` 编排 → `sm-sys` 采集。
🟡 **状态形状**：互斥状态避免「布尔标志汤」；用枚举 / `Option` 表达（如 `AsyncState`）。
🟡 **持久化**：用户偏好（界面模式 / 主题 / 语言）经 `sm-core::prefs` JSON 原子写跨重启持久化（F-1 / F-4，`sysmaster_prefs.json`）；`window_state` 仅负责窗口几何。
💭 局部 UI 状态用 `State` 字段，不过度全局化。

## 6. 安全（SEC-001 ~ SEC-013 落地检查）🔴

编号口径以 [`../security-regression.md`](../security-regression.md) 为**唯一权威**；本项目安全基线落在 `sm-sys` / `sm-elevate`，**每条涉及系统操作的 PR 必须逐条核对**：

| 编号 | 要求 | 实现锚点 / 状态 |
|------|------|------------------|
| SEC-001 | 命令注入 0 容忍：原生 windows-rs / `ping.exe` 离散参数，不经 shell | `sm-sys/*`、`metrics/ping.rs` ✅ |
| SEC-002 | base64 参数通道仅作保留兜底 | 原生路径已消除 PowerShell 往返 ✅ |
| SEC-003 | 提权白名单 + 一次性 token | `sm-elevate`；🟡 `runas` 拉起与宿主 `--elevated` 分发**待接线** |
| SEC-004 | 回收站软删白名单 | `sm-sys/src/cleanup/junk.rs`（`FOF_ALLOWUNDO`）✅ |
| SEC-005 | 路径穿越（`..`） | `sm-elevate` 拒绝；🟡 读路径待真机复核 |
| SEC-006 | PID 复用误杀（TOCTOU） | `sm-sys/src/process/terminate.rs` 的 `expected_name` 复核 ✅ |
| SEC-007 | 注入型 UI 渲染 | Iced 原生渲染，无 HTML sink ✅ |
| SEC-008 | 密钥 / token 不落日志 | `sm-core/src/maintenance/log.rs` ✅ |
| SEC-009 | 日志脱敏 | `LogManager::sanitize_line` ✅ |
| SEC-010 | CSP / 宿主权限最小化 | `src-tauri/tauri.conf.json` + `capabilities/default.json`（作用于过渡宿主）✅ |
| SEC-011 | 提权白名单裸前缀越界 | `sm-elevate/src/lib.rs` 分隔符边界校验 ✅ |
| SEC-012 | 提权 token 熵源 | `sm-elevate/src/token.rs`（`getrandom` CSPRNG）✅ |
| SEC-013 | env 展开 fail-open | `sm-elevate/src/validate.rs::expand_env` → `Option` ✅ |

🔴 **命令执行**：一律 `Command::args` 数组化，**禁止** shell 拼接 / `powershell -Command` 拼接用户输入。
🔴 **密钥**：API key 不硬编码；敏感数据不入库；日志/UI 不打印 token / 密码。
🔴 **输入校验**：所有用户输入（路径 / PID / 扩展名 / URL）在落库 / 发命令前校验。
🔴 **不泄露**：日志/UI 不打印 token、密码；原始异常经脱敏后仅入日志。

```rust
// 🔴 BAD：拼接命令行，注入面
Command::new("powershell").arg(format!("Remove-Item {}", user_input));
// 🟢 GOOD：参数数组 + 白名单校验
let path = validate_path(user_input)?; // SEC-006
Command::new("powershell").args(["-NoProfile", "-Command", &script]).arg(path);
```

## 7. 错误处理与日志

🔴 **不崩溃**：系统操作错误必须映射为用户友好 UI（加载 / 成功 / 错误三态），禁止红屏 / panic。
🔴 **缺测诚实**：指标缺测返回 `None`，UI 显式标注「无数据」，禁止以 `0` / 占位值伪装（头号反模式：静默回退 / 虚假成功）。
🟡 **日志**：当前无统一日志设施、未引入 5 级日志运行时，日志屏如实标注「未接入」；生产代码禁止 `dbg!` / 临时 `println!`。
🟡 **异常映射**：原始错误在到达 UI 前脱敏（SEC-009）；原始串仅入日志。
🟡 **全局兜底**：顶层错误经 `sm-app` / `sm-ui` 捕获并转友好文案。

## 8. 测试

🔴 **单测**：所有业务逻辑（`sm-sys` / `sm-app` / `sm-core` 的采集、校验、编排，尤其 PID/路径校验与 token）必须有单测。
💭 **覆盖率门禁（规划中，CI 未生效）**：新增代码行覆盖目标 ≥ 70%，核心逻辑 ≥ 80%（见 `process.md` 路线图）。
🟡 **隔离**：外部依赖（Windows API / 文件 / 进程）用 `Option`/注入或条件编译隔离；一个测试文件只测一个模块。
🟡 **状态全覆盖**：成功 → 错误 → 边界 → 缺测（`None`）路径都要有例。
🟡 **守卫测试**：`sm-core/tests/no_frontend_drift.rs` 拦截 React/TS/Node 前端回流，PR 必须过。
💭 集成测试覆盖核心用户流（清理 / 启动项切换 / 内存释放）。

## 9. 可访问性

🟡 **稳定标识**：`sm-ui` 交互元素 / 容器用 `Tooltip` 文本标识（`nav:*`、`btn:*`、`screen:*`），便于测试与无障碍。
🟡 **对比度**：文字/背景对比 ≥ 4.5:1（主题令牌已保证，自定义色须自查）。
🟡 **触控目标**：可点区域充足；颜色不作为唯一状态指示（配图标/文字）。

## 10. 依赖与包

🟡 **选型**：优先已验证、维护活跃的 crate；定期 `cargo outdated` / `cargo-deny check`。
🟡 **约束**：依赖用 `^` 语义版本；`Cargo.lock` 入库（`--locked` 构建）；`deny.toml` 审计 licenses / 漏洞。
💭 控制传递依赖数量（每个依赖是攻击面）；不引入未使用依赖。

## 11. 国际化（l10n）

F-4（v1.8.204）已接入三语 i18n：语言优先级简体中文（默认）→ 繁体中文 → English，文案集中于 `crates/sm-ui/src/i18n/`（`mod.rs` 逻辑 + `table.rs` 三语表），设置屏语言切换即时生效并随偏好持久化。

🔴 **新增用户可见文案**：必须进 `i18n/table.rs`，三语齐全（单测保证 key 唯一 / 三语非空）；屏代码禁止硬编码文案，动态值用 `tf()` 具名占位。
🟡 **格式**：日期/数字按系统区域显示（如有）；后端透传的自由文本与语义化 `id` 不翻译。
💭 完整规范见 `l10n-standard.md`。

## 12. 静态分析（自动门禁）

🔴 **零告警合并**：`cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings` 与 `cargo fmt --all --check` 必须零 error/warning（CI 强制；`sm-ui` 由独立 job 跑对应命令）。
🟡 **`// allow:` 需理由**：每个抑制必须注释说明为何合理（禁止为过 lint 而抑制）。
🟡 **CI 必过**：`build.yml` 中 fmt/clippy/build/test/版本一致性/200 行/不漂移守卫失败即阻断合并。

## 附：本仓库已具备的良好实践（评审时请延续）

- ✅ `sm-sys` 安全契约：禁止命令行拼接、缺测返回 `None`、PowerShell 走 base64 通道。
- ✅ `sm-elevate`：CSPRNG 一次性 token + 参数校验 + 白名单 op（最小权限）。
- ✅ `no_frontend_drift.rs` 不漂移守卫，拦截已删除的 Web 前端回流。
- ✅ 错误脱敏约定（`Result<T, String>` / `PlatformCall<T>`）；⚠️ 5 级日志与日志写入方**尚未落地**。
- ✅ 主题令牌单一来源（`theme.rs`），明暗双主题。

> 评审者请将上述标准与 [`checklist.md`](checklist.md) 对照使用；标准修订须经团队评审并更新版本号。
