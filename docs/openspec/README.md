# OpenSpec 规范体系索引

> **🟢 纯 Rust 主线（已切换，当前版本以根 `Cargo.toml` 为准）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

> openspec spec 是**历史需求锚点**（R-13 前的行为契约，部分行为已与现行实现脱节，**不构成现行实现契约**；实现状态以 [tasks.md](../tasks.md) 与 `crates/` 源码为准）；实现锚点为 Flutter 文件路径，仅供历史回溯；`src/`（React/TS）已删除。

**项目**：SysMaster-Pro（**仅适用于 Windows 平台**的纯 Rust / Iced 系统优化工具：监控系统资源 CPU/内存/磁盘/网络，执行系统清理与优化）
**建立日期**：2026-07-21
**规范格式**：OpenSpec（每个 feature 一个目录 `specs/<feature>/spec.md`，含 `## Requirements`，需求下含 `#### Scenario: <Given/When/Then>`）
**设计令牌来源**：`prototype/prototype.html` `:root`（详见 `../design/design_system.md`）
**配套文档**：`../design/design_system.md`、`../design/component_library.md`、`../design/interaction_standards.md`

> 🗄 **下表为 R-13 前 Flutter/Dart 实现锚点（历史归档，冻结）**：仅用于回溯 spec 与旧模块的对应关系，**不是现行实现依据**。现行锚点为 `crates/sm-*/src/` 模块（见 [`docs/standards/architecture-spec.md`](../standards/architecture-spec.md) 与 [`docs/openspec/AGENTS.md`](AGENTS.md) §0）；`lib/modules/*.dart` / `lib/screens/*.dart` 路径已删除，禁止在新文档中引用为现行代码。归档治理见 [`docs/ARCHIVE.md`](../ARCHIVE.md)。

> 本索引实现 **原型屏幕 id ↔ Flutter 文件 ↔ 规范** 的最小颗粒度对齐（历史）。每个 spec 的 Requirement 来自对应 `lib/modules/*.dart` 的真实 API 与 `prototype.html` 的实际交互（R-13 前）。

## 功能清单（10 个已交付 feature + 3 个占位 spec）

> ⚠️ 表中「模块 API」「Screen」两列为 **Flutter 时代历史路径**，现行等同能力见 `crates/sm-ui/src/<screen>.rs` 与 `crates/sm-sys/src/<domain>/`；下表不随版本 bump 回刷。

| # | feature | 原型屏幕 id | 模块 API（lib/modules，历史） | Screen（lib/screens，历史） | 说明 |
|---|---------|-------------|--------------------------|------------------------|------|
| 1 | design-system | `screen-components` | `lib/theme/sysmaster_theme.dart`（`SysMasterTokens`/`ExtraTokens` 已落地）、`lib/models/app_settings.dart`（`uiMode` 已落地） | `design_system_screen.dart`（可选增强，未建） | 设计令牌、主题、组件一致性、**界面模式（简单/专家）** 已真实落地；仅组件自检页为可选增强 |
| 2 | dashboard | `screen-dashboard` | 聚合首屏（CPU/Mem/Disk 预取） | `dashboard_screen.dart` | 仪表盘首屏 ≤4 卡+1 图+1 快捷 |
| 3 | performance-monitor | `screen-monitoring` | `performance_monitor.dart` | `performance_monitor_screen.dart` | CPU/内存/磁盘/GPU/网络实时监控 |
| 4 | memory-cleaner | `screen-memory` | `system_cleaner.dart`、`process_manager.dart` | `memory_optimizer_screen.dart` | 清理级别选择、simulate 预览、清理 |
| 5 | system-optimizer | `screen-optimize` | `system_optimizer.dart`、`system_cleaner_optimizer.dart` | `system_optimization_screen.dart` | 视觉/电源/系统保护/启动项优化 |
| 6 | process-manager | `screen-process` | `process_manager.dart` | `process_manager_screen.dart` | 列表/排序/搜索/结束二次确认/优先级 |
| 7 | startup-manager | `screen-startup` | `startup_manager.dart` | `startup_manager_screen.dart` | 启用/禁用/删除/一键优化(高影响) |
| 8 | network-monitor | `screen-network` | `network_monitor.dart` | `network_monitor_screen.dart` | 速率/流量/连接/适配器/端口/ping |
| 9 | log-viewer | `screen-logs` | `log_manager.dart` | `log_viewer_screen.dart` | 级别/标签筛选/清空/导出脱敏 |
| 10 | settings | `screen-settings` | `lib/providers/settings_provider.dart` | `settings_screen.dart` | 四象限、即时持久化、主题切换 |

## 安全规范（跨模块引用）

各 spec 中标注 `SEC-xxx` 的场景为 **R-13 前历史锚点**（Flutter/Dart API，已作废）；现行安全基线见 [`../security-regression.md`](../security-regression.md) 与 [`../code_review/standard.md`](../code_review/standard.md)：

> ⚠️ 下列 SEC 条目为 **R-13 前 Flutter/Dart 实现锚点，已作废**，仅供回溯 spec 场景来源；现行编号语义见上节链接。

- SEC-001 命令注入·进程终止：`Process.run('powershell.exe', ['-Command','Stop-Process','-Id', pid])`，`runInShell:false`
- SEC-002 命令注入·启动项：注册表路径白名单 `_allowedRegistryPathPrefixes`
- SEC-003 命令注入·清理：子命令白名单，`runInShell:false`
- SEC-005 PID 校验：`4 <= pid <= 65535` 且非系统关键进程
- SEC-006 路径注入：`PathValidator.isPathSafe`（`..`/根校验/白名单）
- SEC-007 导出扩展名白名单 `.log/.json/.txt`
- SEC-008 LogManager 单例生命周期（provider 管理）
- SEC-009 错误消息脱敏：`ErrorMessageSanitizer.sanitize(includeDetails:false)`
- SEC-010 命令超时：默认 30s，超时 Toast 提示

## 阅读顺序建议

1. `design-system`（全局约束）→ 2~10 按已交付模块阅读（另 3 个 `status: planned` 占位 spec 见下节）；每个 spec 末尾注明依赖的设计令牌与组件章节。

## 占位 spec 与未来方向

除 10 个已交付 feature 外，另有 **3 个 `status: planned` 占位 spec**，对应 [../ROADMAP.md](../ROADMAP.md) 的中长期规划：

- `ai-recommend` —— AI 优化建议引擎（R-05，本地优先）
- `remote-monitor` —— 远程监控（R-06，同网段聚合）
- `plugin-system` —— 插件机制（R-10，声明式扩展）

占位 spec 仅含目标与安全约束，启动开发前需补全 Requirements/Scenarios。编写与对齐 SOP 见 [AGENTS.md](AGENTS.md)。
