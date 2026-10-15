# System Optimizer 规范

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

**feature**: system-optimizer
**原型屏幕**: `screen-optimize`
**Flutter 文件**: 模块 `lib/modules/system_optimizer.dart`（`SystemOptimizer`）、`system_cleaner_optimizer.dart`；Screen `lib/screens/system_optimization_screen.dart` / `system_optimizer_screen.dart`
**依赖**: `design_system.md` §2、`component_library.md` §3（OptimizeCard/OptimizeToggle）、`interaction_standards.md` §1/§8

## Requirements

### Requirement: 视觉效果优化
系统应可读取并持久化 Windows 视觉效果设置。

#### Scenario: 读取与设置
- **Given** 用户打开视觉优化项
- **When** 调用 `getVisualEffectsSettings()` / `setVisualEffectsSettings(settings)`
- **Then** 以 `OptimizeToggle`（Switch）展示，变更经参数数组执行（SEC-003）

### Requirement: 电源计划优化
系统应可读取并设置电源计划。

#### Scenario: 电源计划
- **Given** 用户选择电源计划
- **When** 调用 `getPowerSettings()` / `setPowerPlan(planId)`
- **Then** 应用所选计划，立即持久化并 Toast "已保存"

### Requirement: 系统保护设置
系统应可读取并配置系统保护（还原点等）。

#### Scenario: 系统保护
- **Given** 用户调整系统保护
- **When** 调用 `getSystemProtectionSettings()` / `setSystemProtectionSettings(settings)`
- **Then** 配置生效；涉及还原点创建时走白名单子命令（SEC-003）

### Requirement: 启动项联动
优化页应可联动启动项启停。

#### Scenario: 启动项优化
- **Given** 用户在优化页调整启动项
- **When** 调用 `getStartupItems()` / `enableStartupItem(id)` / `disableStartupItem(id)`
- **Then** 与 `startup_manager` 行为一致，禁用需二次确认

### Requirement: 优化建议
系统应基于现状给出优化建议。

#### Scenario: 建议列表
- **Given** 优化页渲染
- **When** 调用 `getOptimizationSuggestions()`
- **Then** 返回 `OptimizationSuggestion` 列表，按 `OptimizeCard` 展示，可一键应用

### Requirement: 即时持久化
所有优化开关更改应立即持久化，无独立保存按钮。

#### Scenario: 即时保存
- **Given** 用户切换任意优化开关
- **When** 状态变更
- **Then** 立即写入存储，顶部出现 success Toast "已保存"（参考 `interaction_standards.md` §1）
