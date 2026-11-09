# Settings 规范

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

**feature**: settings
**原型屏幕**: `screen-settings`
**Flutter 文件**: Provider `lib/providers/settings_provider.dart`；Screen `lib/screens/settings_screen.dart`
**依赖**: `design_system.md` §2/§7、`component_library.md` §3（SettingsGroup/SettingsSwitch/ThemePicker）、`interaction_standards.md` §1/§4
**界面模式**: 与 `design-system` spec `Requirement: 界面模式切换` 联动；设置页"界面与体验"分组暴露 `uiMode` 开关

## Requirements

### Requirement: 界面模式切换
设置应支持"简单版 / 专家版"两种界面模式，并可即时切换与持久化。

#### Scenario: 模式入口
- **Given** 设置页"界面与体验"分组
- **When** 用户切换"专家版界面"开关
- **Then** `SettingsProvider` 更新 `uiMode`（`'simple'` 或 `'expert'`）并即时写入 `shared_preferences`；顶栏快速切换按钮与之一致

#### Scenario: 导航过滤
- **Given** 用户切换界面模式
- **When** 应用重绘导航
- **Then** 简单版仅展示核心功能项（仪表盘/内存清理/磁盘分析/系统清理/系统优化/进程管理/启动项管理/设置）；专家版展示全部导航；位于专家版专属页面时切换回简单版应回退到仪表盘

#### Scenario: 默认值
- **Given** 首次启动
- **When** 读取 `uiMode`
- **Then** 默认 `'simple'`（简单版），无历史配置时安全降级

### Requirement: 四象限分组
设置应按"外观 / 扫描清理 / 更新 / 隐私安全"四象限分组，每组 3–5 项。

#### Scenario: 分组渲染
- **Given** 设置页打开
- **When** 渲染 `SettingsGroup`
- **Then** 四组各含 3–5 个选项；开关右侧对齐，下方小字说明

### Requirement: 即时持久化
设置更改应立即持久化，无独立保存按钮。

#### Scenario: 即时保存
- **Given** 用户切换任意设置项
- **When** 状态变更
- **Then** 立即写入 `shared_preferences`，顶部出现 success Toast "已保存"

### Requirement: 主题切换
设置应支持亮/暗主题切换。

#### Scenario: 切换主题
- **Given** 用户在外观组选择主题
- **When** `SettingsProvider` 更新 `themeMode`
- **Then** 根 `data-theme`（原型）/ `SysMasterTokens` 实例（Flutter）切换，全应用重绘（见 `design-system` spec）

#### Scenario: 跟随系统
- **Given** 选择"跟随系统"
- **When** 系统主题变化
- **Then** 应用自动切换亮暗，对比度满足 AA

### Requirement: 隐私与安全设置
隐私/安全组应暴露敏感相关开关并写入审计。

#### Scenario: 审计开关
- **Given** 用户开启"操作审计"
- **When** 任意危险操作发生
- **Then** 写入 `logs/audit.jsonl`；设置项关联"安全日志"只读视图入口（SEC-009 加强项）

### Requirement: 可访问性闭环
设置项须满足键盘可达与对比度。

#### Scenario: 键盘可达
- **Given** 用户使用键盘
- **When** Tab 遍历设置项
- **Then** 所有 Switch/控件可聚焦并显示 `focus-ring`；`Esc` 关闭可能弹出的子设置 Dialog
