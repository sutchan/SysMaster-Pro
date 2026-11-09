# Memory Cleaner 规范

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

**feature**: memory-cleaner
**原型屏幕**: `screen-memory`
**Flutter 文件**: 模块 `lib/modules/system_cleaner.dart`（`SystemCleaner`）、`lib/modules/process_manager.dart`；Screen `lib/screens/memory_optimizer_screen.dart`
**依赖**: `design_system.md` §2、`component_library.md` §2.3 CleanupLevelCard/§2.7、§1.5 Progress、`interaction_standards.md` §1/§8

## Requirements

### Requirement: 清理级别选择
内存清理应提供"轻度 / 中度 / 深度"三档选择，单选且选中态可辨识。

#### Scenario: 选择级别
- **Given** 用户在内存清理页
- **When** 点击某 `CleanupLevelCard`
- **Then** 该卡 `border-color:primary; background:primary/.10`，其余取消选中；联动更新"预计释放量"

### Requirement: Simulate 模式预览
清理前应先以 simulate 模式预览可释放资源，避免误操作。

#### Scenario: 预览扫描
- **Given** 用户选定清理级别
- **When** 触发预览（如 `getProcessList(simulate:true)` / `scanJunkFiles` 预览）
- **Then** 展示将被清理的对象与预计释放量，不实际释放；提供"确认清理"与"取消"

### Requirement: 执行清理与进度
确认后执行清理，并展示真实进度与可取消能力。

#### Scenario: 执行清理
- **Given** 用户确认清理
- **When** 调用 `cleanJunkFiles(List<JunkFile>)`（或对应内存释放）
- **Then** 通过 `setProgressCallback` 实时更新 `Progress`（determinate），并提供取消按钮；完成触发 success Toast "已释放 X GB"

#### Scenario: 清理失败回退
- **Given** 清理过程中某项失败
- **When** 流程结束
- **Then** 摘要中标注失败项数，错误以脱敏提示（SEC-009），不阻断其余项

### Requirement: 内存趋势可视化
清理前后应可对比内存占用趋势。

#### Scenario: 趋势图
- **Given** 内存清理页渲染
- **When** 绘制趋势
- **Then** 使用 `fl_chart` 迷你 `LineChart`，令牌配色（primary/success），数据来自内存历史
