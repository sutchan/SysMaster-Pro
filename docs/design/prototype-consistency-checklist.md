# 原型-实现一致性审查清单（Prototype ↔ Implementation）

**文档版本**: 1.8.225
**创建日期**: 2026-09-14
**对应任务**: T-21（原型与实现一致性维护）
**适用版本**: v1.8.166

> **🟢 纯 Rust 主线（已切换，当前版本以根 `Cargo.toml` 为准）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

> **v2.0 对照**：`prototype/prototype.html` 仍是 UI 行为参照契约，重写逐屏对照它验收。

> 每次原型（prototype/）迭代或 Flutter 实现变更后，按本清单逐条对照检查。
> 高优先级差距（🔴 视觉/交互阻断、🟡 一致性偏差、💭 优化项）应排入修复。
> 可配合 `scripts/check_version_consistency.mjs`（版本位）与 `docs/standards/ui-component-spec.md` 使用。

## 一、导航与路由（🔴）

- [ ] 原型 NavigationView 各项 ↔ `lib/models/navigation_defaults.dart` 导航项（id / title / icon / route / group / visible / order）一一对应，无遗漏、无多余
- [ ] 简单模式 `kCoreRoutesInSimpleMode` 核心路由集 ↔ 原型"核心功能"页一一对应
- [ ] 折叠 Rail / 展开 NavigationView 两种态 ↔ 应用响应式导航行为一致
- [ ] 专家专属页面（如计划任务、启动项）在简单模式下隐藏，切回简单版自动回退仪表盘

## 二、设计令牌与视觉（🔴/🟡）

- [ ] 色值：原型 `tokens.css` 的 `--primary / --surface / --muted / --accent` 等 ↔ 应用 `sysmaster_theme.dart` `ColorScheme`（用 hex 比对，不凭感觉）
- [ ] 强调色：原型 `--accent` ↔ 应用 primary，在所有 CTA / 选中态一致
- [ ] 圆角：原型 4/8px ↔ 应用组件 `BorderRadius`（SysCard / SysButton 用 8px，勿混用 4/12px）
- [ ] 间距：原型 Tailwind `gap-2=8px` / `p-4=16px` ↔ 应用 `EdgeInsets` 常量一致
- [ ] 表面分层：原型三级表面（fill + stroke 取代阴影）↔ 应用无混用胶囊阴影
- [ ] 字体：原型 Inter / Geologica 等 ↔ 应用字体配置一致

## 三、组件库对照（🟡）

- [ ] `SysButton`：variant（primary/secondary/outline/ghost/destructive）+ size（sm/icon）↔ 原型按钮态
- [ ] `SysBadge`：7 种 variant（neutral/primary/success/warning/destructive/info/critical）↔ 原型徽章色板
- [ ] `SysAlert`：info/success/warning/destructive ↔ 原型 InfoBar / Alert 文案与配色
- [ ] `SysProgress`：进度条色值 / 圆角 ↔ 原型 progress 组件
- [ ] `SysAccordion`：展开/收起箭头旋转动画 ↔ 原型折叠面板
- [ ] `SysCard`：标题 / 图标 / 操作区布局 ↔ 原型卡片
- [ ] `SysEmptyState`：图标 + 标题 + 描述 + 动作 ↔ 原型 empty state
- [ ] 图标库：原型 lucide 图标 ↔ 应用 `Icons.*` 映射（语义一致，勿随意替换）

## 四、交互与动效（🟡）

- [ ] 过渡/微交互时长 ↔ 应用 `AnimationController` / `Curves` 一致
- [ ] 命令面板（cmdk）、ContentDialog、通知、InfoBar 浮层 ↔ 应用对应浮层行为一致
- [ ] 拖动标题栏、最小化/最大化/关闭 ↔ 应用 WindowManager 配置一致
- [ ] 状态三态（loading/success/error）在所有数据屏一致，无红屏崩溃（SEC 铁律）

## 五、无障碍与语义（🟡）

- [ ] 语义化 id：主要容器/区块加 id，与原型 DOM id 对齐（便于测试与 a11y）
- [ ] 对比度满足 WCAG AA；焦点顺序合理；ARIA 标签完备
- [ ] 屏幕阅读器可读：按钮 / 图标按钮有 label

## 六、国际化与文案（🟡）

- [ ] 所有用户可见文案来自 `.arb`，无硬编码中文（原型文案已本地化）
- [ ] 新增键仅补 `app_en.arb` + `app_zh.arb`，按字母序插入；缺失回退 en

## 七、工程与版本（💭/🔴）

- [ ] 安全：命令执行走 `CommandExecutor`，密钥不入代码（SEC-001~010 对照）
- [ ] 单文件拆分：源码 >200 行已按职责拆分（见 `scripts/check_large_files.mjs` 监控，阈值 300）
- [ ] 版本展示位：关于页 / 原型版本号与根 `VERSION` 一致（由 `scripts/version_sync.mjs` 同步，`check_version_consistency.mjs` 校验）
- [ ] 响应式：原型桌面窗口（Mica + 内缩窗口 + 投影）↔ 应用窗口配置

---

*本清单为 PR 模板附带的速查项，发现差距请记入 `docs/design/prototype_audit.md` 并排期修复。*
