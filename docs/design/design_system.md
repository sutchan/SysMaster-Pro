# SysMaster-Pro 设计系统规范

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**：文档与规范工程师
**对应原型**：`prototype/prototype.html` v1.7.2（shadcn/ui + Tailwind + Lucide + Chart.js）
**权威素材**：`prototype/css/tokens.css`（设计令牌单一来源，由 `prototype.html` 引入）

> **🟢 纯 Rust 主线（已切换，当前 v1.8.205 · 2026-11-07 文档同步）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

> **v2.0 落地**：设计令牌 v2.0 落地为 CSS 自定义属性（`:root` 变量），Material Widget 组件 → React 组件（`src/components/`），令牌语义不变。

> 本规范所有设计令牌（Design Token）**逐字**来自 `prototype.html` 的 `:root` 与 `[data-theme="dark"]`，与 Flutter 主题系统的 `ThemeExtension` 一一对齐。任何 UI 实现不得硬编码颜色/字号，统一经由 `SysMasterTokens` 取色。

---

## 1. 概述与设计原则

SysMaster-Pro 是一款**仅适用于 Windows 平台**的系统优化工具（监控系统资源 CPU/内存/磁盘/网络，执行系统清理与优化）。界面语言为简体中文，用户主要为具备一定技术背景的运维/高级用户，但同样需照顾普通用户的可读性与安全性。

### 1.1 四大设计原则

| 原则 | 说明 | 落地要点 |
|------|------|----------|
| **极简（Minimal）** | 去除一切非必要装饰，信息密度服务于"一眼可读" | 单页强语义色 ≤ 3 种；卡片默认无阴影，仅 hover 加深；禁用无意义渐变 |
| **清晰层级（Clear Hierarchy）** | 用字号、字重、颜色建立视觉秩序，而非边框堆叠 | Display/H2/H3/Body/Caption 五级排版；主操作唯一高亮 |
| **一致性（Consistent）** | 同类操作在所有页面行为一致 | 见 `component_library.md`；危险操作全部二次确认且焦点默认 Cancel |
| **无障碍（WCAG 2.1 AA）** | 所有正文对比度 ≥ 4.5:1，交互元素可键盘可达 | Primary/Success/Warning/Destructive 在 14px 正文均满足 AA；`focus-ring` 保留 3px ring |

### 1.2 令牌管理约定

- 颜色**全部使用 HSL 三元组**（`H S% L%`），便于通过 `.withOpacity()` 做层级叠加。
- 主题切换走 `data-theme` 根属性（原型）或 `ThemeExtension` 实例切换（Flutter），**不依赖任何 JS/UI 框架**。
- 新增自定义色必须先归入既有语义色，禁止新增无语义的"一次性颜色"。

---

## 2. 色彩系统

所有色值源自 `prototype.html` `:root`（亮色）与 `[data-theme="dark"]`（暗色）。格式为 `HSL(H S% L%)`。

### 2.1 语义色总表

| 语义 | Token | 亮色 | 暗色 | 用途 | 对比度要求 |
|------|-------|------|------|------|-----------|
| 背景 | `--background` | `210 40% 98%` | `222 47% 6%` | 页面底色、骨架屏底色 | — |
| 前景（正文） | `--foreground` | `222 47% 11%` | `210 40% 98%` | 正文、标题主色 | ≥ 4.5:1 |
| 卡片 | `--card` | `0 0% 100%` | `222 47% 8%` | 卡片/弹窗底色 | — |
| 卡片前景 | `--card-foreground` | `222 47% 11%` | `210 40% 98%` | 卡片内正文 | ≥ 4.5:1 |
| 主色 | `--primary` | `221 83% 53%` | `217 91% 60%` | 主按钮、关键进度、品牌渐变左端 | ≥ 4.5:1 |
| 主色前景 | `--primary-foreground` | `210 40% 98%` | `222 47% 11%` | 主按钮上的文字 | ≥ 4.5:1 |
| 辅助 | `--secondary` | `210 40% 96%` | `217 32% 17%` | 次级按钮、Tab 容器、斑马底 | — |
| 辅助前景 | `--secondary-foreground` | `222 47% 11%` | `210 40% 98%` | 次级按钮文字 | ≥ 4.5:1 |
| 弱化 | `--muted` | `210 40% 96%` | `217 32% 17%` | 次级区块、骨架屏、进度条底 | — |
| 弱化前景 | `--muted-foreground` | `215 16% 47%` | `215 20% 65%` | 元信息、Caption、占位符、表头 | ≥ 4.5:1（暗色需复核） |
| 强调 | `--accent` | `210 40% 96%` | `217 32% 17%` | hover 背景、下拉项、ghost 按钮 hover | — |
| 强调前景 | `--accent-foreground` | `222 47% 11%` | `210 40% 98%` | 强调区文字 | ≥ 4.5:1 |
| 危险 | `--destructive` | `0 72% 51%` | `0 62% 45%` | 危险操作、结束进程、错误日志 | ≥ 4.5:1 |
| 危险前景 | `--destructive-foreground` | `210 40% 98%` | `210 40% 98%` | 危险按钮文字 | ≥ 4.5:1 |
| 成功 | `--success` | `142 71% 45%` | `142 71% 45%`（明暗同值） | 正常状态、清理完成、可释放空间 | ≥ 4.5:1 |
| 警告 | `--warning` | `38 92% 50%` | `38 92% 50%`（明暗同值） | 轻度风险、C 盘占用 >75%、建议项 | ≥ 4.5:1 |
| 信息 | `--info` | `217 91% 60%` | `217 91% 60%（明暗同值）` | 信息徽章、网络指标、图表第三序列 | ≥ 4.5:1 |
| 边框 | `--border` | `214 32% 91%` | `217 32% 20%` | 卡片边框、表格分割线、输入框底 | — |
| 输入框 | `--input` | `214 32% 91%` | `217 32% 20%`（同 border） | 输入框边框 | — |
| 焦点环 | `--ring` | `221 83% 53%` | `224 76% 48%` | focus-visible 焦点环 | — |
| 品牌 1 | `--brand` | `221 83% 53%` | `221 83% 53%`（同 primary） | 品牌渐变左端 | — |
| 品牌 2 | `--brand-2` | `262 83% 58%` | `262 83% 68%` | 品牌渐变中/右端、辅助强调 | — |
| 品牌 3 | `--brand-3` | `188 86% 53%` | `188 86% 53%` | 品牌渐变右端 | — |

### 2.2 强语义色约束（信息架构红线）

> ⚠️ **一个页面中强语义色（Primary / Success / Warning / Destructive）合计不宜超过 3 种**，否则页面会陷入"报警感"。

| 场景 | 允许的强语义色 | 说明 |
|------|----------------|------|
| 仪表盘首屏 | Primary + Success +（Warning 仅当 C 盘 >75%） | 默认 2 种，异常态最多 3 种 |
| 进程管理 | Primary（操作）+ Destructive（结束进程） | 状态用 Badge 弱化色，不计入强色 |
| 系统清理 | Primary（执行）+ Success（预估释放） | 警告在确认弹窗内出现 |
| 错误页 | Destructive（单一） | 全局仅 1 种，避免叠加 |

### 2.3 渐变与特殊色

- 品牌渐变（`.bg-brand`）：`linear-gradient(135deg, --brand 0%, --brand-2 50%, --brand-3 100%)`，用于 Logo、关键 CTA 背景。
- 品牌文字（`.text-brand`）：`linear-gradient(135deg, --brand, --brand-2)` + `background-clip: text`，用于大标题强调。
- Glass 卡片：`.glass` = `card / .85` + `backdrop-filter: blur(8px)` + `1px border`，用于浮层/抽屉。

---

## 3. 字体排印

中文字体栈：`Inter → Microsoft YaHei UI → Segoe UI Emoji`；数字/代码等宽：`JetBrains Mono → Menlo → Consolas`。

| Token | 字号 | 行高 | 字重 | 使用场景 | 对应 Flutter `TextStyle` |
|-------|------|------|------|----------|---------------------------|
| **Display** | 28–36px | 1.2 | 700 | 仪表盘大标题、欢迎屏、清理完成大数值 | `displayMedium`/`displayLarge`（自定义） |
| **H2** | 22–24px | 1.25 | 700 | 功能模块标题、页面副标题 | `titleLarge` |
| **H3** | 16–18px | 1.35 | 600 | 卡片标题、表格列头 | `titleMedium` |
| **Body** | 14–15px | 1.55 | 400/500 | 正文、按钮、下拉、表格内容 | `bodyMedium` |
| **Caption** | 11–12px | 1.55 | 400/500 | 元信息、路径、PID、时间戳 | `bodySmall`/`labelSmall` |
| **Mono** | 12–13px | 1.55 | 500 | PID、文件路径、JSON、网络四元组 | `bodyMedium` + `fontFamily: mono` |

**规则**：
- 正文最小 14px（满足 AA 对比度），Caption 不低于 11px。
- 数字与路径强制 Mono，避免 1/l、0/O 混淆。
- 表头 `text-transform: uppercase; letter-spacing: .04em; font-size: 12px`。

---

## 4. 间距与圆角

### 4.1 间距（8pt 模数）

| 令牌 | px | 典型用途 |
|------|----|----------|
| xs | 4 | 图标与文字间距、Badge 内边距 |
| sm | 8 | 控件内间距、列表项垂直间隙 |
| md | 12 | 卡片内小组间距、表单 label→输入 |
| lg | 16 | 区块内边距、栅格 gap |
| xl | 20 | 卡片外边距、段落间距 |
| 2xl | 24 | 页面主间距、卡片 padding |
| 3xl | 32 | 大区块/section 间距 |
| 4xl | 48 | 页首/页尾留白 |

> 禁止出现非模数的"感觉派"间距（如 5/7/10/14px 等）。

### 4.2 圆角层级

| 层级 | 值 | 计算 | 用途 |
|------|----|------|------|
| sm | `calc(--radius - 4px)` ≈ 6.4px | `--radius - 4px` | Input/Textarea、小 Badge 内元素 |
| md | `calc(--radius - 2px)` ≈ 8.4px | `--radius - 2px` | 小型按钮 `.btn-sm` |
| base | `--radius` = 0.65rem ≈ 10.4px | 全局基础 | 标准按钮、卡片、Dialog |
| lg | `calc(--radius * 1.4)` ≈ 14.6px | `--radius * 1.4` | 大卡、弹窗、MetricCard |

### 4.3 阴影

使用 2–3 层叠而非单一层：
- 卡片静止：`0 1px 0 rgba(15,23,42,.03), 0 2px 8px -4px rgba(15,23,42,.06)`。
- 卡片 hover：`0 2px 0 rgba(15,23,42,.03), 0 10px 30px -10px rgba(15,23,42,.15)`。
- glass：`0 1px 0 rgba(255,255,255,.04) inset, 0 8px 24px -8px rgba(15,23,42,.12)`。
- 移动端禁用 hover 阴影以减少性能损耗。

---

## 5. 图标规范

- **图标库**：[Lucide Icons](https://lucide.dev/)（原型已通过 CDN 引入，Flutter 侧建议使用 `lucide_icons` 或自建等价 SVG 集）。
- **尺寸**：`14 / 16 / 18 / 24 px` 四档。

| 尺寸 | 场景 |
|------|------|
| 14px | 表内行操作、Badge 内图标 |
| 16px | 按钮内图标、列表项图标、Tab 图标 |
| 18px | 卡片标题图标、侧栏折叠态 |
| 24px | MetricCard 的 icon chip、空状态大图标、页面级图标 |

- **颜色**：随文本层级走 `--foreground` / `--muted-foreground`，不额外加描边或滤镜。
- **触控**：图标按钮（`.btn-icon`）点击区 44×44px，图标本身可 18/24px，用 padding 撑开。

---

## 6. 动效规范

### 6.1 时长表

| 动效 | 时长 | 缓动 | 触发 |
|------|------|------|------|
| hover 反馈 | 150ms | `ease` | 所有按钮/卡片 hover |
| 过渡（颜色/边框/背景） | 200ms | `ease` | focus、state 切换 |
| 微缩放（按下） | 150ms | `ease` | `transform: scale(.98)` on `:active` |
| Tab 切换内容淡入 | 200ms | `ease` | `fadeIn` |
| 页面进入 | 300–400ms | `ease-out` | `fade-in`（opacity 0→1 + translateY 6px→0） |
| 抽屉/侧栏滑入 | 300ms | `ease-out` | `slide-in-right`（translateX 100%→0） |
| 折叠展开 | 200–300ms | `ease` | Accordion max-height |
| 脉冲环（加载态） | 1.6s | `cubic-bezier(.24,.9,.34,1)` infinite | 扫描等待 |
| 骨架屏脉冲 | 1.4s | `ease` infinite | `pulse` |

### 6.2 缓动函数

- 标准：`ease` / `ease-out`。
- 弹性脉冲：`cubic-bezier(.24,.9,.34,1)`。

### 6.3 可访问性（prefers-reduced-motion）

- 在 `:root` / 全局样式中加入：

```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: .001ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: .001ms !important;
    scroll-behavior: auto !important;
  }
}
```

- Flutter 侧：在 `MediaQuery.of(context).disableAnimations == true` 时，将 `AnimatedContainer`/`AnimatedSwitcher` 的 `duration` 置 0，或直接用静态组件替代。
- 禁止用动效传递**唯一**的状态信息（如仅用颜色变化表示成功/失败），必须辅以文字/图标。

---

## 7. 深色模式策略

- **切换机制**：原型通过 `<html data-theme="dark">` 根属性切换；Flutter 通过 `SettingsProvider` 切换 `SysMasterTokens` 的 light/dark 实例（见 `lib/providers/settings_provider.dart`）。
- **实现方式**：所有颜色以 HSL 三元组声明为 CSS 变量（原型）或 `Color` 常量（Flutter）。暗色仅覆盖变量值，组件代码**零改动**。
- **HSL 叠加**：通过 `hsl(var(--primary) / .10)` 等透明度叠加实现"选中态背景""Badge 底色"，无需新增色值。
- **对比度复核**：暗色下 `--muted-foreground` = `215 20% 65%`，需在 14px 正文情景下复核 AA；如不足，使用 `--foreground` 或提高 L 值。
- **图表**：Chart.js / fl_chart 的网格、刻度、系列色需随主题切换，使用对应 token 而非硬编码 `#xxx`。

---

## 8. 与 Flutter ThemeExtension 的映射

### 8.1 令牌映射表（原型 token → Flutter 取值）

| 原型 CSS 变量 | Flutter 字段（建议） | 取值（light） | 取值（dark） |
|---------------|----------------------|---------------|--------------|
| `--background` | `tokens.background` | `HSLColor.fromAHSL(1,210,0.40,0.98)` | `HSLColor.fromAHSL(1,222,0.47,0.06)` |
| `--foreground` | `tokens.foreground` | `HSLColor.fromAHSL(1,222,0.47,0.11)` | `HSLColor.fromAHSL(1,210,0.40,0.98)` |
| `--card` | `tokens.card` | `HSLColor.fromAHSL(1,0,0,1)` | `HSLColor.fromAHSL(1,222,0.47,0.08)` |
| `--primary` | `tokens.primary` | `HSLColor.fromAHSL(1,221,0.83,0.53)` | `HSLColor.fromAHSL(1,217,0.91,0.60)` |
| `--secondary` | `tokens.secondary` | `HSLColor.fromAHSL(1,210,0.40,0.96)` | `HSLColor.fromAHSL(1,217,0.32,0.17)` |
| `--muted` | `tokens.muted` | `HSLColor.fromAHSL(1,210,0.40,0.96)` | `HSLColor.fromAHSL(1,217,0.32,0.17)` |
| `--muted-foreground` | `tokens.mutedForeground` | `HSLColor.fromAHSL(1,215,0.16,0.47)` | `HSLColor.fromAHSL(1,215,0.20,0.65)` |
| `--accent` | `tokens.accent` | `HSLColor.fromAHSL(1,210,0.40,0.96)` | `HSLColor.fromAHSL(1,217,0.32,0.17)` |
| `--destructive` | `tokens.destructive` | `HSLColor.fromAHSL(1,0,0.72,0.51)` | `HSLColor.fromAHSL(1,0,0.62,0.45)` |
| `--success` | `tokens.success` | `HSLColor.fromAHSL(1,142,0.71,0.45)` | 同 light |
| `--warning` | `tokens.warning` | `HSLColor.fromAHSL(1,38,0.92,0.50)` | 同 light |
| `--info` | `tokens.info` | `HSLColor.fromAHSL(1,217,0.91,0.60)` | 同 light |
| `--border` | `tokens.border` | `HSLColor.fromAHSL(1,214,0.32,0.91)` | `HSLColor.fromAHSL(1,217,0.32,0.20)` |
| `--input` | `tokens.input` | 同 border | 同 border |
| `--ring` | `tokens.ring` | `HSLColor.fromAHSL(1,221,0.83,0.53)` | `HSLColor.fromAHSL(1,224,0.76,0.48)` |
| `--radius` | `tokens.radius` | `10.4` (px) | 同 light |
| `--brand` | `tokens.brand` | `HSLColor.fromAHSL(1,221,0.83,0.53)` | 同 light |
| `--brand-2` | `tokens.brand2` | `HSLColor.fromAHSL(1,262,0.83,0.58)` | `HSLColor.fromAHSL(1,262,0.83,0.68)` |
| `--brand-3` | `tokens.brand3` | `HSLColor.fromAHSL(1,188,0.86,0.53)` | 同 light |

### 8.2 主题扩展结构（建议）

```dart
@immutable
class SysMasterTokens extends ThemeExtension<SysMasterTokens> {
  final Color background, foreground, card, primary, secondary, muted;
  final Color mutedForeground, accent, destructive, success, warning, info;
  final Color border, input, ring, brand, brand2, brand3;
  final double radius;
  // light / dark 两个工厂构造
  factory SysMasterTokens.light() => /* 上表 light 取值 */;
  factory SysMasterTokens.dark() => /* 上表 dark 取值 */;
  // lerp / copyWith 标准实现
}
```

### 8.3 使用约定

- 所有组件通过 `Theme.of(context).extension<SysMasterTokens>()` 取色，禁止字面量 `Colors.blue` 等。
- 透明度叠加使用 `color.withOpacity(0.xx)`，对齐原型的 `hsl(var(--x) / .10)`。
- 字号/行高直接复用 Flutter `TextTheme` + 第 3 节令牌；间距复用 `_spacing` 常量（4/8/12/16/20/24/32/48）。
- 动效时长复用 `SysMasterDurations`（150/200/300/400ms），见 `component_library.md` 第 6 节。

---

**版本历史**

| 版本 | 日期 | 内容 | 作者 |
|------|------|------|------|
| 1.0.0 | 2026-07-21 | 初版，基于 prototype.html 令牌 1:1 对齐 | 文档与规范工程师 |
