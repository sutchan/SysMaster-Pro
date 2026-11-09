# Process Manager 规范

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

**feature**: process-manager
**原型屏幕**: `screen-process`
**Flutter 文件**: 模块 `lib/modules/process_manager.dart`（`ProcessManagerService`、`ProcessAnalyzerService`）；Provider `lib/providers/process_manager_provider.dart`；Screen `lib/screens/process_manager_screen.dart`
**依赖**: `design_system.md` §2、`component_library.md` §2.3 ProcessRow/§3、`interaction_standards.md` §1/§3/§5

## Requirements

### Requirement: 进程列表默认排序
进程表默认按 CPU 降序排列。

#### Scenario: 默认排序
- **Given** 进程页加载完成
- **When** 渲染 `getProcessList(simulate:false)` 结果
- **Then** 表格默认按 CPU 降序，并在表脚标注"共 N 个进程 · 按 CPU 降序"

#### Scenario: 切换排序
- **Given** 用户点击列头
- **When** 选择排序字段
- **Then** 支持按 CPU / 内存 / 磁盘 I/O / 网络 / PID / 启动时间排序，列头 `aria-sort` 更新

### Requirement: 搜索与筛选
进程列表应支持按名称/PID 搜索。

#### Scenario: 搜索
- **Given** 用户在搜索框输入关键字
- **When** 输入 `processSearch`（名称 / PID）
- **Then** 实时过滤列表；无匹配时显示"无进程匹配"空状态 + [重置筛选]

### Requirement: 结束进程二次确认
结束进程属破坏性操作，必须二次确认且焦点默认 Cancel。

#### Scenario: 结束确认
- **Given** 用户 hover 某进程行并点击"终止"
- **When** 触发 `terminateProcess(pid, force)`
- **Then** 弹出确认 Dialog："结束进程 <名称>？将关闭其所有窗口，未保存数据会丢失"，默认聚焦"取消"；Enter/Space 不触发"结束进程"（destructive）按钮

#### Scenario: PID 校验
- **Given** 确认结束进程
- **When** 执行前
- **Then** 先 `validatePid(pid)`（SEC-005：4≤pid≤65535 且非系统关键进程）；非法则阻断并脱敏提示

#### Scenario: 命令安全
- **Given** 校验通过并执行
- **When** 调用系统命令
- **Then** 使用 `Process.run('powershell.exe', ['-Command','Stop-Process','-Id', pid.toString()])`，`runInShell:false`（SEC-001），不拼接字符串

### Requirement: 进程详情与优先级
系统应提供进程详情、优先级设置与挂起/恢复。

#### Scenario: 详情与优先级
- **Given** 用户查看进程详情
- **When** 调用 `getProcessDetail(pid)` / `setProcessPriority(pid, priority)`
- **Then** 展示详情；优先级变更经二次确认后执行

#### Scenario: 挂起/恢复
- **Given** 用户挂起/恢复进程
- **When** 调用 `suspendProcess(pid)` / `resumeProcess(pid)`
- **Then** 状态更新以 Badge 标注；危险操作写入审计日志

### Requirement: 进程风险分析
系统应提供进程风险评级辅助决策。

#### Scenario: 风险评估
- **Given** 用户评估某进程
- **When** 调用 `assessProcessRisk(pid)` / `analyzeResourceUsage(pid)` / `analyzeDependencies(pid)` / `generateProcessReport(pid)`
- **Then** 返回 `ProcessRiskAssessment` 等，以 `ProcessAnalyzerService` 渲染风险等级（影响结束确认文案）
