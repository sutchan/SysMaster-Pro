# OpenSpec 规范体系索引

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

> openspec spec 是行为契约、跨技术栈不变；实现锚点从 Flutter 文件路径改为 `crates/` + `src/` 映射（[tasks.md §0.1](../tasks.md)），v2.0 时统一更新 spec 内的实现锚点。

**项目**：SysMaster-Pro（**仅适用于 Windows 平台**的 Flutter 系统优化工具：监控系统资源 CPU/内存/磁盘/网络，执行系统清理与优化）
**建立日期**：2026-07-21
**规范格式**：OpenSpec（每个 feature 一个目录 `specs/<feature>/spec.md`，含 `## Requirements`，需求下含 `#### Scenario: <Given/When/Then>`）
**设计令牌来源**：`prototype/prototype.html` `:root`（详见 `../design/design_system.md`）
**配套文档**：`../design/design_system.md`、`../design/component_library.md`、`../design/interaction_standards.md`

> 本索引实现 **原型屏幕 id ↔ Flutter 文件 ↔ 规范** 的最小颗粒度对齐。每个 spec 的 Requirement 来自对应 `lib/modules/*.dart` 的真实 API 与 `prototype.html` 的实际交互。

## 功能清单（10 个已交付 feature + 3 个占位 spec）

| # | feature | 原型屏幕 id | 模块 API（lib/modules） | Screen（lib/screens） | 说明 |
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

各 spec 中标注 `SEC-xxx` 的场景对齐 `../technical/security_best_practices_report.md`：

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

1. `design-system`（全局约束）→ 2~15 按模块阅读；每个 spec 末尾注明依赖的设计令牌与组件章节。

## 占位 spec 与未来方向

除 10 个已交付 feature 外，另有 **3 个 `status: planned` 占位 spec**，对应 [../ROADMAP.md](../ROADMAP.md) 的中长期规划：

- `ai-recommend` —— AI 优化建议引擎（R-05，本地优先）
- `remote-monitor` —— 远程监控（R-06，同网段聚合）
- `plugin-system` —— 插件机制（R-10，声明式扩展）

占位 spec 仅含目标与安全约束，启动开发前需补全 Requirements/Scenarios。编写与对齐 SOP 见 [AGENTS.md](AGENTS.md)。
