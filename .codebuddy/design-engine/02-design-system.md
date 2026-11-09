# SysMaster-Pro · Phase 2 设计系统交付：令牌审计 + 视觉方向候选

> 阶段：设计系统（Phase 2）
> 产出人：设计系统专家 彩格调（Cai）
> 日期：2026-09-10
> 权威事实源：`prototype/css/tokens.css`（令牌唯一来源）、`prototype/css/{components,layout,overlays}.css`、`prototype/prototype.html`、`prototype/js/*`、`lib/theme/sysmaster_theme.dart`、`lib/utils/theme_utils.dart`、`docs/design/*`
> 上游输入：`01-requirements.md`（Phase 1 需求摘要，§1.3 调性 / §1.4 品牌上下文 / §2 重点③-A VIS-D1~D7 / 重点③-B VIS-01~07）
> 本文件性质：**给用户拍板用的决策文档**；第三部分选定后即为 Phase 3 的施工依据。
> 方法：所有色值实测复算（WCAG 2.1 相对亮度公式），计算脚本见附录 A；所有改动建议精确到 HSL 三元组与 CSS 变量名。

---

## 第零部分 · 结论速览（拍板人 30 秒版）

| 项 | 结论 |
|----|------|
| **令牌缺口数** | **14 项**（10 个新增键 / 4 项取值修正，另含 2 项纪律断点） |
| **对比度实测** | 三态共测 **58 组**关键组合；**不达标 16 组**（light 10 / dark 6 / contrast 0，其中 3 组为同一 CSS 写法导致） |
| **最严重 3 组** | ① light `warning` 作文本 = **2.14:1** ② light `success` 作文本 = **2.30:1** ③ dark `destructive` 作文本 = **3.13:1** |
| **C4 悬案结论** | **暗色 `muted-foreground` 达标**（7.36~7.58:1），无需修正；**真正的风险在亮色**（`muted-foreground` 4.51:1，仅超线 0.01）→ 已给修正值 |
| **3 个候选** | **A「Fluent 精修」** / **B「Fluent 骨架 × Linear 级精度」** / **C「控制台密度 Ops Console」** |
| **推荐** | **B**（核心理由：产品靶心场景与 Linear/Vercel 同类——数据密集桌面工具；保留 Fluent 外壳满足 VIS-D2；改动面可控且对 Q1~Q5 四个待决问题鲁棒） |
| **公共必修项** | 8 条（见 §3.3），无论选哪个候选都必须做 |

---

## 第一部分 · 令牌体系审计与强化规格

### 1.1 六类令牌现状审计

审计基准：`prototype/css/tokens.css`（176 行，三态 `:root:7-62` / `[data-theme="dark"]:64-89` / `[data-theme="contrast"]:93-119`）。

#### ① 色彩令牌

| 类别 | 现状 token（实读） | 缺口 / 不一致 |
|------|-------------------|---------------|
| 表面 | `--background` `--card` `--mica` `--mica-foreground` `--acrylic` `--acrylic-border` | **缺表面阶梯**：卡片与页面同色阶（light card `#FFFFFF` vs bg `#F8FAFC` 对比仅 **1.047:1**；dark **1.031:1**），无 `surface-1/2/3`。这是 VIS-02「卡片层次偏平」的根因 |
| 文本 | `--foreground` `--card-foreground` `--muted-foreground` `--*-foreground` | **语义色缺「文本变体」**：`--success/--warning/--info/--destructive` 同时被当作填充色与文本色使用，导致 12 组文本组合跌破 AA（详见 §1.2） |
| 品牌 | `--primary` `--brand` `--brand-2` `--brand-3` | `--primary` 与 `--brand` 同值（light 均 `221 83% 53%`），**同一色承担两个语义**（交互主色 / 品牌渐变端） |
| 语义 | `--success` `--warning` `--info` `--destructive`（+`-foreground`） | 见上；另 **contrast 态无对应的 `-text` 令牌**，三态键集合不一致 |
| 边界 | `--border` `--input` `--ring` | **缺 `--border-strong`**：`--border` 在 light 仅 **1.19:1**、dark **1.45:1**，无法承担「组件可识别边界」职责（VIS-02 第二条根因） |
| 覆盖 | `--muted` `--secondary` `--accent` | 三者取值完全相同（light 全 `210 40% 96%`，dark 全 `217 32% 17%`）→ **三义一词**，语义退化 |

#### ② 排版令牌

| 现状 | 缺口 |
|------|------|
| `--font-ui`: `"Segoe UI Variable Display", "Segoe UI", system-ui, -apple-system, "PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC", sans-serif` | — |
| `--font-mono`: `"Cascadia Code", "JetBrains Mono", "Courier New", Consolas, monospace` | — |
| **无任何字号 / 行高 / 字重 CSS 变量**（全部散落在 Tailwind 原子类） | **缺排版阶梯令牌**：`1.25rem / 1.4rem / 1.5rem / 1.05rem` 等值直接硬写在 `layout.css:334-337` 紧凑层，无单一阶梯；`design_system.md:91-96` 的 Display/H2/H3/Body/Caption 与实现的 `text-2xl/3xl/sm/xs` **未建立映射** |
| `--font-ui` 与 `tailwind.config.fontFamily.sans`（`prototype.html:69`，Inter 起头）**首项不一致**：CDN 侧走 Inter，令牌侧走 Segoe UI Variable | **双字体栈冲突**：同一页面 body 与 Tailwind 类可能落到不同字体 |
| 无 `font-variant-numeric: tabular-nums` | **等宽数字纪律缺失**：跨屏数值列（PID / 大小 / 时长）未对齐，数据密集屏专业感受损 |

#### ③ 间距令牌

| 现状 | 缺口 |
|------|------|
| 无间距 CSS 变量；`design_system.md:107-120` 定义 8pt 模数（4/8/12/16/20/24/32/48） | **规格存在但无令牌**，与「令牌零硬编」纪律（`design_system.md:1.2` / `:1.2 令牌管理约定`）自相矛盾 |
| 实测非模数间距：紧凑层 `.card { padding: 0.85rem }`（13.6px，`layout.css:331`）、`.grid { gap: 0.85rem }`（`layout.css:333`）、`.nav-item { padding: .5rem .625rem }`（10px）、`.title-btn { padding: 0 8px }`、`gap: .65rem`（10.4px，`components.css:291,333`）、`padding: .8rem .875rem`（表格单元） | **模数破洞 ≥6 处**；`0.85rem` 是 VIS-03「节奏未模板化」的直接来源 |

#### ④ 圆角令牌

| 现状 | 缺口 |
|------|------|
| `--radius: 0.5rem`（8px）、`--radius-sm: 4px`；组件内用 `calc(var(--radius) - 2px)` = 6px、`calc(var(--radius) - 4px)` = 4px | **文档与实现冲突**：`design_system.md:128` 写 `--radius` = 0.65rem ≈ 10.4px，`tokens.css:38` 实为 0.5rem = 8px；`lib/theme/sysmaster_theme.dart:38` 也写 10.4 → **三处取值，两个值** |
| 硬编码圆角：`.qa-icon-block { border-radius: 7px }`、`.title-bar-icon { border-radius: 5px }`、`.empty-icon { border-radius: 16px }`、`.brand-mark { border-radius: 8px }`、`.score-ring` 内圈 10px、`.optimize-result-icon { border-radius: 10px }` | **6 处脱离圆角令牌** |
| 无 `--radius-lg` | 大卡 / 弹窗无统一档位 |

#### ⑤ 图标令牌

| 现状 | 缺口 |
|------|------|
| Lucide（`unpkg.com/lucide@latest`，**未锁版本**，`prototype.html:13`） | **VIS-04**：版本漂移风险 + 离线不可用 |
| 尺寸散写：`style="width:14px;height:14px"`、`13px`、`15px`、`16px`、`18px`、`.nav-item [data-lucide] { 1.05rem }`（16.8px） | **实测出现 6 种尺寸**，`design_system.md:144` 规范为 14/16/18/24 **四档** → 13px / 15px / 16.8px 全部越档；无 `--icon-*` 令牌 |
| 颜色随文本走 | 合规 |

#### ⑥ 动效令牌

| 现状 | 缺口 |
|------|------|
| 时长散写：`.btn` `150ms/200ms`、`.title-btn` `120ms`、`.nav-item` `120ms`、`.card` `200ms`、`.table tr:hover` `150ms`、`.screen.active > *` `420ms`、`.progress-fill` `500ms`、`.accordion` `300ms`、`.skeleton` `1400ms`、`.live-dot` `1600ms`、overlays `180~250ms` | **实测 10 种时长、5 条曲线**（`ease` / `ease-out` / `linear` / `cubic-bezier(.24,.9,.34,1)` / `cubic-bezier(.22,.61,.36,1)`）；`design_system.md:162-172` 规定 150/200/300-400 + `ease`/`ease-out`，与实现 **不一致** |
| `prefers-reduced-motion` 已落地两处（`layout.css:302-308`、`overlays.css:53-62`）**且规则重复定义** | **重复定义**，后者覆盖前者；无「降级后骨架屏改静态」的显式规则（当前仅时长→0.01ms，shimmer 停在动画首帧，呈"左亮右暗"假加载） |
| 无 `--dur-*` / `--ease-*` 令牌 | **动效不可配置**，Phase 3 无法一键调律 |

#### 审计小结：14 项缺口

| # | 类型 | 缺口 | 影响的 VIS 项 |
|---|------|------|--------------|
| G1 | 新增 | `--surface-0/1/2/3` 表面阶梯 | VIS-02 |
| G2 | 新增 | `--border-strong` | VIS-02 |
| G3 | 新增 | `--primary-text` | 对比度 |
| G4 | 新增 | `--destructive-text` | 对比度 |
| G5 | 新增 | `--success-text` | 对比度 |
| G6 | 新增 | `--warning-text` | 对比度 |
| G7 | 新增 | `--info-text` | 对比度 |
| G8 | 新增 | 动效令牌 `--dur-*` / `--ease-*` | VIS-D7 |
| G9 | 修正 | `--muted-foreground`（light 4.51 → 5.55） | VIS-D6 |
| G10 | 修正 | `--input`（light 1.19 → 3.43；dark 1.45 → 3.70） | VIS-02 |
| G11 | 修正 | `--ring`（dark 2.93 → 5.76） | VIS-D6 |
| G12 | 修正 | `.focus-ring` 由 `hsl(--ring / .45)` 改实色双环 | VIS-D6 / D7 |
| G13 | 纪律 | 双字体栈冲突（令牌 vs Tailwind config） | VIS-D5 |
| G14 | 纪律 | `--radius` 三处两值（8px vs 10.4px）+ 6 处硬编码圆角 | VIS-D5 |

---

### 1.2 对比度实测（WCAG 2.1 AA）

**计算方式**：HSL → sRGB（标准 HSL 公式）→ 相对亮度 `L = 0.2126R + 0.7152G + 0.0722B`（sRGB 线性化，阈 0.03928）→ `CR = (L₁+0.05)/(L₂+0.05)`。
**判定标准**：正文 / 小字 **≥ 4.5:1**；大字（≥18.66px 粗体 或 ≥24px）与非文本 UI（图标、边框、焦点环、进度填充）**≥ 3:1**。
**badge 系列**按实际渲染复算：底色 = `hsl(语义色 / .12)` 与 card 做 alpha 合成后的实色，而非纯 card。

#### A. 亮色态（`:root`）

| # | 组合 | 前景 | 底色 | 实测 | 判定 |
|---|------|------|------|------|------|
| 1 | 正文 foreground / background | `222 47% 11%` #0F1729 | `210 40% 98%` #F8FAFC | **17.09:1** | 通过 |
| 2 | 正文 foreground / card | #0F1729 | #FFFFFF | **17.90:1** | 通过 |
| 3 | muted-foreground / background | `215 16% 47%` #65758B | #F8FAFC | **4.51:1** | **超线 0.01** |
| 4 | muted-foreground / card | #65758B | #FFFFFF | **4.72:1** | 勉强通过 |
| 5 | muted-foreground / 表头（muted .5 合成） | #65758B | #F8FAFC | **4.51:1** | **超线 0.01** |
| 6 | primary-foreground / primary | `210 40% 98%` #F8FAFC | `221 83% 53%` #2463EB | **4.96:1** | 通过（紧） |
| 7 | destructive-foreground / destructive | #F8FAFC | `0 72% 51%` #DC2828 | **4.58:1** | 通过（紧） |
| 8 | secondary-foreground / secondary | #0F1729 | `210 40% 96%` #F1F5F9 | **16.31:1** | 通过 |
| 9 | primary 作文本色 / card | #2463EB | #FFFFFF | **5.20:1** | 通过 |
| 10 | primary 文本 / badge 主色底（.12） | #2463EB | #E5ECFD | **4.39:1** | **不达标** |
| 11 | **success 作文本色 / card** | `142 71% 45%` #21C45D | #FFFFFF | **2.30:1** | **严重不达标** |
| 12 | success 文本 / badge 底（.12） | #21C45D | #E4F8EC | **2.07:1** | **严重不达标** |
| 13 | **warning 作文本色 / card** | `38 92% 50%` #F59F0A | #FFFFFF | **2.14:1** | **严重不达标** |
| 14 | warning 文本 / badge 底（.12） | #F59F0A | #FEF3E2 | **1.95:1** | **严重不达标** |
| 15 | destructive 作文本色 / card | #DC2828 | #FFFFFF | **4.80:1** | 通过 |
| 16 | destructive 文本 / badge 底（.12） | #DC2828 | #FBE5E5 | **3.99:1** | **不达标** |
| 17 | info 作文本色 / card | `217 91% 60%` #3C83F6 | #FFFFFF | **3.63:1** | **不达标** |
| 18 | info 文本 / badge 底（.12） | #3C83F6 | #E8F0FE | **3.17:1** | **不达标** |
| 19 | border / background（非文本） | `214 32% 91%` #E1E7EF | #F8FAFC | **1.19:1** | **不达标** |
| 20 | input / background（非文本） | #E1E7EF | #F8FAFC | **1.19:1** | **不达标** |
| 21 | ring 实色 / background（焦点环） | #2463EB | #F8FAFC | **4.96:1** | 通过 |
| 22 | **ring 按实际 `.45` alpha 渲染 / background** | #98B6F4 | #F8FAFC | **1.94:1** | **不达标** |
| 23 | ring 按 `.45` alpha 渲染 / card | #9CB9F6 | #FFFFFF | **1.97:1** | **不达标** |

**亮色态不达标 10 组**：#10~#14、#16~#20、#22~#23。

#### B. 暗色态（`[data-theme="dark"]`）

| # | 组合 | 前景 | 底色 | 实测 | 判定 |
|---|------|------|------|------|------|
| 24 | 正文 foreground / background | `210 40% 98%` #F8FAFC | `222 47% 6%` #080C16 | **18.62:1** | 通过 |
| 25 | 正文 foreground / card | #F8FAFC | `222 47% 8%` #0B111E | **18.06:1** | 通过 |
| 26 | **muted-foreground / background** | `215 20% 65%` #94A3B8 | #080C16 | **7.58:1** | 通过 · **C4 结论：达标** |
| 27 | muted-foreground / card | #94A3B8 | #0B111E | **7.36:1** | 通过 |
| 28 | muted-foreground / 表头（muted .5） | #94A3B8 | #141C2C | **6.61:1** | 通过 |
| 29 | muted-foreground / muted 实底 | #94A3B8 | `217 32% 17%` #1D2839 | **5.76:1** | 通过 |
| 30 | primary-foreground / primary | `222 47% 11%` #0F1729 | `217 91% 60%` #3C83F6 | **4.93:1** | 通过（紧） |
| 31 | destructive-foreground / destructive | #F8FAFC | `0 62% 45%` #BA2C2C | **5.77:1** | 通过 |
| 32 | primary 作文本色 / card | #3C83F6 | #0B111E | **5.21:1** | 通过 |
| 33 | primary 文本 / badge 底（.12） | #3C83F6 | #111E38 | **4.56:1** | 通过（紧） |
| 34 | success 作文本色 / card | #21C45D | #0B111E | **8.23:1** | 通过 |
| 35 | warning 作文本色 / card | #F59F0A | #0B111E | **8.85:1** | 通过 |
| 36 | info 作文本色 / card | #3C83F6 | #0B111E | **5.21:1** | 通过 |
| 37 | **destructive 作文本色 / card** | #BA2C2C | #0B111E | **3.13:1** | **不达标** |
| 38 | destructive 文本 / badge 底（.12） | #BA2C2C | #201420 | **2.95:1** | **不达标** |
| 39 | border / background（非文本） | `217 32% 20%` #232F43 | #080C16 | **1.45:1** | **不达标** |
| 40 | border / card（非文本） | #232F43 | #0B111E | **1.41:1** | **不达标** |
| 41 | **ring / background（焦点环）** | `224 76% 48%` #1D4FD7 | #080C16 | **2.93:1** | **不达标** |
| 42 | ring / card（焦点环） | #1D4FD7 | #0B111E | **2.84:1** | **不达标** |
| 43 | ring 按 `.45` alpha 渲染 / background | #1C3473 | #080C16 | **1.65:1** | **不达标** |

**暗色态不达标 6 组**：#37~#43（其中 #43 与 #22/#57 同源，皆为 alpha 写法导致）。

> **C4 结案**（`prototype_audit.md:97` 自标注「暗色 muted-foreground 待复核 AA」）：实测 **7.36~7.58:1，达标，无需修正**。真正的风险在**亮色**（4.51:1，余量 0.01）。

#### C. 高对比态（`[data-theme="contrast"]`）

| # | 组合 | 实测 | 判定 |
|---|------|------|------|
| 44 | 正文 foreground / background | 21.00:1 | 通过 |
| 45 | muted-foreground / background | 21.00:1 | 通过 |
| 46 | muted-foreground / muted | 16.56:1 | 通过 |
| 47 | primary-foreground / primary | 5.08:1 | 通过 |
| 48 | destructive-foreground / destructive | 5.25:1 | 通过 |
| 49 | secondary-foreground / secondary | 21.00:1 | 通过 |
| 50 | success 作文本色 / card | 15.30:1 | 通过 |
| 51 | warning 作文本色 / card | 19.56:1 | 通过 |
| 52 | info 作文本色 / card | 5.08:1 | 通过 |
| 53 | destructive 作文本色 / card | 5.25:1 | 通过 |
| 54 | primary 作文本色 / card | 5.08:1 | 通过 |
| 55 | border / background（非文本） | 21.00:1 | 通过 |
| 56 | ring 实色 / background | 5.08:1 | 通过 |
| 57 | ring 按 `.45` alpha 渲染 / background | **1.77:1** | **不达标** |
| 58 | success 文本 / badge 底（.12） | 12.84:1 | 通过 |

**高对比态**：令牌层零问题，唯一失败项 #57 来自 `.focus-ring` 的 alpha 写法（与 #22 / #43 同源）。

#### D. 修正后复算（三态全部达标）

| 组合 | 修正前 | 修正值（HSL） | 修正后 | 变化 |
|------|--------|--------------|--------|------|
| light `--muted-foreground` / background | 4.51:1 | `215 25% 42%` | **5.55:1** | +1.04 |
| light `--muted-foreground` / 表头 | 4.51:1 | `215 25% 42%` | **5.55:1** | +1.04 |
| light `--muted-foreground` / muted 实底 | ≈4.3:1 | `215 25% 42%` | **5.30:1** | — |
| light `--primary-text` / badge 主色底 | 4.39:1 | `221 83% 47%` | **5.37:1** | +0.98 |
| light `--primary-text` / card | 5.20:1 | `221 83% 47%` | **6.35:1** | +1.15 |
| light `--success-text` / card | 2.30:1 | `142 71% 28%` | **5.41:1** | **+3.11** |
| light `--success-text` / badge 底 | 2.07:1 | `142 71% 28%` | **4.88:1** | **+2.81** |
| light `--warning-text` / card | 2.14:1 | `38 92% 30%` | **5.40:1** | **+3.26** |
| light `--warning-text` / badge 底 | 1.95:1 | `38 92% 30%` | **4.93:1** | **+2.98** |
| light `--info-text` / card | 3.63:1 | `217 91% 48%` | **5.40:1** | +1.77 |
| light `--info-text` / badge 底 | 3.17:1 | `217 91% 48%` | **4.71:1** | +1.54 |
| light `--destructive-text` / card | 4.80:1 | `0 72% 46%` | **5.61:1** | +0.81 |
| light `--destructive-text` / badge 底 | 3.99:1 | `0 72% 46%` | **4.67:1** | +0.68 |
| light `--border-strong` / background | 1.19:1 | `214 22% 55%` | **3.43:1** | +2.24 |
| light `--border-strong` / card | — | `214 22% 55%` | **3.59:1** | — |
| light `--input` / background | 1.19:1 | `214 22% 55%` | **3.43:1** | +2.24 |
| dark `--destructive-text` / card | 3.13:1 | `0 72% 62%` | **5.26:1** | **+2.13** |
| dark `--destructive-text` / badge 底 | 2.95:1 | `0 72% 62%` | **4.95:1** | **+2.00** |
| dark `--border-strong` / card | 1.41:1 | `217 22% 45%` | **3.59:1** | +2.18 |
| dark `--input` / card | 1.41:1 | `217 22% 45%` | **3.59:1** | +2.18 |
| dark `--ring` / background | 2.93:1 | `217 91% 62%` | **5.76:1** | +2.83 |
| dark `--ring` / card | 2.84:1 | `217 91% 62%` | **5.59:1** | +2.75 |
| dark `--primary-text` / card | 5.21:1 | `217 91% 62%` | **5.59:1** | +0.38 |
| dark `--success-text` / card | 8.23:1 | `142 71% 50%` | **10.18:1** | +1.95 |
| dark `--warning-text` / card | 8.85:1 | `38 92% 56%` | **9.66:1** | +0.81 |
| dark `--info-text` / card | 5.21:1 | `217 91% 62%` | **5.59:1** | +0.38 |
| `.focus-ring` 实色双环 / background | 1.94 / 1.65 / 1.77 | 见 §1.3-C | **4.96 / 5.76 / 5.08:1** | 三态全部达标 |

> **豁免声明（不修正项）**
> 1. `--border`（light 1.19:1 / dark 1.45:1）作为**纯装饰性分隔线**保留低对比值 —— WCAG 1.4.11 不适用于纯装饰元素。凡承担「组件可识别边界」职责处（输入框轮廓、卡片轮廓、表格外框）一律改用 `--border-strong`。
> 2. 进度条填充（`--primary` / `--warning` / `--destructive` 作 fill）在亮色下对白底不足 3:1，但**每个进度条旁恒有数值文本标签**（如 `45%`），符合 WCAG「信息可通过文本获得」的替代条款，予以豁免；不作为候选差异点。

---

### 1.3 强化后的完整令牌规格

#### A. 三态 × 全令牌 HSL 通道值（可直接替换进 `tokens.css`）

格式为 `H S% L%`（空格分隔、无 `hsl()` 包裹），消费方式保持 `hsl(var(--x))`。**「新」= 新增，「改」= 取值修正，「保」= 保持现状。**

##### A-1 `:root`（亮色）

```css
:root {
  /* ── 表面阶梯（新） ── */
  --surface-0: 210 40% 98%;   /* 新 = 页面底（= background） */
  --surface-1: 0 0% 100%;     /* 新 = 主卡片 */
  --surface-2: 210 40% 96.5%; /* 新 = 卡片内嵌套面板 / 工具栏 / 表头底 #F3F6FA */
  --surface-3: 210 40% 94%;   /* 新 = 行 hover / 深嵌槽 #EFF3F9 */

  --background: 210 40% 98%;        /* 保 */
  --foreground: 222 47% 11%;        /* 保 */

  --card: 0 0% 100%;                /* 保 */
  --card-foreground: 222 47% 11%;   /* 保 */

  --primary: 221 83% 53%;           /* 保（填充：主按钮 / 进度 / 选中底） */
  --primary-text: 221 83% 47%;      /* 新（文本：text-primary / Badge 主色 / demo-tag） */
  --primary-foreground: 210 40% 98%;/* 保 */

  --secondary: 210 40% 96%;         /* 保（次级按钮底） */
  --secondary-foreground: 222 47% 11%; /* 保 */

  --muted: 210 40% 96%;             /* 保（弱化区块 / 骨架 / 进度槽） */
  --muted-foreground: 215 25% 42%;  /* 改：215 16% 47% → 4.51→5.55:1 */

  --accent: 210 40% 96%;            /* 保（hover 底） */
  --accent-foreground: 222 47% 11%; /* 保 */

  --destructive: 0 72% 51%;              /* 保（填充） */
  --destructive-text: 0 72% 46%;         /* 新（文本：错误日志级别 / 危险 Badge） */
  --destructive-foreground: 210 40% 98%; /* 保 */

  --success: 142 71% 45%;           /* 保（填充） */
  --success-text: 142 71% 28%;      /* 新（文本） */
  --warning: 38 92% 50%;            /* 保（填充） */
  --warning-text: 38 92% 30%;       /* 新（文本） */
  --info: 217 91% 60%;              /* 保（填充） */
  --info-text: 217 91% 48%;         /* 新（文本） */

  --border: 214 32% 91%;            /* 保（装饰性分隔线，豁免 3:1） */
  --border-strong: 214 22% 55%;     /* 新（组件可识别边界，3.43:1） */
  --input: 214 22% 55%;             /* 改：214 32% 91% → 1.19→3.43:1 */
  --ring: 221 83% 53%;              /* 保（4.96:1） */

  --brand: 221 83% 53%;             /* 保 */
  --brand-2: 262 83% 58%;           /* 保 */
  --brand-3: 188 86% 53%;           /* 保 */

  --mica: 220 23% 96%;              /* 保 */
  --mica-foreground: 222 47% 11%;   /* 保 */
  --acrylic: 220 30% 98% / 0.7;     /* 保（格式例外：含 alpha，沿用） */
  --acrylic-border: 220 20% 80% / 0.5; /* 保 */

  --radius: 0.5rem;   /* 保。纪律：以 tokens.css 为准 → design_system.md:128 与 sysmaster_theme.dart:38 的 0.65rem/10.4 一律改为 8 */
  --radius-sm: 4px;   /* 保 */

  /* ── 阴影（新） ── */
  --shadow-1: 0 1px 2px hsl(222 47% 11% / .04), 0 1px 3px hsl(222 47% 11% / .06);
  --shadow-2: 0 4px 12px -4px hsl(222 47% 11% / .10);
  --shadow-3: 0 16px 40px -12px hsl(222 47% 11% / .22);

  /* ── 动效（新） ── */
  --dur-instant: 100ms;
  --dur-fast: 120ms;
  --dur-base: 160ms;
  --dur-enter: 240ms;
  --dur-overlay: 200ms;
  --dur-progress: 400ms;
  --dur-loop-skeleton: 1400ms;
  --ease-standard: cubic-bezier(.2, 0, 0, 1);       /* Fluent 标准曲线 */
  --ease-decelerate: cubic-bezier(.22, .61, .36, 1);/* 入场 */
  --ease-pulse: cubic-bezier(.24, .9, .34, 1);      /* 脉冲环 */

  /* ── 排版（新） ── */
  --text-display: 28px; --leading-display: 34px;
  --text-h1: 20px;      --leading-h1: 26px;
  --text-h2: 16px;      --leading-h2: 22px;
  --text-h3: 14px;      --leading-h3: 20px;
  --text-body: 14px;    --leading-body: 21px;
  --text-caption: 12px; --leading-caption: 17px;
  --text-micro: 11px;   --leading-micro: 16px;
  --weight-regular: 400; --weight-medium: 500; --weight-semibold: 600; --weight-bold: 700;

  /* ── 图标（新） ── */
  --icon-sm: 14px; --icon-md: 16px; --icon-lg: 18px; --icon-xl: 24px;

  /* ── 间距（新，8pt 模数） ── */
  --space-1: 4px; --space-2: 8px; --space-3: 12px; --space-4: 16px;
  --space-5: 20px; --space-6: 24px; --space-8: 32px; --space-12: 48px;
}
```

##### A-2 `[data-theme="dark"]`

```css
[data-theme="dark"] {
  --surface-0: 222 47% 6%;    /* 新 = 页面底 */
  --surface-1: 222 47% 8%;    /* 新 = 主卡片 */
  --surface-2: 217 32% 13%;   /* 新 = 嵌套面板 / 工具栏 #171F2C */
  --surface-3: 217 32% 17%;   /* 新 = 行 hover / 槽 #1D2839 */

  --background: 222 47% 6%;         /* 保 */
  --foreground: 210 40% 98%;        /* 保 */
  --card: 222 47% 8%;               /* 保 */
  --card-foreground: 210 40% 98%;   /* 保 */

  --primary: 217 91% 60%;           /* 保 */
  --primary-text: 217 91% 62%;      /* 新 */
  --primary-foreground: 222 47% 11%;/* 保 */

  --secondary: 217 32% 17%;            /* 保 */
  --secondary-foreground: 210 40% 98%; /* 保 */

  --muted: 217 32% 17%;             /* 保 */
  --muted-foreground: 215 20% 65%;  /* 保（实测 7.36~7.58:1，C4 结案达标） */

  --accent: 217 32% 17%;            /* 保 */
  --accent-foreground: 210 40% 98%; /* 保 */

  --destructive: 0 62% 45%;              /* 保（填充；白字 5.77:1） */
  --destructive-text: 0 72% 62%;         /* 新（文本 5.26:1） */
  --destructive-foreground: 210 40% 98%; /* 保 */

  --success: 142 71% 45%;           /* 保 */
  --success-text: 142 71% 50%;      /* 新（10.18:1，留余量） */
  --warning: 38 92% 50%;            /* 保 */
  --warning-text: 38 92% 56%;       /* 新（9.66:1） */
  --info: 217 91% 60%;              /* 保 */
  --info-text: 217 91% 62%;         /* 新（5.59:1） */

  --border: 217 32% 20%;            /* 保（装饰性，豁免） */
  --border-strong: 217 22% 45%;     /* 新（3.59:1） */
  --input: 217 22% 45%;             /* 改：217 32% 20% → 1.45→3.59:1 */
  --ring: 217 91% 62%;              /* 改：224 76% 48% → 2.93→5.76:1 */

  --mica: 222 47% 8%;               /* 保 */
  --mica-foreground: 210 40% 98%;   /* 保 */
  --acrylic: 222 47% 11% / 0.7;     /* 保 */
  --acrylic-border: 217 32% 30% / 0.6; /* 保 */

  /* 阴影：暗色下用纯黑、更高不透明度 */
  --shadow-1: 0 1px 2px hsl(0 0% 0% / .40);
  --shadow-2: 0 4px 12px -4px hsl(0 0% 0% / .50);
  --shadow-3: 0 16px 40px -12px hsl(0 0% 0% / .60);
}
```

> 动效 / 排版 / 图标 / 间距令牌组在暗色态**不覆盖**（无主题差异，仅 `:root` 声明一次）。

##### A-3 `[data-theme="contrast"]`

令牌层**保持现状**（实测 14 组全达标），仅补齐表面阶梯与文本变体别名，使三态**键集合一致**（Phase 3 才可写「一套组件代码跑三态」）：

```css
[data-theme="contrast"] {
  /* 现有令牌全部保持不动（tokens.css:93-119） */

  /* 追加：键集合对齐 */
  --surface-0: 0 0% 0%;      /* 新 = background */
  --surface-1: 0 0% 0%;      /* 新 = card */
  --surface-2: 0 0% 8%;      /* 新 */
  --surface-3: 0 0% 12%;     /* 新 = muted */

  --primary-text: 212 100% 50%;     /* 新 = primary */
  --destructive-text: 0 100% 50%;   /* 新 = destructive */
  --success-text: 120 100% 50%;     /* 新 = success */
  --warning-text: 60 100% 50%;      /* 新 = warning */
  --info-text: 212 100% 50%;        /* 新 = info */

  --border-strong: 0 0% 100%;       /* 新 = border（21:1） */
  --radius: 0.5rem;                 /* 保 */
}
```

#### B. 三态 × 全令牌速查表

| Token | light（`:root`） | dark | contrast | 状态 |
|-------|-----------------|------|----------|------|
| `--surface-0` | `210 40% 98%` | `222 47% 6%` | `0 0% 0%` | **新** |
| `--surface-1` | `0 0% 100%` | `222 47% 8%` | `0 0% 0%` | **新** |
| `--surface-2` | `210 40% 96.5%` | `217 32% 13%` | `0 0% 8%` | **新** |
| `--surface-3` | `210 40% 94%` | `217 32% 17%` | `0 0% 12%` | **新** |
| `--background` | `210 40% 98%` | `222 47% 6%` | `0 0% 0%` | 保 |
| `--foreground` | `222 47% 11%` | `210 40% 98%` | `0 0% 100%` | 保 |
| `--card` | `0 0% 100%` | `222 47% 8%` | `0 0% 0%` | 保 |
| `--card-foreground` | `222 47% 11%` | `210 40% 98%` | `0 0% 100%` | 保 |
| `--primary` | `221 83% 53%` | `217 91% 60%` | `212 100% 50%` | 保 |
| `--primary-text` | `221 83% 47%` | `217 91% 62%` | `212 100% 50%` | **新** |
| `--primary-foreground` | `210 40% 98%` | `222 47% 11%` | `0 0% 0%` | 保 |
| `--secondary` | `210 40% 96%` | `217 32% 17%` | `0 0% 100%` | 保 |
| `--secondary-foreground` | `222 47% 11%` | `210 40% 98%` | `0 0% 0%` | 保 |
| `--muted` | `210 40% 96%` | `217 32% 17%` | `0 0% 12%` | 保 |
| `--muted-foreground` | **`215 25% 42%`** | `215 20% 65%` | `0 0% 100%` | **改** |
| `--accent` | `210 40% 96%` | `217 32% 17%` | `0 0% 100%` | 保 |
| `--accent-foreground` | `222 47% 11%` | `210 40% 98%` | `0 0% 0%` | 保 |
| `--destructive` | `0 72% 51%` | `0 62% 45%` | `0 100% 50%` | 保 |
| `--destructive-text` | `0 72% 46%` | `0 72% 62%` | `0 100% 50%` | **新** |
| `--destructive-foreground` | `210 40% 98%` | `210 40% 98%` | `0 0% 0%` | 保 |
| `--success` | `142 71% 45%` | `142 71% 45%` | `120 100% 50%` | 保 |
| `--success-text` | `142 71% 28%` | `142 71% 50%` | `120 100% 50%` | **新** |
| `--warning` | `38 92% 50%` | `38 92% 50%` | `60 100% 50%` | 保 |
| `--warning-text` | `38 92% 30%` | `38 92% 56%` | `60 100% 50%` | **新** |
| `--info` | `217 91% 60%` | `217 91% 60%` | `212 100% 50%` | 保 |
| `--info-text` | `217 91% 48%` | `217 91% 62%` | `212 100% 50%` | **新** |
| `--border` | `214 32% 91%` | `217 32% 20%` | `0 0% 100%` | 保 |
| `--border-strong` | `214 22% 55%` | `217 22% 45%` | `0 0% 100%` | **新** |
| `--input` | **`214 22% 55%`** | **`217 22% 45%`** | `0 0% 100%` | **改** |
| `--ring` | `221 83% 53%` | **`217 91% 62%`** | `212 100% 50%` | **改** |
| `--brand` / `--brand-2` / `--brand-3` | `221 83% 53%` / `262 83% 58%` / `188 86% 53%` | 同左 | 同左 | 保 |
| `--mica` / `--mica-foreground` | `220 23% 96%` / `222 47% 11%` | `222 47% 8%` / `210 40% 98%` | `0 0% 0%` / `0 0% 100%` | 保 |
| `--acrylic` / `--acrylic-border` | `220 30% 98% / .7` / `220 20% 80% / .5` | `222 47% 11% / .7` / `217 32% 30% / .6` | `0 0% 0% / .95` / `0 0% 100% / .9` | 保 |
| `--radius` / `--radius-sm` | `0.5rem` / `4px` | 同左 | 同左 | 保（纪律修正：口径统一为 8px） |

**令牌命名兼容性声明**：本表**未对任何既有令牌改名**。新增为 10 个键（`--surface-0..3`、`--primary-text`、`--success/--warning/--info/--destructive-text`、`--border-strong`）+ 阴影 3 个 + 动效 10 个 + 排版 15 个 + 图标 4 个 + 间距 8 个，全部为**纯增量**：原型侧旧代码不改也能跑（未消费即无影响）。4 项取值修正（light `--muted-foreground` / light+dark `--input` / dark `--ring`）为同键换值。**零改名 = Flutter 侧零破坏。**

#### C. 焦点环规格（三态通用；CSS 改动，非令牌改动）

现状 `tokens.css:164`：
```css
.focus-ring:focus-visible { outline: none; box-shadow: 0 0 0 3px hsl(var(--ring) / .45); }
```
问题：`/ .45` 使实际渲染色退化 —— light **1.94:1** / dark **1.65:1** / contrast **1.77:1**，**三态全部不达标**。

修正为**实色双环**（内环用 surface 色打底，保证在任何底色与任何组件填充上都可辨）：
```css
.focus-ring:focus-visible,
:focus-visible {
  outline: none;
  box-shadow: 0 0 0 2px hsl(var(--surface-1)),   /* 隔离环：把焦点环从组件自身底色上"抬"出来 */
              0 0 0 4px hsl(var(--ring));         /* 焦点环：实色 → 4.96 / 5.76 / 5.08 : 1 */
  border-radius: inherit;
}
@media (forced-colors: active) {                   /* Windows 强制高对比模式 */
  .focus-ring:focus-visible, :focus-visible {
    outline: 2px solid CanvasText; outline-offset: 2px; box-shadow: none;
  }
}
```

#### D. 排版阶梯（统一 `design_system.md:91-96` 与实现）

| 档位 | 字号 | 行高 | 字重 | 用途 | 实现（Tailwind class） | 令牌 |
|------|------|------|------|------|----------------------|------|
| **Display** | 28px | 34px | 700 | 清理完成大数值、空状态主数字 | `text-[28px] leading-[34px] font-bold` | `--text-display` |
| **H1 页标题** | 20px | 26px | 700 | **所有屏 `<h1>`（统一，取消 `md:text-3xl` 响应式放大）** | `text-xl font-bold tracking-tight` | `--text-h1` |
| **H2 区块标题** | 16px | 22px | 600 | 大区块 / 分组标题 | `text-base font-semibold` | `--text-h2` |
| **H3 卡片标题** | 14px | 20px | 600 | 卡片头、工具栏、Tab | `text-sm font-semibold` | `--text-h3` |
| **Body 正文** | 14px | 21px | 400 | 正文、按钮、表格内容、表单 | `text-sm` | `--text-body` |
| **Caption** | 12px | 17px | 500 | 元信息、时间戳、表头、辅助说明 | `text-xs` | `--text-caption` |
| **Micro** | 11px | 16px | 600 | **仅**大写标签、Badge、演示数据 chip | `text-[11px] font-semibold uppercase tracking-[.06em]` | `--text-micro` |
| **Mono** | 12–13px | 1.55 | 500 | PID / 路径 / 大小 / 网络四元组；**必须加 `font-variant-numeric: tabular-nums`** | `font-mono tabular-nums text-[12px]` | — |

**纪律**：① 正文最小 14px，Caption 最小 12px，11px 仅留给 Micro（`design_system.md:99` 原写「Caption 不低于 11px」→ **收紧为 12px**）；② **数字一律 tabular-nums**；③ 取消 `md:text-3xl`（当前 H1 在 768px 从 20px 跳到 30px，是各屏「重心漂移」的隐性来源之一）。

#### E. 间距刻度（令牌化，8pt 模数）

| 令牌 | px | 用途（强制） |
|------|----|-------------|
| `--space-1` | 4 | 图标↔文字、Badge 内距 |
| `--space-2` | 8 | 控件内距、列表项垂直间隙 |
| `--space-3` | 12 | 卡片内小组间距、`label→input`、紧凑态卡片内距 |
| `--space-4` | 16 | **栅格 gap（标准）**、紧凑态区块间距 |
| `--space-5` | 20 | **卡片内距（标准）**、段落间距 |
| `--space-6` | 24 | **区块间距（标准）**、页面内距（≤1280） |
| `--space-8` | 32 | 页面内距（>1280）、大区块间距 |
| `--space-12` | 48 | 页首 / 页尾留白 |

**破洞清理清单**（全部替换为上方刻度）：`0.85rem`（`layout.css:331,333` → `--space-3`）、`.nav-item { padding: .5rem .625rem }`（10px → `--space-2`）、`gap: .65rem`（`components.css:291,333` → `--space-2`）、`padding: .8rem .875rem`（表格单元 → `8px 12px`）、`.btn { padding: 0 .875rem }`（→ `--space-3`）。**规则：非 4 的倍数一律整改。**

#### F. 圆角层级

| 令牌 | 值 | 计算 | 用途 |
|------|----|------|------|
| `--radius-sm` | 4px | 固定 | 内部小元素、色条端、`.nav-item` |
| `--radius-md` | 6px | `calc(var(--radius) - 2px)` | 输入框、`.btn-sm`、行内 chips |
| `--radius` | **8px** | 基准 | 按钮、卡片、Dialog、Popover |
| `--radius-lg` | 12px | `calc(var(--radius) + 4px)` | 大卡、首屏健康卡、空状态图标块 |

**硬编码圆角清理**：`.qa-icon-block:7px` → `--radius-md`；`.title-bar-icon:5px` → `--radius-md`；`.empty-icon:16px` → `--radius-lg`；`.brand-mark:8px` → `--radius-md`；`.score-ring` 内圈 10px → `--radius`；`.optimize-result-icon:10px` → `--radius`。
**口径修正**：`design_system.md:128/130` 的 `--radius` = 0.65rem ≈ 10.4px 与 `sysmaster_theme.dart:38 radius = 10.4` **一律改为 8.0**（以 `tokens.css:38` 为唯一真值）。

#### G. 动效规格

| 场景 | 时长令牌 | 曲线令牌 | 触发 / 说明 |
|------|---------|---------|-------------|
| 按压反馈 | `--dur-instant` 100ms | `--ease-standard` | `transform: scale(.98)`（现状 150ms → 收到 100ms） |
| hover 底色 | `--dur-fast` 120ms | `--ease-standard` | 按钮 / 导航项 / 表格行（现状 120~150ms 混用 → 统一 120ms） |
| 状态过渡（颜色 / 边框 / 阴影） | `--dur-base` 160ms | `--ease-standard` | focus、开关、Tab 态切换（现状 200ms → 160ms） |
| 屏幕 / 区块入场 | `--dur-enter` 240ms | `--ease-decelerate` | 错峰 **40ms/档**（现状 55ms 档 + 420ms 总长 → 收紧） |
| 浮层（Modal / Cmdk / Dropdown） | `--dur-overlay` 200ms | `--ease-decelerate` | 入场 `translateY(6px)+opacity`；遮罩同步 150ms |
| 进度条填充 | `--dur-progress` 400ms | `linear` | 确定型；不定型 1200ms 循环 |
| 优化流程步骤切换 | `--dur-base` 160ms | `--ease-standard` | 步骤 active/done 色变（`components.css:295-305` 现 200ms） |
| 骨架屏 shimmer | `--dur-loop-skeleton` 1400ms | `ease-in-out` | 循环；亮度差 ≤ 8% |
| 实时脉冲点 | 1600ms | `--ease-pulse` | 仅用于 `live-dot`（真实流式指标） |
| Toast 入场 / 停留 / 退场 | 200ms / **4000ms** / 150ms | `--ease-decelerate` | 成功型自动退场；**失败型常驻直到手动关闭** |
| Tooltip | 120ms（延迟 400ms 显示） | `--ease-standard` | — |

**`prefers-reduced-motion` 降级（修正现有规则）**：
```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: .01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: .01ms !important;
    scroll-behavior: auto !important;
  }
  /* 新增：骨架屏改静态中灰，避免停在 shimmer 首帧（左亮右暗）造成"假加载"错觉 */
  .skeleton { animation: none !important; background: hsl(var(--muted)); }
  .chart-loading::after { display: none; }
  .live-dot::after { display: none; }        /* 保留实心点，去掉扩散环 */
  .screen.active > * { animation: none !important; opacity: 1 !important; transform: none !important; }
}
```
同时**删除 `overlays.css:53-62` 的重复降级块**（当前与 `layout.css:303-308` 重复定义，后者覆盖前者）。

#### H. 组件级令牌应用基线（供 Phase 3 直取）

| 组件 | 令牌应用 |
|------|---------|
| `.card` | `background: hsl(var(--surface-1))`；`border: 1px solid hsl(var(--border-strong) / .55)`；`border-radius: var(--radius)`；`padding: var(--space-5)`；`box-shadow: var(--shadow-1)` |
| `.card:hover` | `box-shadow: var(--shadow-2)`；`transform: translateY(-1px)`（现状 -2px → 收紧，减少抖动感） |
| 表格行 hover | `background: hsl(var(--surface-3))`（替代 `accent/.5`，语义更准） |
| `.badge-*` | `background: hsl(var(--X) / .12)`（**用填充色**）；`color: hsl(var(--X-text))`（**用文本色**）；`border-color: hsl(var(--X) / .28)` |
| `.btn-primary` | `background: hsl(var(--primary))`；`color: hsl(var(--primary-foreground))`；**删除** `box-shadow` 内高光（`components.css:20` 的 inset 白高光在暗色下发灰） |
| `.input` | `border: 1px solid hsl(var(--input))`；focus → `border-color: hsl(var(--ring))` + 实色双环 |
| `.section-bar`（4×16px 品牌竖条） | 保留；颜色改 `hsl(var(--primary-text))`，保证浅底可见 |
| `.nav-item.active` | 左 3px 指示条 + `hsl(var(--primary) / .12)` 底 + 文字 `hsl(var(--primary-text))` |

---

### 1.4 Flutter 映射说明

现状：`lib/theme/sysmaster_theme.dart` 用 `SysMasterTokens`（静态常量）+ `ExtraTokens`（`ThemeExtension`）+ `SysMasterTheme._light/_dark` 两张 `Map<String, List<double>>`；`lib/utils/theme_utils.dart:5` 的 `enum AppThemeMode { light, dark, system }` 仅三值。

#### ① 必须新增的语义槽（`ExtraTokens`）

| 新增字段 | 类型 | 来源 token | 是否必须 |
|---------|------|-----------|---------|
| `primaryText` | `Color` | `--primary-text` | **必须**（否则 Badge / `text-primary` 在浅底不可读） |
| `destructiveText` | `Color` | `--destructive-text` | **必须**（暗色错误日志当前 3.13:1） |
| `successText` | `Color` | `--success-text` | **必须** |
| `warningText` | `Color` | `--warning-text` | **必须** |
| `infoText` | `Color` | `--info-text` | **必须** |
| `borderStrong` | `Color` | `--border-strong` | **必须**（否则 Flutter 输入框轮廓同样只有 1.2:1） |
| `surface1` / `surface2` / `surface3` | `Color` | `--surface-1/2/3` | 建议（支撑 VIS-02 表面阶梯；也可由 `ColorScheme.surfaceContainer*` 承接，见 ③） |
| `shadow1` / `shadow2` / `shadow3` | `List<BoxShadow>` | `--shadow-1/2/3` | 建议 |
| `overlay` | `Color` | 遮罩色 | 可选（当前硬编码 `rgba(15,23,42,.45)` 共 3 处） |

> **命名纪律**：`ExtraTokens` 的既有字段（`success/warning/info/border/input/ring/muted/mutedForeground/card/cardForeground/brand/brand2/brand3/radius`）**一律不改名**。新增 `-Text` 后缀字段与 CSS 侧 `--*-text` 一一对应；`copyWith` / `lerp` 需同步补齐（`sysmaster_theme.dart:114-170`）。

#### ② 取值变更（同键换值，仅改数字）

| 字段 | light 现值 | light 新值 | dark 现值 | dark 新值 |
|------|-----------|-----------|----------|----------|
| `mutedForeground` | `[215, 16, 47]` | `[215, 25, 42]` | `[215, 20, 65]` | 不变 |
| `input` | `[214, 32, 91]` | `[214, 22, 55]` | `[217, 32, 20]` | `[217, 22, 45]` |
| `ring` | `[221, 83, 53]` | 不变 | `[224, 76, 48]` | `[217, 91, 62]` |

#### ③ `ColorScheme` 映射调整（`sysmaster_theme.dart:230-250`）

| Material 槽 | 现状来源 | 建议来源 | 理由 |
|-------------|---------|---------|------|
| `outline` | `border` | **`borderStrong`** | Material 用 `outline` 画输入框 / 分区分界，必须 ≥ 3:1 |
| `outlineVariant` | `input` | `border` | 装饰性分隔线 |
| `surface` | `card` | `surface1` | 语义对齐（card = 一级表面） |
| `surfaceContainerHighest` | `muted` | `surface3` | 行 hover / 深嵌槽 |
| `surfaceContainerHigh` | — | **`surface2`** | 曾缺失，导致嵌套面板无层级 |
| `surfaceContainerLow` | — | **`surface0`** | 页面底 |
| `tertiary` / `onTertiary` | `info` / `info` | `info` / 黑白文本色 | 现状 `onTertiary = info` 会造成"彩色字压彩色底"，需修正 |
| `onSurfaceVariant` | `mutedForeground` | 不变（新值） | — |
| `errorContainer` / `onErrorContainer` | — | `destructive` 与 `.12` 合成底 / `destructiveText` | 补齐错误容器语义槽 |

#### ④ 高对比主题（补 ALIGN-06 / E2 / E3）

```dart
// sysmaster_theme.dart 新增第三张表 + 工厂（表内容见 §1.3-A-3）
static const Map<String, List<double>> _contrast = { /* ... */ };

static ThemeData get contrastTheme => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,   // 高对比底色为纯黑 → 以 dark 为基底最省改动
  colorScheme: _scheme(true, _contrast),
  scaffoldBackgroundColor: _of(_contrast, 'background'),
  extensions: [_extra(_contrast)],
);
```
```dart
// theme_utils.dart
enum AppThemeMode { light, dark, contrast, system }   // 现状仅 light/dark/system
// getThemeData 增加 contrast 分支
```
**口径建议**：以原型的 `light / dark / contrast` 为**唯三主题态**；`system` 保留为第四个枚举值，但语义降级为「跟随系统在 light/dark 间切换，不进入 contrast」——即 **三态是产品能力，`system` 是选择方式**，两者不再互斥。这样可消解 Phase 1 ALIGN-06 的口径冲突，且不删任何既有能力。

#### ⑤ 组件库同步（`lib/widgets/sysmaster_widgets.dart`）

| 组件 | 需要的改动 |
|------|-----------|
| `SysBadge` | 文字色从 `extra.success` 改 `extra.successText`（warning / info / destructive / primary 同理） |
| `SysButton`（primary / destructive） | 保持用 `primary` / `destructive` 作底；移除内高光阴影 |
| `SysCard` | 新增 `elevation` 参数（flat / raised / floating），映射 `surface1/2/3` + `shadow1/2/3`；`side` 用 `borderStrong` |
| `SysMetricCard` | 进度填充用填充色；数值文字用 `extra.foreground` + `FontFeature.tabularFigures()` |
| `SysSkeleton` | 增加 `disableAnimations` 分支（读 `MediaQuery.disableAnimations`） |
| `SysConfirmDialog` | 焦点默认落在「取消」（原型已达成，Flutter 需补齐到 C 盘清理与一键优化） |

---

## 第二部分 · 3 个视觉方向候选

> 三个候选**均可套用 §1.3 的强化令牌**（公共必修项）。差异集中在 **表面策略 / 排版主导字体 / 几何锐度 / 品牌表达 / 密度默认值** 五个轴上，互不雷同。
> 设计基因来源（映射本专家知识库 71 套系统）：**A** → Default (Neutral Modern) + 微软 Fluent 2 精神；**B** → Linear（主）+ Vercel、PostHog（辅）；**C** → Warp / Raycast / Tech Utility（辅：ClickHouse、Sentry）。

### 2.4 三套版式模板（三候选共享的骨架）

`GRID-12`：主内容区固定 12 列；断点收敛为 **≤1024 / >1024** 两档（对齐 Phase 1 待决 Q5 的 A 或 C 选项，不承诺手机态）。

```
T1 总览型（Dashboard / About）─────────────────────────────
┌────────────────────────────────────────────────────────┐
│ [H1 页标题 + 一句话说明]                [动作组 ≤3 键]  │
├────────────────────────────────────────────────────────┤
│ [健康条 / 主 KPI 带 —— 通栏 12 列，高度 96~112]        │
├───────────────┬────────────────────────────────────────┤
│ 快捷操作 4 列 │ 主图 8 列（含时间范围 Tab）            │
├───────────────┴────────────────────────────────────────┤
│ 明细表 8 列            │ 事件 / 告警列表 4 列          │
└────────────────────────────────────────────────────────┘

T2 列表密集型（Process / Startup / Scheduled / Logs / CleanupHistory）
┌────────────────────────────────────────────────────────┐
│ [面包屑] [H1]                          [动作组]        │
├────────────────────────────────────────────────────────┤
│ 工具栏 12 列：搜索 · 筛选 chips · 批量动作 · 行数统计   │
├────────────────────────────────────────────────────────┤
│ 数据表 12 列（表头 sticky；行高 40 / 紧凑 32）          │
│ …                                                      │
├────────────────────────────────────────────────────────┤
│ 分页器 12 列（左：已选 N 项；右：页码 + 每页条数）      │
└────────────────────────────────────────────────────────┘

T3 图表密集型（Monitoring / Network / Disk / SystemInfo）
┌────────────────────────────────────────────────────────┐
│ [面包屑] [H1]   [时间范围 1h/6h/24h]   [刷新 / 导出]    │
├───────────────────────────────┬────────────────────────┤
│ 主图 8 列（高 280~320）        │ KPI 栈 4 列（4×72）    │
├───────────────┬───────────────┴────────────────────────┤
│ 图 6 列       │ 图 6 列                                │
├───────────────┴────────────────────────────────────────┤
│ 明细 / 图例表 12 列                                    │
└────────────────────────────────────────────────────────┘
```

**栅格收敛依据**：现状实测 2/3/4/5 列共 27 处（`prototype.html:305,372,378,491,567,602,608,637,696,699,700,707,763,784,809,819,870,933,982,1038,1083,1096,1099,1113,1114,1325,1359`）→ 统一映射到 T1/T2/T3。保留 1/2/3/4/6 列（12 的因子），**取消 5 列**（`prototype.html:809` 的 `lg:grid-cols-5` 改 6）。

---

### 候选 A ——「Fluent 精修」(Fluent Refined)

**一句话定位**：**不动调性，只补短板** —— 把现有 WinUI 3 骨架的对比度、表面层次、栅格节奏、动效纪律四项一次性做对，视觉上「还是原来那个软件，但明显更利落」。

**设计基因**：Default (Neutral Modern) 的中性色纪律 + Fluent 2 的桌面外壳语言（100% 保留）。

#### 令牌级差异清单

| 动作 | 具体内容 |
|------|---------|
| **新增** | §1.3 全部新令牌：`--surface-0..3`、`--primary-text`、`--success/--warning/--info/--destructive-text`、`--border-strong`、`--shadow-1/2/3`、动效 10 个、排版 15 个、图标 4 个、间距 8 个 |
| **修正** | light `--muted-foreground`（`215 16% 47%`→`215 25% 42%`）；两态 `--input`（→`214 22% 55%` / `217 22% 45%`）；dark `--ring`（`224 76% 48%`→`217 91% 62%`）；`.focus-ring` 改实色双环；`--radius` 口径统一为 8px |
| **删除** | `overlays.css:53-62` 重复的 reduced-motion 块；`components.css:20` 主按钮内高光；`docs/design/design_system.md:22` 中「卡片默认无阴影」的绝对化表述（改为「卡片默认 1 层极轻阴影 + 1px 边界」） |
| **几何** | `--radius` 维持 8px；仅清理 6 处硬编码圆角 |
| **字体** | 维持 `--font-ui` 首项 `Segoe UI Variable Display`；**修正字体栈冲突**：把 `prototype.html:69` 的 Tailwind `fontFamily.sans` 改为与 `--font-ui` 完全一致（Segoe 起头） |
| **密度** | 保留「标准 / 紧凑」两层，紧凑层数值从 `0.85rem` 改为模数 `--space-3`(12px)，并把死开关接活（VIS-01） |
| **品牌** | 三色渐变**收缩至 3 处**：Logo/品牌标记、About 弹层、首启引导 |
| **视觉变化幅度** | **低**。评审第一眼感受是「更清晰、更整齐」，而不是「换了个软件」 |

#### VIS-D2 · Fluent/WinUI 原生感：**全保留**

- **保留**：32px 自绘标题栏、左侧 nav-pane（16rem / 折叠 3.25rem）、WinUI 选中态（左 3px accent 条 + 12% 底）、Acrylic 标题栏与命令面板（`backdrop-filter: blur(40px) saturate(150%)` + `@supports` 回退）、Mica 窗口底（`--mica`）、InfoBar 顶部内联提示、Fluent Tooltip。
- **补回**：窗口控制最小化 / 最大化 / 还原三键（纯视觉态，点击 toast）—— 对齐 `lib/main.dart:66-98` 的真实窗口能力与 VIS-05；`maximized` 态样式已存在（`tokens.css:139-141`），补按钮即可。
- **Mica / 亚克力**：**不新增玻璃层**，沿用现有两处（标题栏、命令面板/Modal）；理由：数据密集屏上玻璃浮层会透视背景表格，干扰读数。

#### VIS-D3 · 品牌表达

三色渐变（`--brand` / `--brand-2` / `--brand-3`）**收缩但不删除**。
- **允许位置（3 处）**：品牌标记 32×32、About 弹层头、首启引导卡。
- **禁止位置**：健康卡顶部 3px 渐变条（`components.css:249-252`，改为 1px `hsl(var(--border-strong))`）、所有进度条、所有图表序列、任何正文、`.text-brand` 大标题。
- **解耦**：`--brand` 恒为 `221 83% 53%`（不随主题变暗），`--primary` 参与三态切换。现状两者同值导致「品牌色被暗色主题改掉」，解耦后品牌标记在暗色下仍保持识别度。

#### VIS-D4 · 「报警感」控制：四级健康带 + 三条预算规则

| 级别 | 区间 | 文字色 |
|------|------|--------|
| 优 | ≥ 85 | `--foreground` |
| 良 | 70–84 | `--foreground` |
| 需关注 | 50–69 | `--warning-text` |
| 严重 | < 50 | `--destructive-text` |

**强语义色预算（每屏 ≤ 3 种）落地三规则**：
1. 指标卡图标底一律 `hsl(var(--muted))` + `--foreground` 图标 —— **取消** `bg-destructive/10 text-destructive` 这类「装饰性语义化」（`prototype.html:342` 磁盘卡、`components.css:345-347` suggestion-icon）；
2. 语义色只允许出现在**进度填充 + Badge 文字 + 左边界条**三处；
3. 严重度靠**顺序**表达（列表按严重度排序）而非颜色数量。

仪表盘现状配比（CPU 中性 / 内存 warning / 磁盘 destructive / 网络中性）**维持不变**，仅把图标块中性化、Badge 文字换 `-text` 令牌。

#### VIS-D5 · 密度与节奏

| 模板 | 卡片内距 | 栅格列数 | 区块间距 | 页标题 | 表格行高 | 示例屏 |
|------|---------|---------|---------|--------|---------|--------|
| **T1 总览** | `--space-5` 20px（紧凑 12px） | 12：4+8 / 8+4 | `--space-6` 24px（紧凑 16px） | 20px/26 w700 | — | 仪表盘、关于 |
| **T2 列表** | 工具栏 12px；表格单元 10×14px | 12 通栏 | `--space-4` 16px | 20px/26 w700 | **40px**（紧凑 **32px**） | 进程、启动项、计划任务、日志、清理历史 |
| **T3 图表** | `--space-5` 20px | 12：8+4 / 6+6 | `--space-4` 16px | 20px/26 w700 | 图例表 36px | 性能监控、网络、磁盘、系统信息 |

与现有紧凑密度层的关系：**保留两层结构**（`layout.css:325-346` 的 `.app-window …` 作用域写法不动），但把层内所有 `0.85rem` 换成 `--space-3`；`html.compact` 类由 JS 接线（现状 `grep "compact" prototype/js/*.js` 仅命中 `data.js:95` 的配置项，无实现）。

#### VIS-D6 · 三态主题表现

引用 §1.2 全部实测。关键结论：
1. **light 是风险态**（`muted-foreground` 4.51:1；4 个语义文本色 1.95~3.99:1），修正后全部 ≥ 4.67:1；
2. **dark 只有两个令牌问题**：`--destructive` 作文本（3.13:1）、`--ring`（2.93:1），修正后 5.26 / 5.76:1；
3. **contrast 令牌层全达标**，唯一失败来自 `.focus-ring` 的 alpha 写法（三态同源），改实色双环后 5.08:1。
4. 三态差异**仅存在于令牌层**，组件代码零分支。

#### VIS-D7 · 微交互清单

见 §1.3-G（此方向**完全采用**该表，不额外改动）。`prefers-reduced-motion` 按 §1.3-G 修正（含骨架屏静态化、脉冲点去环）。

#### VIS-D1 · 三类屏型样例（A 方向）

| 屏型 | 关键视觉决策 |
|------|-------------|
| **总览（仪表盘）** | H1 行（标题 + 3 键动作组）→ 通栏健康卡（88px 环形 + 4 项 meta）→ 4 指标卡（卡片/背景差 1.047:1 + `--shadow-1` 已足够分层）→ 1:2（快捷操作 : 主折线图）→ 2:1（Top 进程表 : 告警列表）。健康卡顶部渐变条改 1px 中性分隔，环形用单色 `--primary` |
| **表格密集（进程管理）** | 工具栏 12 列（搜索 4 列 + 筛选 chips 5 列 + 批量动作 3 列）→ 表头 sticky（12px micro + 大写 + 字距 .04em）→ 行高 40px、数字列右对齐 + `tabular-nums` + `--font-mono` → 行 hover `--surface-3` → 分页器通栏 |
| **图表密集（性能监控）** | 面包屑 + H1 + 时间范围 Tab 同排 → 主图 8 列（h-320）+ KPI 栈 4 列（4×72px，数值/单位/趋势）→ 下排 6+6 双图 → 底部图例 / 明细表。**图表序列色上限 3 条：`primary` / `info` / `muted-foreground`**（不再出现多序列彩虹），网格线用 `--border` |

#### 落地成本与风险

| 侧 | 改动 | 量级 |
|----|------|------|
| CSS | `tokens.css` 新增令牌块 + 三态补键；`components.css` 卡片 / Badge / 输入框 / focus 改令牌消费；`layout.css` 间距模数整改 + 动效令牌替换 | tokens +85 行；components 改 ~45 行；layout 改 ~35 行（**净增 ~165 行 / 修改 ~80 行**） |
| HTML | 结构**零改动**；仅 `prototype.html:69` 字体栈修正 + 窗口控制三键 +3 行 + 健康卡渐变条改 border | **~10 行** |
| JS | 紧凑密度接线（VIS-01） | ~12 行 |
| Flutter | `ExtraTokens` +10 字段（含 `copyWith` / `lerp`）+ `_light/_dark` 取值修正 + `_contrast` 表 + `contrastTheme` | ~130 行 |
| **合计** | | **~390 行** |

**风险**：① 改动小 → 用户可能"看不出提升"；② `--muted-foreground` 加深后，若同屏仍有 11px Micro 文本，观感可能被误判为"变脏"（须同步把 11px 收敛到非正文）；③ 紧凑层 `0.85rem`→12px 后纵向节奏会变（需逐屏目视复核 1 轮）。

#### 翻车点（anti-slop 风险）

**"改了个寂寞"** —— 最容易做砸的是：只改令牌、不改组件消费点。`badge-success` 用上 `--success-text` 后，若**忘了底色仍要取填充色 `--success`**，就会出现「深绿字 + 深绿底」的糊块（`--success-text` 的 L=28% 作底会让文字糊死）。**硬规则：填色取 `--X`，文字取 `--X-text`，两者成对替换，不可混用。** 回归锚点：在 `prototype/wireframes.html` 增一格「Badge 三态 × 五色对照」（15 个样本）作为验收卡。

---

### 候选 B ——「Fluent 骨架 × Linear 级精度」 ★推荐

**一句话定位**：**壳还是 Fluent，数据面换成 Linear 的工程精度** —— 保留 Windows 桌面外壳（标题栏 / nav-pane / Mica），但把「数据区」的排版、层次、色彩克制度提升到 Linear / Vercel 水准：三级表面阶梯 + 极轻阴影、中性主导 + 单一强调色、6 档严格字号、全量 tabular-nums、浮层去玻璃化。

**设计基因**：Linear（主：表面阶梯、锐边框、克制的语义色、高精度表格）+ Vercel（几何克制、单色数据可视化）+ Fluent（桌面外壳）。

#### 令牌级差异清单

| 动作 | 具体内容 |
|------|---------|
| **新增** | §1.3 全部新令牌，**并额外新增** `--hairline: 214 32% 88%`（Linear 式细分隔线，用于表格内线）、`--focus-width: 2px`、`--appbar-h: 48px`（工具栏高度令牌）、`--tr-h: 36px` / `--tr-h-compact: 30px`（行高令牌） |
| **修正** | 同 A，**外加**：light `--background` 从 `210 40% 98%` 改 `210 30% 96%`（使卡片/背景从 1.047:1 提到 **约 1.10:1**，配合 `--shadow-1` 形成可辨层级）；`--muted` 从 `210 40% 96%` 改 `210 40% 97%`（让 `--surface-2` 专责嵌套面板，`--muted` 只做骨架/进度槽）；dark 全套压暗：`--surface-0: 222 47% 5%`、`--surface-1: 222 47% 7%`、`--surface-2: 217 32% 11%`、`--surface-3: 217 32% 15%` |
| **删除** | `--accent`（三义一词，合并入 `--surface-3`）；`.glass` 工具类（`tokens.css:161`，与「实心层级」冲突，浮层统一 `--surface-1` + `--shadow-3`）；`.text-brand`（`tokens.css:158`）；`components.css:57` 与 `:150-154` 的所有 `translateY` 位移动效 |
| **几何** | `--radius` 维持 8px；**新增锐化档** `--radius-xs: 3px`（用于状态色条、micro 标签）；边框策略改为「1px `--hairline` 内线 + 1px `--border-strong/.55` 外框」双层 |
| **字体** | **回归 Inter 主导**：`--font-ui` 改为 `"Inter", "Segoe UI Variable Text", "Segoe UI", system-ui, "PingFang SC", "Microsoft YaHei", sans-serif`（Inter 显式排第一，与 `prototype.html:69` 的 Tailwind config 统一）；字重只用 **400 / 500 / 600**（**取消 700**），标题用 600 + `letter-spacing: -0.01em` 收紧 |
| **数字** | 全局启用 `font-variant-numeric: tabular-nums`：新增 `.tnum` 工具类，`.table` 与所有指标数值默认开启；要求 `prototype.html` 所有指标 `<span>` 加 `.tnum`（约 40 处） |
| **密度** | 默认**标准**；`html.compact` 由 JS 接线；**紧凑态成为「专家版」默认值**（`data-mode="expert"` 时自动挂 `compact`），专家用户一进即得密集视图 |
| **品牌** | 三色渐变**收缩至 2 处**（品牌标记 + About）。CTA 一律纯 `--primary`。品牌表达改为「精度表达」：一致的 1px 边框、严格 4px 基线、零多余装饰 |
| **视觉变化幅度** | **中高**。评审会感到「同一套壳，专业度明显上升」 |

#### VIS-D2 · Fluent/WinUI 原生感：**外壳全保留，数据面改造**

- **保留**：32px 自绘标题栏、nav-pane（含折叠与 hover tooltip 气泡，`layout.css:233-244`）、WinUI 选中指示条、Mica 窗口底、InfoBar 顶部内联非阻塞提示、Fluent Tooltip。
- **改造**：① 窗口控制补回三键（同 A）；② 标题栏搜索框从「onclick 打开命令面板」改为「可输入 + Ctrl K 打开面板」（修 B7，`prototype.html:114`）；③ 工具栏 / AppBar 高度从现状 56px 收到 `--appbar-h` 48px（Linear 精度）；④ **Acrylic 使用范围收窄**：仅标题栏与命令面板保留 `backdrop-filter`，Modal / Dropdown / Toast / 通知面板 **改实心**（`--surface-1` + `--shadow-3`）—— 理由：主屏是数据密集表，玻璃浮层会透视背景表格干扰读数。
- **不引入**：Mica Alt、材质动效、Reveal Highlight。

#### VIS-D3 · 品牌表达

- 三色渐变仅 **Logo + About** 两处。
- 新增 **1px 品牌描边**方案：主按钮用 `box-shadow: inset 0 0 0 1px hsl(var(--primary) / .18)` 替代内高光，在暗色下自然形成「发光描边」的精度感。
- **允许位置**：品牌标记、About、首启引导、加载态环形（单色 `--primary`）。
- **禁止**：进度条、图表、正文、卡片头、任何渐变文字、任何装饰性竖条使用品牌色（`.section-bar` 改 `--surface-3` 中性竖条）。

#### VIS-D4 · 「报警感」控制：状态优先于颜色

- 四级健康带同 A，但**颜色只出现在 3px 左边界条 + 数值文字**两处（取消彩色 Badge 底）；
- **Badge 一律改 outline 风格**：透明底 + 1px `hsl(var(--X) / .35)` 边框 + `--X-text` 文字 —— 从「色块」降级为「标签」，强语义色**感知面积下降约 60%**；
- 指标卡：图标块固定 `--surface-2` + `--foreground`（**完全中性**），严重度只由**进度条填充色**与**数值文字色**承担；
- 仪表盘强语义色预算从现状 3 种收到 **2 种**（磁盘 `destructive-text` + 内存 `warning-text`），CPU / 网络恒为 `--foreground`；
- 告警列表：**取消** `bg-destructive/5` / `bg-warning/5` / `bg-info/5` 整行底（`prototype.html:522,530,538`），改为左 3px 色条 + 中性行底。

#### VIS-D5 · 密度与节奏

| 模板 | 卡片内距 | 栅格列数 | 区块间距 | 页标题 | 表格行高 | 示例屏 |
|------|---------|---------|---------|--------|---------|--------|
| **T1 总览** | `--space-5` 20px（紧凑 12px） | 12：4+8 / 8+4 | `--space-5` 20px（紧凑 12px） | **20px/26 w600** | — | 仪表盘、关于 |
| **T2 列表** | 工具栏 12px；表格单元 **8×12px** | 12 通栏 | `--space-3` 12px | 20px/26 w600 | **36px**（紧凑 **30px**） | 进程、启动项、计划任务、日志、清理历史 |
| **T3 图表** | `--space-4` 16px | 12：8+4 / 6+6 | `--space-4` 16px | 20px/26 w600 | 图例表 32px | 性能监控、网络、磁盘、系统信息 |

**节奏规则**：垂直节奏 = 4px 基线的整数倍；**同层级区块间距全站同值**（T1=20 / T2=12 / T3=16），彻底消除「重心漂移」。H1 固定 20px（取消 `md:text-3xl`），页标题与卡片标题形成 20 / 14 的 1.43 倍严格比。与现有紧凑密度层的关系：结构保留，但紧凑态由 `data-mode="expert"` **自动挂载**（而非仅靠设置开关），同时保留手动开关以便简单版用户切换。

#### VIS-D6 · 三态主题表现

同 §1.2 实测与修正。**B 的额外差异**：
1. **暗色态进一步压低表面亮度**（`--surface-0: 222 47% 5%`、`--surface-1: 222 47% 7%`、`--surface-2: 217 32% 11%`），配合更亮的 `--border-strong`（`217 22% 45%`，3.59:1），在 OLED 与高对比屏幕上获得更锐的层级；
2. **高对比态保持纯黑 + 纯白**，`--border-strong` 设为 `0 0% 100%`（21:1），组件边界与焦点环完全满足 AAA；
3. 三态颜色差异**只存在于令牌层**，组件零分支。

#### VIS-D7 · 微交互清单

同 §1.3-G，**B 的 4 点差异**：
1. **取消所有位移动效**（卡片 hover 不再 `translateY`，只变阴影与边框色）—— 数据表里位移会产生「表在动」的不安感；
2. 用 **120ms + `--ease-standard`** 统一全部 hover，比 A 更快；
3. 骨架屏改为**静态灰块 + 1200ms 极缓亮度呼吸**（幅度 3%），比 shimmer 更"安静"，符合 Linear 气质；
4. 成功反馈用 **inline 状态行**（表格行右端 ✓ + 文字）而非全屏 Toast；Toast 仅用于跨屏结果。
5. `prefers-reduced-motion` 降级同 §1.3-G（骨架静化后即停止呼吸，为常量灰）。

#### VIS-D1 · 三类屏型样例（B 方向）

| 屏型 | 关键视觉决策 |
|------|-------------|
| **总览（仪表盘）** | H1(w600) + 右侧动作组（**primary 仅保留「一键优化」一个实心**，其余 outline）→ 通栏健康卡（`--surface-1` + `--shadow-1`，环形单色 `--primary`，4 项 meta 用 `--font-mono` + tabular）→ 4 指标卡（图标块 `--surface-2` 中性；数值 24px w600 tabular；严重度只体现在进度填充与数值色）→ 1:2（快捷操作 2 列网格 : 主折线图，图表 3 色上限）→ 2:1（Top 进程表 36px 行高 : 告警列表用左 3px 色条 + 中性底） |
| **表格密集（进程管理）** | 工具栏 `--surface-2` 底 + 底边 1px `--hairline`；搜索框 4 列宽；筛选 chips 用 outline Badge；表头 11px micro + 字距 .06em + `--surface-2` 底；行 36px，`PID/CPU/内存/磁盘/网络` 全部右对齐 + mono + tabular；行 hover 只变底（`--surface-3`）+ 显示行操作（复用现有 `.table-row-actions` opacity 过渡，`components.css:122-123`）；**选中行**左 2px `--primary` 条 + `hsl(var(--primary) / .06)` 底；分页器通栏 32px |
| **图表密集（性能监控）** | 工具栏（48px）：面包屑 + H1 + 时间范围 Segmented Control（1h/6h/24h；`--surface-2` 容器 + 选中项 `--surface-1` + `--shadow-1`）+ 右侧刷新/导出（ghost）；KPI 栈 4 列：数值 20px w600 tabular + 单位 12px muted + 12px 趋势（用 `--success-text` / `--destructive-text` **文字**，无箭头色块）；图表网格线 `hsl(var(--border) / .6)`、坐标轴文字 11px muted、**序列色仅 `primary` / `info` / `muted-foreground`**；图例改底部内联 mono 文本（取消彩色圆点图例块） |

#### 落地成本与风险

| 侧 | 改动 | 量级 |
|----|------|------|
| CSS | `tokens.css` 新增令牌 + 三态覆盖；`components.css`（卡片三级表面、Badge 改 outline、按钮去高光、表格密度、骨架静化）**改动最大**；`layout.css`（间距全量模数化、动效令牌替换、栅格模板类、`--hairline` 内线）；`overlays.css`（浮层去玻璃改实心） | tokens +110 行；components 改 ~120 行；layout 改 ~90 行；overlays 改 ~30 行（**净增 ~150 行 / 修改 ~200 行**） |
| HTML | 需替换原子类：`bg-destructive/5` 等整行底（~9 处）、彩色徽章（~20 处）、`text-2xl md:text-3xl`（15 处 `<h1>`）、`p-5`/`gap-4`（~40 处）、指标数值加 `.tnum`（~40 处）、工具栏加 `--surface-2` 底（~8 处）、图表图例（4 处） | **~120 处 class 替换 / +35 行结构** |
| JS | 紧凑密度接线（~12 行）+ 专家版自动挂 `compact`（~8 行）；`charts.js` 序列色收敛（~6 行） | ~26 行 |
| Flutter | `ExtraTokens` +13 字段；`_light/_dark/_contrast` 三表；`SysBadge` 改 outline 默认；`SysCard` 加 `elevation` 枚举；表格/数值组件加 `tabularFigures`；`theme_utils` 加 contrast | ~260 行 |
| **合计** | | **~630 行** |

**风险**：① 表面阶梯在暗色下容易「灰雾化」（多层低亮灰叠加显脏）→ 必须靠 `--border-strong` 而非纯亮度差分层；② `--shadow-*` 在 100% 缩放的 Windows 上极易糊 → 阴影 alpha 一律 ≤ .10（暗色纯黑 ≤ .60）且 blur ≤ 24px；③ 若同时保留 Acrylic 浮层，会与「实心层级」气质互相拆台 → **必须在 B 内做减法**（浮层实心化是本候选的必做项，不是可选项）。

#### 翻车点（anti-slop 风险）

**"半吊子 Linear"** —— 最容易做砸的是「只抄了表面阶梯、没抄色彩克制」：深灰卡片 + 满屏彩色 Badge + 彩虹图表，比现状更乱。**自检红线**：① 单屏可见的**非中性色元素 ≤ 3 个**（不含品牌标记）；② 每个语义色必须能回答「它代表什么状态」，若一个色只为"好看"，删掉；③ **表面对比 ≠ 阴影堆叠** —— 卡片与背景的辨识靠 `--border-strong`（3.59:1）+ 单层 `--shadow-1`，不是靠 blur 40px 的大阴影。

---

### 候选 C ——「控制台密度」(Ops Console)

**一句话定位**：**为专家版而生的高密度运维控制台** —— 等宽字体主导数值层、4px 锐角几何、左侧色条取代彩色徽章、默认紧凑密度、暗色态平权，把「一眼看 50 行数据」做成产品气质。

**设计基因**：Warp / Raycast（生产力 + 终端气质）+ Tech Utility（数据密集、暗色、状态指示器）+ ClickHouse / Sentry（工程严肃感）。

#### 令牌级差异清单

| 动作 | 具体内容 |
|------|---------|
| **新增** | §1.3 全部新令牌，**并额外新增** `--hairline`、`--status-bar-h: 28px`、`--tr-h: 30px` / `--tr-h-comfort: 36px`、`--row-status-w: 3px`（状态色条宽）、`--font-data`（= `--font-mono` 的语义别名，供所有数值使用） |
| **修正** | 同 A / B；**额外**：light `--background` 改 `210 30% 97%`；dark `--background` 从 `222 47% 6%` 改 `222 47% 7%`（与 card `8%` 仅差 1%，比现状更平，**层级完全靠边框**）；`--radius` 从 `0.5rem` 改 **`0.25rem`（4px）**，`--radius-sm: 3px`，`--radius-md: 3px`，新增 `--radius-lg: 6px` —— **整体锐化** |
| **删除** | `--secondary`（与 `--accent` / `--muted` 三义一词，收敛为 `--surface-2`）；**所有彩色 Badge 底**（`components.css:42-46` 的 5 个 tint 底，改用左色条 + 中性底）；`.text-brand`；`--brand-3`（品牌渐变收为双色）；`.badge { border-radius: 999px }` → `3px`（取消 pill，改小圆角标签） |
| **字体** | `--font-ui` 首项改 `"Segoe UI Variable Text", "Segoe UI", system-ui, "PingFang SC", "Microsoft YaHei", sans-serif`；**数值层强制 `--font-mono`（Cascadia Code 起头）**：含表格数值列、指标数值、PID、路径、时间戳；字号梯度在**专家版**整体下移 1px（Body 13 / Caption 11 / Micro 10），**简单版保持 14 / 12 / 11 以满足 AA** |
| **密度** | **默认紧凑**（专家版）；简单版默认标准。双密度开关必须接线（VIS-01）且作为一等能力 |
| **品牌** | 三色渐变**压缩为双色**（`--brand` + `--brand-2`），且仅出现在品牌标记 24×24 一处；About 页用单色 `--primary` 描边 |
| **视觉变化幅度** | **高**。评审会明确感到「换了一套气质」 |

#### VIS-D2 · Fluent/WinUI 原生感：骨架保留，桌面语言替换度最高

- **保留**：标题栏位置与拖拽区、nav-pane 结构与折叠、Mica 窗口底、WinUI 选中指示条。
- **替换 / 新增**：
  1. **窗口控制三键 + 最大化态**补回（复用 `tokens.css:139-141` 的 `.app-window.maximized`）；
  2. 标题栏高度 32px **保持**，但导航项内距收到 6px、图标 16px、字号 13px；
  3. **Acrylic 仅在命令面板保留**，其余浮层实心；
  4. **新增底部状态栏**（`--status-bar-h` 28px）：左侧显示扫描状态 / 最后更新时间，右侧显示关键计数 —— 这是「控制台」气质最直接的信号，且复用现有 `.status-bar` 类（`layout.css:254`）；
  5. 侧栏底部「系统健康度」迷你卡（`prototype.html:230-238`）改为**单行紧凑条**（`dot + 87/100 + 3px 进度条`，高度 32px）；
  6. 通知从顶栏铃铛抽屉**降级为底部状态栏右侧的计数 chip**（减少顶栏按钮数，顶栏从 7 键收到 5 键）。

#### VIS-D3 · 品牌表达：最克制

- 品牌标记缩小到 24×24，仅**双色**渐变（`--brand` + `--brand-2`）。
- `--primary` 只用于两类语义：「当前选中」与「主操作」。
- **取消**所有装饰性品牌色使用：`.section-bar` 品牌竖条（4×16px，`components.css:178-184`）改为 `--hairline` 中性条，或删除改用 2px `--surface-3` 缩进。
- 品牌识别改由**密度与等宽排版**承担（"一眼认出这是 SysMaster 的表格"）。

#### VIS-D4 · 「报警感」控制：用状态条替代颜色

- 严重度表达为 **左侧 3px 色条**（`--X-text` 色）+ **行内文字标签**（`严重` / `关注` / `正常`，11px micro，`--X-text` 色）+ **数值色**，共三处，**且不用任何色块底**；
- 指标卡：进度条**改为细条 + 分段刻度**（线性条形而非彩色圆环），每段底为 `--surface-3`，仅超出阈值的一段着色；
- 健康度：从「四级色带」改为**纯数值 + 文字评级 + 1 条 3px 分段条**（分割点 50 / 70 / 85），颜色仅出现在该条对应段；
- 仪表盘强语义色预算压到 **1 种**（仅磁盘 `destructive-text`）；内存 `warning` 改由**图标形状**（`memory-stick` + 感叹号角标）与文字表达；
- **告警降噪**：告警列表按级别分组，`info` 级默认折叠（"3 条信息已折叠"），首屏只显示 `warning` 与 `error`。

#### VIS-D5 · 密度与节奏

| 模板 | 卡片内距 | 栅格列数 | 区块间距 | 页标题 | 表格行高 | 示例屏 |
|------|---------|---------|---------|--------|---------|--------|
| **T1 总览** | `--space-3` 12px（标准 16px） | 12：3+9 / 9+3 | `--space-3` 12px | **18px/24 w600** | — | 仪表盘、关于 |
| **T2 列表** | 工具栏 8px；表格单元 **6×10px** | 12 通栏 | `--space-2` 8px | 18px/24 w600 | **30px**（标准 36px） | 进程、启动项、计划任务、日志、清理历史 |
| **T3 图表** | `--space-3` 12px | 12：9+3 / 6+6 | `--space-2` 8px | 18px/24 w600 | 图例表 28px | 性能监控、网络、磁盘、系统信息 |

**节奏规则**：全站垂直节奏 = 4px 基线 × 偶数倍；区块间距比 B 再紧一档（12 / 8 / 12）；卡片内距 12px 为**默认**（而非紧凑态）；标题层级压缩为 **H1 18 / H2 15 / H3 13 / Body 13**（专家版）。与现有紧凑密度层的关系：**紧凑层升格为专家版默认层**，标准层成为简单版层；两层都必须有 CSS 实现与 JS 接线（现状紧凑层无接线，VIS-01）。

#### VIS-D6 · 三态主题表现

同 §1.2 实测与修正，**C 的额外差异**：
1. **暗色平权** —— 三态中被测组合数最多的是 dark，设计评审应以 **dark 为主要评审态**，把 dark 定为首发验证态；
2. dark `--background` 与 `--card` 仅差 1%（`222 47% 7%` vs `8%`），层级**完全靠 `--border-strong`（3.59:1）** 表达，因此 `--border-strong` 是 C 的**一级令牌**，任何组件不得降级为 `--border`；
3. 高对比态沿用纯黑白（21:1），并把状态色条宽度从 3px 加到 4px 以在缩放环境下保持可见；
4. **专家版小字号（13 / 11 / 10px）必须逐屏复核** —— 10px Micro 低于 AA 可读下限，**仅允许出现在非关键装饰标签**，任何承载信息的文本不得低于 11px。

#### VIS-D7 · 微交互清单

同 §1.3-G，**C 的 5 点差异**：
1. 全部时长再收一档（按压 80ms / hover 100ms / 状态过渡 140ms）—— 控制台手感应"即时"；
2. **进度表达改分段跳变**（非平滑填充），步进 25ms，模拟真实扫描的离散推进；
3. 骨架屏改为**等宽文本占位**（`▓▓▓▓░░░░` 形式的中性块 + 1000ms 循环），而非圆角 shimmer 块；
4. 成功 / 失败反馈**内嵌在行内或底部状态栏**，**不使用 Toast**（除跨屏结果）；
5. 保留 `live-dot` 脉冲，但降为 2000ms 单次脉冲（非无限循环），减少视觉噪声。

#### VIS-D1 · 三类屏型样例（C 方向）

| 屏型 | 关键视觉决策 |
|------|-------------|
| **总览（仪表盘）** | H1(18px) 与动作组同排（行高 40px）→ **通栏紧凑健康条**（高 48px：`dot` + `87/100` mono 24px + 分段条 + 4 项 meta 横排 mono 12px）→ 4 指标卡（内距 12px、图标 16px、数值 20px mono、进度改**分条形**）→ 3:9（快捷操作 10 项压为 1 列紧凑列表 : 主折线图 h-280）→ 9:3（Top 进程表 30px 行高 : 告警分组列表，info 折叠）→ 底部状态栏 |
| **表格密集（进程管理）** | 工具栏 8px 内距：搜索框（icon-only 触发展开）· 筛选用**文本 chips**（非胶囊）· 批量动作用图标 + tooltip · 右侧「共 N 项 / 已选 M」mono 计数；表头 10px micro + `--surface-2` 底 + sticky；行 30px，**所有数值列 mono tabular 右对齐**（`进程名` 用 sans，`USER` 用 mono）；行选中 = 左 2px `--primary` + `--surface-3` 底；**分页器内嵌底部状态栏**（取消独立分页行，高 28px） |
| **图表密集（性能监控）** | 工具栏 8px：面包屑（11px）· H1(18px) · 时间范围改**文本 toggle**（`1h │ 6h │ 24h`，mono，选中项加下划线）· 刷新/导出 icon-only；KPI 栈 3 列（数值 20px mono + 单位 11px + 无名趋势色）；主图 9 列 h-320，网格线 `--border` 虚线 1px、坐标轴 10px mono、**序列色仅 `primary` / `info`**（双序列上限）；下排 6+6；图例改为**顶部徽标行**（`■ CPU 45%  ■ 内存 78%`，方块用序列色 8×8px） |

#### 落地成本与风险

| 侧 | 改动 | 量级 |
|----|------|------|
| CSS | `tokens.css`（新增 + 圆角整体锐化 + 专家版字号下移）；`components.css`（Badge 大改、表格密度、骨架改文本占位、进度改分条形）；`layout.css`（栅格模板、状态栏、导航紧凑化）；`overlays.css`（浮层统一实心） | tokens +120 行；components 改 ~180 行；layout 改 ~140 行；overlays 改 ~25 行（**净增 ~200 行 / 修改 ~280 行**） |
| HTML | 需**结构性**改动：新增底部状态栏（1 处共享结构 ~12 行）；告警列表重构（~40 行）；彩色徽章全部替换为「色条 + 文本标签」（~30 处）；分页器并入状态栏（~5 处）；指标卡进度改分条形（~30 处）；图表图例重写（4 处） | **~130 处修改 / +80 行结构** |
| JS | 紧凑密度接线 + 默认密度策略（专家 = 紧凑）~20 行；分页器渲染位置调整（`tables.js`）~30 行；告警分组折叠逻辑 ~25 行；图表图例渲染重写（`charts.js`）~40 行 | ~115 行 |
| Flutter | `ExtraTokens` +15 字段；三表 + `contrastTheme`；`SysBadge` 重写（色条 + 文本）；`SysMetricCard` 分条形；`DataTable` 密度与 mono；新增状态栏组件；`AppThemeMode` 扩展 | ~420 行 |
| **合计** | | **~1135 行** |

**风险**：① **10px / 11px 小字直接冲击 WCAG AA** —— 任何承载信息的文本低于 11px 即不可读，必须严格限定用途；② **mono 全覆盖中文界面**会造成"中英混排跳字"，需限定 mono 只作用于**数值 / 路径 / PID / 时间**，绝不作用于中文标签；③ 默认紧凑会伤害普通用户（简单版），双密度策略必须真实生效；④ 改动面最大 → 回归成本最高。

#### 翻车点（anti-slop 风险）

**"廉价的终端皮肤"** —— 最容易做砸的是把「高密度」误做成「挤」，把「等宽」误做成「全站 mono」，把「锐角」误做成「无设计」。**四条自检**：① 30px 行高下任意两行基线仍需可分辨（行底 `--hairline` 不可省）；② **中文绝不使用 mono**；③ 锐角不等于无层 —— 4px 圆角下 `--shadow-1` 依然必须存在，否则整页"糊成一张表"；④ **不要为了密度牺牲 `--border-strong`**：30px 行 + 1.19:1 边框 = 数据不可读。

---

## 第三部分 · 候选对比表 + 推荐

### 3.1 对比表

| 维度 | **A · Fluent 精修** | **B · Fluent 骨架 × Linear 精度** ★ | **C · 控制台密度 Ops Console** |
|------|---------------------|--------------------------------------|-------------------------------|
| **Fluent 原生感**（VIS-D2） | ★★★★★ 全保留，仅补窗口控制三键 | ★★★★☆ 外壳全留，数据面改造；Acrylic 收窄至 2 处 | ★★★☆☆ 骨架留；新增状态栏、顶栏降噪、导航更紧 |
| **视觉精度提升** | ★★☆☆☆ 对比度 / 层次 / 节奏修好，观感"更干净" | ★★★★★ 表面阶梯 + 严格 4px 基线 + tabular-nums，「工程感」显著 | ★★★★☆ 密度与等宽带来"专业控制台"气质，但精度提升主要在密度维度 |
| **落地成本**（CSS+HTML+JS） | **~390 行**（HTML 仅 ~10 行）· **低** | **~630 行**（HTML ~120 处 class）· **中** | **~1135 行**（HTML ~130 处 + JS ~115 行）· **高** |
| **Flutter 同步成本** | ~130 行 · **低** | ~260 行 · **中** | ~420 行 · **高** |
| **与现有令牌兼容性** | ★★★★★ 零改名、纯增量，HTML 几乎不动 | ★★★★☆ 零改名，但删 `--accent` / `.glass` / `.text-brand` 三个既有物 | ★★★☆☆ 零改名，但删 `--secondary` / `--brand-3` / `.text-brand` / 5 个彩色 Badge 底，并整体改 `--radius` 值 → 波及面最广 |
| **无障碍表现**（修正后） | ★★★★★ 三态全达标 | ★★★★★ 三态全达标，暗色/高对比余量最大 | ★★★☆☆ 三态令牌全达标，但 **10px Micro + 30px 行高**引入可读性风险（需逐屏复核） |
| **差异化程度** | ★☆☆☆☆ 与现状气质一致 | ★★★★☆ 明确可辨的"专业度升级" | ★★★★★ 气质明显不同 |
| **翻车风险** | **低**（最大风险是"看不出变化"） | **中**（最大风险是"半吊子 Linear"= 更乱） | **高**（最大风险是"廉价终端皮肤"= 更挤） |
| **对 Q1~Q5 待决问题的鲁棒性** | 高：屏数 17/19、断点 A/C 均不影响 | 高：三模板可覆盖 17 或 19 屏；断点只影响 shell | 中：默认紧凑对"纯桌面 + 普通用户"组合可能偏激 |
| **最适合的场景** | 时间紧、求稳、不想动用户习惯 | **数据密集桌面工具的主力路线**（本产品靶心） | 专家版优先、愿意承担回归成本、想彻底拉开差异 |

### 3.2 推荐

#### ★ 推荐 B ——「Fluent 骨架 × Linear 级精度」

**核心理由（4 条）**

1. **场景同构**：SysMaster-Pro 是**数据密集的桌面运维工具**（进程表 / 日志表 / 多序列图表 / 15→19 屏），与 Linear、Vercel、PostHog 的目标场景完全同类。这些系统已验证过「如何在长时间数据阅读中维持层次与秩序」——直接借用其基因，比自创更稳。
2. **满足 VIS-D2 的硬约束**：B **完整保留 Fluent 桌面外壳**（标题栏 / nav-pane / Mica / WinUI 选中指示），用户既有心智零迁移成本；改造只发生在数据面（卡片 / 表格 / 图表 / 徽章）。
3. **性价比最优**：390 行 → 630 行的增量，换来「表面阶梯 + 色彩克制 + 数字纪律」三项**可被评审一眼感知**的提升；而 C 的 1135 行主要买的是「密度」，且附带 AA 风险。
4. **对 4 个未拍板架构问题鲁棒**：三套模板（T1/T2/T3）对 17 屏与 19 屏**都直接适用**；`--border-strong` + 表面阶梯是**屏数无关**的底层能力；断点无论取 A（纯桌面）还是 C（桌面 + 平板折叠）都只影响 shell，不影响数据面规格；「系统清理 / C 盘清理是否合并」「系统优化 / 性能优化是否归一」只改变屏内分区，不影响令牌与模板。

#### 条件化建议（便于拍板）

| 若你更看重… | 就选 | 说明 |
|------------|------|------|
| 最小风险、最快交付、不改变用户既有习惯 | **A** | 390 行、HTML 几乎零改动；代价是"提升感"最弱 |
| 数据密集场景的专业度、可感知的品质跃升 | **B（推荐）** | 630 行，收益/成本比最高 |
| 专家版彻底拉开差异、把"高密度"做成卖点 | **C** | 1135 行 + AA 风险，但气质最独特 |
| **想兼顾 B 与 C** | **B+（推荐折中）** | 以 B 为基线，**只吸收 C 的 3 项低风险增量**：① 所有数值列启用 `tabular-nums` + mono（C 的强项，零风险）；② 紧凑密度作为专家版默认（C 的密度策略，纯 CSS/JS 开关）；③ 状态色条取代彩色徽章底（C 的降噪策略，同时降低"报警感"）。**不吸收** C 的 4px 锐角与 10/11px 小字号（这两项是 AA 风险源） |

### 3.3 公共改进项清单（无论选哪个候选都必须做）

| # | 改进项 | 依据 | 落点 |
|---|--------|------|------|
| **C-1** | **语义色文本变体落地**：新增 `--primary-text` / `--success-text` / `--warning-text` / `--info-text` / `--destructive-text`，并把所有「语义色当文字色」的消费点成对替换（填色取 `--X`、文字取 `--X-text`） | §1.2：16 组不达标中有 12 组源于此 | `tokens.css` 三态 + `components.css` badge/日志级别/suggestion-icon + `prototype.html` |
| **C-2** | **`--border-strong` 新增并接管组件边界**：输入框、卡片轮廓、表格外框改用 `--border-strong`；`--input` 同值 | §1.2 #19/#20/#39/#40 | `tokens.css` + `components.css` |
| **C-3** | **焦点环改实色双环**，删除 `hsl(var(--ring) / .45)`；补 `forced-colors` 分支 | §1.2 #22/#43/#57（三态同源失败） | `tokens.css:164` |
| **C-4** | **dark `--ring` 提亮** `224 76% 48%` → `217 91% 62%` | §1.2 #41/#42（2.93:1 < 3） | `tokens.css` dark 段 |
| **C-5** | **light `--muted-foreground` 加深** `215 16% 47%` → `215 25% 42%` | §1.2 #3/#5（4.51:1，余量仅 0.01） | `tokens.css` + `sysmaster_theme.dart` |
| **C-6** | **contrast 三态令牌 + 表面阶梯 + 文本变体写入 `design_system.md`**（补齐 §2 色彩表与适用场景），并统一主题口径为 `light / dark / contrast`（`system` 降级为选择方式） | ALIGN-06 / E2 / E3；`grep -rln "contrast" docs/` 仅命中 `prototype_audit.md` | `docs/design/design_system.md` §2 / §7 |
| **C-7** | **`--radius` 口径统一为 8px**：`design_system.md:128/130` 与 `sysmaster_theme.dart:38` 的 0.65rem / 10.4 全改 8.0；6 处硬编码圆角改令牌 | §1.1④（三处两值） | 文档 + Flutter + CSS |
| **C-8** | **动效令牌化 + 去重降级块**：新增 `--dur-*` / `--ease-*`，替换 10 种散写时长；删除 `overlays.css:53-62` 与 `layout.css:303-308` 的重复降级；补骨架屏/脉冲点/图表 loading 的静态降级 | §1.1⑥ | `tokens.css` + `layout.css` + `overlays.css` |

**可选但强烈建议一并做（非阻塞）**

| # | 项 | 理由 |
|---|----|------|
| O-1 | 字体栈统一（`--font-ui` 与 `tailwind.config.fontFamily.sans` 首项对齐） | G13；否则同一页面存在两种字体落点 |
| O-2 | 图标尺寸收敛到 `--icon-sm/md/lg/xl`（14/16/18/24），消除 13 / 15 / 16.8px 三档越界 | §1.1⑤ |
| O-3 | `--secondary` / `--accent` / `--muted` 三义一词的**分工注释**写入令牌文件头（不删名，只写纪律） | §1.1① |
| O-4 | 依赖锁版本 + 本地化（Tailwind / Lucide / Chart.js 落到 `prototype/vendor/`） | VIS-04（离线评审可用性） |

---

## 附录 A · 对比度复算方法与脚本

**公式**（WCAG 2.1）：

```
sRGB 线性化： c_lin = c/255 ≤ 0.03928 ? c/255/12.92 : ((c/255+0.055)/1.055)^2.4
相对亮度：   L = 0.2126·R_lin + 0.7152·G_lin + 0.0722·B_lin
对比度：     CR = (L_light + 0.05) / (L_dark + 0.05)
HSL→RGB：    标准 HSL 公式（S/L 归一化到 0..1，H 归一化到 0..1 后按 h+1/3, h, h-1/3 求通道）
alpha 合成： C_out = C_fg·α + C_bg·(1-α)   // 用于 hsl(var(--x) / .12) 的 badge 底与 / .45 的焦点环
```

**方法与口径**：
1. 所有三态令牌值**逐字取自** `prototype/css/tokens.css:7-119`，不做任何主观调整；
2. badge 系列按**实际渲染**复算（12% 语义色与 card 做 alpha 合成后取实色），而非直接对 card 计算；
3. 焦点环同时计算**实色**与**按 `.45` alpha 渲染**两种口径，以暴露 CSS 写法问题；
4. 判定阈值：正文 / 小字 4.5:1；大字与非文本 UI 3:1；
5. 修正值求解方式：**保持 H 与 S 不变，二分求 L**，取「刚好达标」的最小变更值，并留 ≥ 0.1 余量；
6. 复算脚本可复现（Node.js，无依赖）：

```js
// hsl2rgb → lum → contrast，核心三函数
function hsl2rgb(h,s,l){h=(((h%360)+360)%360)/360;s/=100;l/=100;let r,g,b;
 if(s===0){r=g=b=l;}else{const f=(p,q,t)=>{if(t<0)t+=1;if(t>1)t-=1;
   if(t<1/6)return p+(q-p)*6*t; if(t<1/2)return q;
   if(t<2/3)return p+(q-p)*(2/3-t)*6; return p;};
  const q=l<.5?l*(1+s):l+s-l*s, p=2*l-q;
  r=f(p,q,h+1/3); g=f(p,q,h); b=f(p,q,h-1/3);} return [r*255,g*255,b*255];}
function lum(c){const f=x=>{x/=255;return x<=.03928?x/12.92:Math.pow((x+.055)/1.055,2.4);};
 return .2126*f(c[0])+.7152*f(c[1])+.0722*f(c[2]);}
function cr(a,b){const A=lum(a),B=lum(b),hi=Math.max(A,B),lo=Math.min(A,B);
 return (hi+.05)/(lo+.05);}
const blend=(fg,al,bg)=>[0,1,2].map(i=>fg[i]*al+bg[i]*(1-al));
const H=(h,s,l)=>hsl2rgb(h,s,l);
// 示例：亮色 warning 作文本
cr(H(38,92,50), H(0,0,100));                 // 2.14  ← 不达标
cr(H(38,92,30), H(0,0,100));                 // 5.40  ← 修正值
cr(H(38,92,30), blend(H(38,92,50),.12,H(0,0,100))); // 4.93 ← badge 底
```

**关键中间值（备查）**

| 名称 | HSL | HEX |
|------|-----|-----|
| light background | `210 40% 98%` | #F8FAFC |
| light foreground | `222 47% 11%` | #0F1729 |
| light card | `0 0% 100%` | #FFFFFF |
| light muted（表头底合成） | `210 40% 96%` | #F8FAFC（over card） |
| light primary | `221 83% 53%` | #2463EB |
| light primary-text（新） | `221 83% 47%` | #1453DB |
| light success / success-text（新） | `142 71% 45%` / `142 71% 28%` | #21C45D / #157A3A |
| light warning / warning-text（新） | `38 92% 50%` / `38 92% 30%` | #F59F0A / #935F06 |
| light info / info-text（新） | `217 91% 60%` / `217 91% 48%` | #3C83F6 / #0B60EA |
| light destructive / destructive-text（新） | `0 72% 51%` / `0 72% 46%` | #DC2828 / #CA2121 |
| light border / border-strong（新） | `214 32% 91%` / `214 22% 55%` | #E1E7EF / #7389A5 |
| light surface-2 / 3（新） | `210 40% 96.5%` / `210 40% 94%` | #F3F6FA / #EFF3F9 |
| dark background / card | `222 47% 6%` / `222 47% 8%` | #080C16 / #0B111E |
| dark primary / primary-text（新） | `217 91% 60%` / `217 91% 62%` | #3C83F6 / #468AF6 |
| dark destructive / destructive-text（新） | `0 62% 45%` / `0 72% 62%` | #BA2C2C / #E45858 |
| dark border / border-strong（新） | `217 32% 20%` / `217 22% 45%` | #232F43 / #5A6D8C |
| dark ring（改） | `217 91% 62%` | #468AF6 |
| contrast primary / border-strong（新） | `212 100% 50%` / `0 0% 100%` | #0077FF / #FFFFFF |

## 附录 B · 证据索引（供 Phase 3 / Phase 4 复核）

| 主题 | 证据位置 |
|------|---------|
| 三态令牌现状 | `prototype/css/tokens.css:7-62`（light）/ `:64-89`（dark）/ `:93-119`（contrast） |
| 品牌三色渐变 | `tokens.css:41-43`、`:157-158`、`:171-176`（brand-mark） |
| 卡片 / 阴影 / Badge / 输入框 | `prototype/css/components.css:48-57`（card）、`:35-46`（badge）、`:60-73`（input）、`:20`（primary 内高光）、`:178-184`（section-bar）、`:122-123`（row-actions） |
| 间距 / 圆角硬编码 | `components.css:7-32`（btn）、`:140-175`（quick-action）、`layout.css:325-346`（紧凑密度层）、`:69-92`（nav-item） |
| 图标尺寸散写 | `prototype.html:113,121,127,132,136,141,264,269,271,310,326,342,358`（`style="width:…px"` 共 6 档） |
| 动效散写 | `components.css:14,55,82,89,102,109,112-115`；`layout.css:37,49,64,78,126,184,189,192,200,260-268,270`；`overlays.css:13,23,35` |
| reduced-motion 重复定义 | `layout.css:302-308` + `overlays.css:53-62` |
| 栅格列数摆动 | `prototype.html:305,372,378,491,567,602,608,637,696,699,700,707,763,784,809,819,870,933,982,1038,1083,1096,1099,1113,1114,1325,1359` |
| 强语义色现状 | `prototype.html:306-368`（4 指标卡）、`:522-545`（告警行底）、`:463-486`（建议图标） |
| 字体栈双写 | `tokens.css:46-48` vs `prototype.html:68-71` |
| 圆角口径冲突 | `tokens.css:38`（0.5rem）vs `design_system.md:128,130`（0.65rem/10.4）vs `sysmaster_theme.dart:38`（10.4） |
| Flutter 令牌镜像 | `lib/theme/sysmaster_theme.dart:24-57`（SysMasterTokens）、`:66-171`（ExtraTokens）、`:178-222`（_light/_dark）、`:230-250`（_scheme）、`:257-271`（_extra） |
| Flutter 主题模式 | `lib/utils/theme_utils.dart:5`（`AppThemeMode`）、`:47-51`（getThemeData） |
| C4 自标注 | `docs/design/prototype_audit.md:97` |
| ALIGN-06 / E2 / E3 | `01-requirements.md:104`、`prototype_audit.md:115-116` |
| 视觉红线 | `docs/design/design_system.md:21-24`（四大原则）、`:66-75`（强语义色约束） |

---

**版本**

| 版本 | 日期 | 内容 | 作者 |
|------|------|------|------|
| 1.0 | 2026-09-10 | Phase 2 交付：令牌审计（14 缺口）+ 三态对比度实测（58 组，16 组不达标）+ 强化令牌规格（三态全表）+ 3 个视觉方向候选（A/B/C）+ 对比表与推荐 | 设计系统专家 彩格调（Cai） |



