# Design System 规范

> **🟢 纯 Rust 主线（已切换；当前版本以根 `Cargo.toml` 为准，横幅不随版本 bump）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../../../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡参考、为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../../../standards/README.md)，任务追踪见 [`tasks.md`](../../../tasks.md)。

**feature**: design-system
**原型屏幕**: `screen-components`
**Flutter 文件**: 主题 `lib/providers/settings_provider.dart`（已落地）；令牌扩展 `lib/theme/sysmaster_theme.dart`（**已落地**，提供 `SysMasterTokens` + `ExtraTokens` 两个 `ThemeExtension`，HSL 三元组与 `prototype.html` `:root` 对齐）；界面模式 `lib/models/app_settings.dart` 的 `uiMode`（简单/专家）经 `AppSettings.filteredNavigationItems()` 真实生效；自检页 `lib/screens/design_system_screen.dart`（**可选增强，尚未创建**，不影响其余 Requirement 落地）
**依赖**: `../../../design/design_system.md`、`../../../design/component_library.md`、`../../../design/interaction_standards.md`

## Requirements

### Requirement: 设计令牌集中管理
系统应以 `ThemeExtension`（建议 `SysMasterTokens`）集中管理所有设计令牌，禁止在组件中硬编码颜色/字号。所有色值使用 HSL 三元组，与 `prototype.html` `:root` 1:1 对齐。

#### Scenario: 取色不硬编码
- **Given** 任意 UI 组件需要主色
- **When** 组件渲染时
- **Then** 通过 `Theme.of(context).extension<SysMasterTokens>()!.primary` 取色，而非 `Colors.blue` 等字面量

#### Scenario: 透明度叠加
- **Given** 需要"主色选中态背景"
- **When** 绘制选中态
- **Then** 使用 `primary.withOpacity(0.10)`，对应原型 `hsl(var(--primary) /.10)`

### Requirement: 深色模式切换
应通过根属性/Provider 实例切换亮暗主题，组件代码零改动。

#### Scenario: 切换主题
- **Given** 用户在设置中切换主题
- **When** `SettingsProvider` 更新 `themeMode`
- **Then** 全局令牌切换为 light/dark 实例，所有组件自动重绘，无需条件分支

#### Scenario: 暗色对比度
- **Given** 处于暗色模式
- **When** 渲染 `muted-foreground` 文本（14px 正文）
- **Then** 对比度满足 WCAG 2.1 AA（不足时提升 L 值）

### Requirement: 界面模式切换
系统应支持"简单版 / 专家版"两种界面模式，作为全局 UI 容器级约束。

#### Scenario: 导航显隐
- **Given** 任一导航分组
- **When** 处于简单版模式
- **Then** 高级功能导航项隐藏；整组导航若无可见项则整组（标题+列表）隐藏

#### Scenario: 页面回退
- **Given** 当前位于专家版专属页面
- **When** 切换到简单版
- **Then** 自动回退到核心页面（仪表盘），避免空屏幕

#### Scenario: 持久化与同步
- **Given** 用户切换模式
- **When** 通过顶栏或设置页任一入口
- **Then** 两处入口状态一致并写入 `localStorage`（原型）/ `shared_preferences`（Flutter），刷新后保持

### Requirement: 强语义色约束
单个页面强语义色（Primary/Success/Warning/Destructive）合计不超过 3 种。

#### Scenario: 仪表盘配色
- **Given** 仪表盘首屏
- **When** 渲染指标卡
- **Then** 仅使用 Primary + Success；仅当 C 盘占用 >75% 时追加 Warning，总数 ≤3

### Requirement: 组件可访问性基线
所有交互组件必须遵循统一可访问性基线。

#### Scenario: 焦点环
- **Given** 用户 Tab 聚焦按钮/输入框
- **When** 元素获得焦点
- **Then** 显示 3px `ring` 焦点环（`focus-visible`）

#### Scenario: 最小点击区
- **Given** 触控/小屏环境
- **When** 渲染图标按钮
- **Then** 点击区 ≥ 44×44px（以 padding 撑开）

### Requirement: 动效与降级
动效时长遵循统一表，并在 `prefers-reduced-motion` 下降级。

#### Scenario: 页面进入动效
- **Given** 切换到新屏幕
- **When** 屏幕进入
- **Then** 触发 `fade-in`（300–400ms，opacity 0→1 + translateY 6px→0）

#### Scenario: 减少动效偏好
- **Given** 系统开启"减少动态效果"
- **When** 任意动效触发
- **Then** 时长降级至 ~0ms，保留布局与语义不变
