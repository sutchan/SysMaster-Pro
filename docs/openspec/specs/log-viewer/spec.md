# Log Viewer 规范

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

**feature**: log-viewer
**原型屏幕**: `screen-logs`
**Flutter 文件**: 模块 `lib/modules/log_manager.dart`（`LogManager`）；Screen `lib/screens/log_viewer_screen.dart`
**依赖**: `design_system.md` §2、`component_library.md` §3（LogRow/LogFilter/ExportLogDialog）、`interaction_standards.md` §2/§3

## Requirements

### Requirement: 日志等级与展示
系统应提供分级日志，并以级别色区分。

#### Scenario: 读取日志
- **Given** 日志页打开
- **When** 访问 `logEntries`（或 `getLogsByLevel` / `getLogsByTag`）
- **Then** 以 `LogRow` 展示，级别（Debug/Info/Warning/Error/Critical）用对应 Badge 语义色

### Requirement: 筛选
日志应支持按级别/标签筛选。

#### Scenario: 筛选
- **Given** 用户选择级别或标签
- **When** 调用 `getLogsByLevel(level)` / `getLogsByTag(tag)`
- **Then** 列表实时过滤；无匹配显示对应空状态

### Requirement: 清空与导出（脱敏）
清空与导出为敏感操作，须安全处理。

#### Scenario: 清空
- **Given** 用户清空日志
- **When** 调用 `clearLogs()`
- **Then** 二次确认后清空，Toast 反馈

#### Scenario: 导出脱敏
- **Given** 用户导出日志
- **When** 调用 `exportLogs(path)`
- **Then** 路径经扩展名白名单 `.log/.json/.txt` 校验（SEC-007）；导出内容不含原始堆栈/PID/绝对路径（SEC-009）；失败输入框红框+脱敏提示

### Requirement: 单例生命周期
LogManager 为单例，其 dispose 不应关闭全局实例。

#### Scenario: 生命周期
- **Given** 主屏幕持有 `late final LogManager`
- **When** 页面 dispose
- **Then** 不关闭单例实例（SEC-008）；由 Provider 管理同一实例生命周期

### Requirement: 无日志空状态
当系统稳定无日志时应有正向空状态。

#### Scenario: 无日志
- **Given** 日志为空
- **When** 渲染列表
- **Then** 显示 success 色空状态"暂无日志记录"+ 柔和脉冲，不视为错误
