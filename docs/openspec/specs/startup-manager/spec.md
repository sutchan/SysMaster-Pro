# Startup Manager 规范

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

**feature**: startup-manager
**原型屏幕**: `screen-startup`
**Flutter 文件**: 模块 `lib/modules/startup_manager.dart`（`StartupManager`）；Screen `lib/screens/startup_manager_screen.dart`
**依赖**: `design_system.md` §2、`component_library.md` §2.4 StartupRow/§3、`interaction_standards.md` §1/§3

## Requirements

### Requirement: 启动项启停与删除
系统应支持启用/禁用/删除/添加启动项。

#### Scenario: 启用/禁用
- **Given** 用户切换某启动项 Switch
- **When** 调用 `enableStartupItem(itemId)` / `disableStartupItem(itemId)`
- **Then** 经注册表路径白名单 `_allowedRegistryPathPrefixes`（SEC-002）校验后执行；禁用态以斜体+不透明度 65% 呈现

#### Scenario: 删除/添加
- **Given** 用户删除或添加启动项
- **When** 调用 `deleteStartupItem(itemId)` / `addStartupItem(item)`
- **Then** 删除走二次确认；添加经路径/命令白名单校验（SEC-002）

### Requirement: 影响等级可视化
启动项应展示启动耗时与影响等级。

#### Scenario: 影响分析
- **Given** 启动项列表渲染
- **When** 调用 `getStartupImpactAnalysis()` / `getStartupTimeStats()`
- **Then** 每行显示「启动耗时」与「影响等级」Badge（低/中/高）；顶部显示总启动耗时

### Requirement: 一键优化（高影响非系统）
一键优化仅对"高影响 + 非系统服务"启动项禁用，且需二次确认。

#### Scenario: 一键优化
- **Given** 用户点击"一键优化"
- **When** 系统筛选影响等级=高 且 非系统服务 的启动项
- **Then** 弹确认 Dialog 列出将禁用的项，默认聚焦 Cancel；确认后逐个 `disableStartupItem`，完成后 Toast 摘要

### Requirement: 权限与白名单
涉及注册表/签名操作需遵循安全实践。

#### Scenario: 未签名提示
- **Given** 某启动项未签名
- **When** 渲染该行
- **Then** 提供"信任此发布者"开关，用户确认后加入本地证书白名单（参考 SEC-002 加强项）
