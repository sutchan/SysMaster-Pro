# SysMaster-Pro 原型优化 · 设计需求摘要（Phase 1）

> 阶段：需求发现（Phase 1）
> 产出人：需求发现分析师 许明需（Xu）
> 日期：2026-09-10
> 权威事实源：`pubspec.yaml`（版本）、`docs/design/prototype/`（原型现状）、`lib/`（Flutter 现状）、`docs/design/`、`openspec/specs/`
> 方法：全部结论以实际读取文件为证，证据统一标注 `文件:行号`；未经实查的推断一律不写入。

---

## 1. 需求五要素

### 1.1 场景（Surface）

**Windows 桌面应用高保真交互原型（HTML/CSS/JS 静态实现）**，非可运行产品代码。

| 维度 | 现状事实 | 证据 |
|------|----------|------|
| 载体 | 单页 HTML + 外链 CSS/JS，15 个 `<section class="screen">`，`data-theme` 驱动主题 | `docs/design/prototype/prototype.html:1`、`docs/design/prototype/prototype.html:258-1087`（15 处 `id="screen-*"`） |
| 技术栈 | Tailwind CDN + Lucide（`unpkg.com/lucide@latest`）+ Chart.js 4.4.1 | `docs/design/prototype/prototype.html:10`、`docs/design/prototype/prototype.html:13`、`docs/design/prototype/prototype.html:16` |
| 样式分层 | tokens / components / layout / overlays 四文件 | `docs/design/prototype/css/{tokens,components,layout,overlays}.css` |
| 逻辑分层 | data / tables / interactions / charts / app 五文件 | `docs/design/prototype/js/{data,tables,interactions,charts,app}.js` |
| 规范页 | `docs/design/prototype/wireframes.html`，24 节组件库规范 | `docs/design/prototype/wireframes.html`（`<h2>`/section 计数 24） |
| 目标形态 | 桌面应用外壳：自绘标题栏 + 窗口控制 + 左侧导航 + 主内容区 | `docs/design/prototype/prototype.html:95`、`docs/design/prototype/prototype.html:107`、`docs/design/prototype/prototype.html:196` |

**场景结论**：原型是「产品评审用高保真交互演示」，评审价值取决于三件事——**屏幕覆盖度、交互可信度（无死控件）、数据自洽性**。这三项正是本次优化的主战场。

### 1.2 受众（Audience）

双群体、双模式（简单版 / 专家版），模式由原型 `data-mode` 与 Flutter `kCoreRoutesInSimpleMode` 双向控制。

| 群体 | 特征 | 模式 | 核心诉求 | 现状证据 |
|------|------|------|----------|----------|
| 普通用户 | 不懂技术、怕误操作 | 简单版（各 8 项） | 一眼看懂健康状态、一键操作、明确后果 | 原型 simple 项 8 个：`prototype.html:113,128,131,134,137,140,143,165`；Flutter：`lib/models/navigation_defaults.dart:5-14` |
| 运维 / 高级用户 | 要细节、要可追溯 | 专家版（全部屏） | 进程/网络/日志/计划任务、可对比数据、可导出 | 原型 `data-expert-only="true"` 7 屏：`prototype.html:553,628,972,1013,1029,1042,1087` |

**诉求差异带来的设计约束（关键）**：
1. 同一份数据要服务两种阅读深度 → 需要「总览 → 钻取」的显式层级，而非两组平行页面（见 IA-04）。
2. 简单版必须隐藏复杂度但不能隐藏**后果** → 破坏性操作在两种模式下都要有确认与结果反馈（见 IX 组）。
3. 高级用户依赖「数值可信」→ 同一指标跨屏必须同值（当前存在 87 vs 72 等矛盾，见 ALIGN-05）。

### 1.3 调性（Tone）

**当前调性（由实现归纳，非推测）**：Windows Fluent / WinUI 桌面风。

| 调性要素 | 现状实现 | 证据 |
|----------|----------|------|
| 桌面外壳语言 | Fluent 标题栏、窗口控制按钮、圆角标题按钮、Fluent 导航栏（`nav-pane`） | `docs/design/prototype/prototype.html:95-161`、`css/layout.css` |
| 字体栈 | UI：Inter → system-ui → Segoe UI → PingFang SC / Microsoft YaHei；等宽：JetBrains Mono → Consolas | `docs/design/prototype/prototype.html:69-71` |
| 色板 | HSL 语义色（primary/success/warning/destructive/info），品牌三色渐变仅用于 Logo/CTA | `css/tokens.css:14,41-43`、`css/tokens.css:157-158` |
| 信息密度 | 数据密集型卡片网格 + 表格 + 图表（Chart.js 4 图） | `prototype.html:305-368`、`prototype.html:602-624` |
| 动效 | fade-in / slide-in-right / pulse-ring 关键帧，`prefers-reduced-motion` 已降级 | `prototype.html:73-84`、`css/layout.css:302-303`、`css/overlays.css:53` |
| 视觉红线 | 单页强语义色 ≤ 3、卡片默认无阴影、禁用无意义渐变 | `docs/design/design_system.md:22`（表格 1.1 极简原则） |

**可进化空间（不改调性根基，只提升质感与可信度）**：
- 层次：卡片与页面背景同色阶，靠 `border` 分隔，视觉纵深不足（`css/components.css` 中卡片默认 `box-shadow: none`，仅 hover 加深）。
- 密度节奏：各屏栅格列数在 2/3/4/5 之间摆动（`prototype.html:305`、`:567`、`:602`、`:696`、`:933`），缺少统一版式模板。
- 主题表达：三态（light/dark/contrast）在原型已实现，在 Flutter 侧缺失（见 ALIGN-06）。
- 桌面细节：窗口控制仅剩关闭按钮（`prototype.html:97-100` 注释明确"最小/最大化已在 UI 简化中移除"）。

### 1.4 品牌上下文（Brand Context）

**自有设计系统「SysMaster」，无外部品牌需提取。**

| 项 | 结论 | 证据 |
|----|------|------|
| 令牌唯一来源 | `docs/design/prototype/css/tokens.css` 的 `:root`（HSL 三元组） | `css/tokens.css:7-62`；`docs/design/design_system.md:7` 明确"权威素材：tokens.css" |
| 主题态 | 亮色（`:root`）/ 暗色（`[data-theme="dark"]`）/ 高对比（`[data-theme="contrast"]`）三态 | `css/tokens.css:7`、`css/tokens.css:64`、`css/tokens.css:93` |
| 品牌标记 | 六边形品牌 SVG + 三色渐变；Flutter 侧有 `brand_mark.dart` | `prototype.html:38-44`、`lib/widgets/brand_mark.dart` |
| 令牌纪律 | 原型 CSS/HTML 基本零硬编码色（`#hex` 计数：components/layout/overlays/tokens/html 均为 0~1） | `grep -c "#[0-9a-fA-F]{3,6}" docs/design/prototype/css/*.css docs/design/prototype/prototype.html` |
| 落库 | 设计系统 / 组件库 / 交互标准三篇 264+314+172 行 | `docs/design/design_system.md`、`component_library.md`、`interaction_standards.md` |

**品牌侧主要债务**：文档版本与实现互不同步（`design_system.md:3` 文档版本 **1.8.89**，`:5` 却写"对应原型 **v1.7.2**"），且高对比主题至今**未写入** `design_system.md`（详见 ALIGN-06）。

### 1.5 规模（Scale）

| 项 | 现状 | 目标 |
|----|------|------|
| 原型屏幕 | **15 屏**（`prototype.html` 15 处 `id="screen-*"`） | **19 屏**＝15 + 补齐 4（C 盘清理 / 性能优化 / 清理历史 / 关于），或按合并方案收敛为 **17 屏**（见待决问题 Q2） |
| 导航项 | 13 可用 + 1 隐藏（组件库仅命令面板）；3 组 | 需与 Flutter 18 项口径统一（见 IA-01/02/03） |
| Flutter 屏幕 | **18 个路由屏**（`lib/main.dart:397-434` 的 18 个 `case`） | 与原型一一映射，缺口清零 |
| 三态主题 | 原型 3 态 × 19 屏 | Flutter 需补齐 contrast 或明确降级策略 |
| 响应式 | 原型 4 断点、≤768 有 Drawer + 汉堡；Flutter 无 Drawer | 断点策略需一次性拍板（见待决问题 Q5） |
| 跨屏一致性要求 | 同指标同值、同组件同形、同操作同反馈 | 是本次验收的硬指标（映射表 + 数据自洽清单双校验） |

---

## 2. 优化需求清单

> 优先级定义（沿用团队约定）：
> **P0** = 阻断评审可信度或明显缺陷（死按钮/死控件、版本源不一致、数据自相矛盾）；
> **P1** = 明确可用性 / 一致性问题；**P2** = 打磨与增强。
> 标注「回归」= 上一轮 `docs/design/prototype_audit.md` 已标记修复，但实查发现**未落地或再次失效**。

### 重点① 对齐漂移（ALIGN）

| 编号 | 问题 | 证据（实查） | 影响 | 建议措施 | 优先级 |
|------|------|--------------|------|----------|--------|
| ALIGN-01 | **版本源仍为多值并存**（至少 7 个不同版本值）。原型运行时显示 `1.8.29`，静态标注却是 `1.8.78`；Flutter「关于」页硬编码 `1.8.78`，而 `pubspec.yaml` 已 `1.8.112` | `pubspec.yaml:2` = 1.8.112；`docs/design/prototype/js/app.js:10` = `'1.8.29'`（运行期覆写徽标/页脚 `app.js:256-257`）；`docs/design/prototype/prototype.html:7,107,1249,1352` = v1.8.78；`js/data.js:3`、`css/tokens.css:3`、`css/layout.css:3` = 1.8.29；`js/interactions.js:3`、`js/charts.js:3`、`css/components.css:3` = 1.8.28；`css/overlays.css:3` = 1.8.24；`js/tables.js:3` = 1.8.15；`lib/screens/about_screen.dart:16` = `'1.8.78'`；`docs/design/design_system.md:3` = 1.8.89、`:5` = "对应原型 v1.7.2" | 评审无法溯源；用户可见版本与真实版本差 83 个版本；同一文档内自相矛盾 | 建立单一版本源：以 `pubspec.yaml` 为权威，构建期注入原型徽标/页脚与 About 页；各文件头注释版本改为**生成物**而非手写；`design_system.md` 的"对应原型"改为动态描述或去掉 | **P0（回归 E1）** |
| ALIGN-02 | **原型缺 4 个屏**：C 盘清理、性能优化、清理历史、独立「关于」屏（现为弹层） | Flutter 有屏：`lib/screens/c_drive_cleaner_screen.dart:18`（route `/c-drive-cleaner`，`main.dart:425`）、`performance_optimizer_screen.dart:12`（`/performance-optimizer`，`main.dart:417`）、`cleanup_history_screen.dart:11`（`/cleanup-history`，`main.dart:419`）、`about_screen.dart:7`（`/about`，`main.dart:431`）；原型侧对应位置仅有 toast 占位 `prototype.html:804`（历史）、弹层 `prototype.html:1338`（关于）；原型无「性能优化」「C 盘清理」任何 section | 原型无法评审这 4 项功能；Flutter 已上线能力在评审中「不存在」 | 新增 4 屏（或按待决问题 Q2/Q3 合并后新增），并同步导航与命令面板 | **P1** |
| ALIGN-03 | **Flutter 缺屏（反向缺口）**：原型 `screen-system-clean`（临时文件/缓存/回收站/旧日志）在 Flutter 无对应界面 | 原型：`prototype.html:797-831`（可清理项 + 预计释放 12.4 GB）；Flutter：`SystemCleaner` 模块存在但**仅被一处引用**——`lib/modules/system_optimizer.dart:13`，`lib/screens/`、`lib/widgets/` 内无任何引用（`grep -rn "system_cleaner" lib/` 全仓仅 1 处非自身命中） | 原型展示的核心清理能力在产品端无入口，评审结论无法落地 | 二选一：(a) Flutter 新增系统清理屏；(b) 明确其已被 `/c-drive-cleaner` 取代并在原型合并删除该屏（推荐 b，见 Q2） | **P1** |
| ALIGN-04 | **屏幕标识命名不一致（6 处）**，无法做自动化交叉校验 | 原型 `screen-disk`（`prototype.html:751`）vs `Key('screen-disk-management')`（`disk_management_screen.dart:65`）；`screen-maintenance`（`:1029`）vs `screen-maintenance-task`（`maintenance_task_screen.dart:63`）；`screen-scheduled-tasks`（`:1013`）vs `screen-scheduled-task`（`scheduled_task_screen.dart:102`）；`screen-components`（`:1087`）vs `screen-component-showcase`（`component_showcase_screen.dart:23`）；`screen-logs`（`:1042`）vs route `/log-viewer`（`main.dart:428`）；`screen-system-clean`（`:797`）vs `screen-c-drive-cleaner`（`c_drive_cleaner_screen.dart:76`） | 双端映射靠人肉记忆，评审与回归易错 | 立一份唯一 screen-id 字典（原型 id = Flutter Key = 导航 id），6 处改名对齐；Flutter 侧 `Key('screen-*')` 建议由常量集中声明 | **P1** |
| ALIGN-05 | **数据自相矛盾（同屏 + 跨屏）**：① 侧栏健康度 **87** vs 仪表盘健康分 **72**（同一页面）；② 启动耗时 **18.4s** vs 仪表盘 **42 秒**；③ 启动项「已启用 12 + 已禁用 8 = 20」但表格只有 **8** 行 | 侧栏 `prototype.html:235-236`（87）；仪表盘 `prototype.html:284`（`id="scoreNum"`=72）；优化后 JS 改为 90（`js/interactions.js:225,227`），而侧栏静态值**无 id 可更新**（`prototype.html:230-238`）；启动耗时 `prototype.html:936`（18.4s）vs `prototype.html:295`（42 秒）；启动项统计 `prototype.html:940,944`（12/8）vs `js/data.js:32-41`（8 行）；通知条又写"上升至 87" `js/data.js:190` | 高级用户第一时间发现数字打架，评审可信度直接受损 | 抽一份 `MOCK_METRICS` 单值源（健康分/启动耗时/启动项计数），所有屏引用同一常量；侧栏健康卡加 `id` 并在优化流程中同步更新；启动项统计改为由 `MOCK_STARTUPS` 派生 | **P0（部分回归 D3）** |
| ALIGN-06 | **主题三态定义冲突 + 文档未落地**：原型为 light→dark→contrast 三态循环，Flutter 为 light/dark/**system**；`contrast` 至今未写入 `design_system.md` | 原型循环 `js/app.js:44-50`、contrast 令牌 `css/tokens.css:93-99`；Flutter 选项 `lib/screens/settings/appearance_settings.dart:146-162`（Light/Dark/Follow System）、默认 `lib/models/app_settings.dart:106` = `'system'`；`grep -rln "contrast" docs/` 仅命中 `prototype_audit.md`（即设计文档内仍无 contrast） | 三态口径不同意味着同一设置项语义不同；高对比（无障碍）能力在 Flutter 端丢失 | 定义唯一三态：建议 `light / dark / contrast`（原型为准），Flutter 增加 contrast 主题并保留 system 作为第四项或改由系统跟随开关承载；`design_system.md §2` 补 contrast 令牌表与适用场景 | **P1（回归 E2/E3）** |
| ALIGN-07 | **openspec 与实现脱节**：3 篇 planned spec 仍写"原型屏幕：待定"，但 Flutter 仪表盘已出现与 `ai-recommend` 目标高度重合的组件 | `openspec/specs/ai-recommend/spec.md:5-6`、`plugin-system/spec.md:5-6`、`remote-monitor/spec.md:5-6` 均为"待定"；实现侧 `lib/screens/dashboard/dashboard_score_card.dart:5-20`（综合健康分算法）、`dashboard_suggestions.dart:5-16`（动态建议 + 跳转） | 路线图与实现不同步，后续开发无 spec 可依 | `ai-recommend` spec 补写已实现部分（健康分 + 建议）并标注剩余范围；`plugin-system`/`remote-monitor` 明确"无原型屏幕，本期不做" | **P2** |
| ALIGN-08 | **演示数据标注重复**：页面级"演示数据"chip 由 JS 注入全部 15 屏，仪表盘内又硬编码 4 处卡片级"演示"tag | 注入逻辑 `js/app.js:235-247`（对每个 `.screen` 的 `h1` 后插入 chip）、`js/app.js:253` 调用；15 屏均有 `h1`（`prototype.html:261,557,631,687,754,800,835,877,927,976,1017,1033,1046,1078,1089`）；重复标注 `prototype.html:312,328,344,360` | 首屏出现"演示数据 + 演示"双重标注，视觉噪音 | 二选一：删除卡片级 `demo-tag`，或改为卡片级细标 + 页面级水印不重复；同时统一 chip 文案 | **P2** |
| ALIGN-09 | **规范页版本再次漂移**：`wireframes.html` 停在 v1.8.29，与 docs 1.8.89、原型 1.8.78 三方不同步 | `docs/design/prototype/wireframes.html:106`（badge `v1.8.29`） | 三份"规范"互相打架 | 与 ALIGN-01 合并处理（单一版本源） | **P2** |

### 重点② 交互闭环与状态完备（IX）

| 编号 | 问题 | 证据（实查） | 影响 | 建议措施 | 优先级 |
|------|------|--------------|------|----------|--------|
| IX-01 | **仍有占位 / 无处理器控件**（死按钮残留）：① 系统清理「历史」→ `toast('历史清理记录（演示）')`；② 仪表盘「导出报告」→ `toast('已生成系统健康报告（演示）')`；③ 组件库空态「重置筛选」**无任何处理器**；④ 仪表盘趋势「1/6/24 小时」tab 有 `data-range` 但 JS **零引用** | ① `prototype.html:804`；② `prototype.html:300`；③ `prototype.html:1216`（`<button class="btn btn-outline btn-sm focus-ring mt-1">重置筛选</button>` 无 onclick/无 id）；④ `prototype.html:446-450`，`grep "data-range" docs/design/prototype/js/*.js` **无命中** | 评审以"高保真交互"为前提，点下去只有演示提示或完全无响应即判定为未实现 | ①接清理历史屏（ALIGN-02）；②导出走真实下载/或明示"待实现"灰态；③补空态重置逻辑；④实现时间范围切换（重绘图表）或移除 tab | **P0（回归 B1「0 孤儿按钮」）** |
| IX-02 | **伪完成反馈 / 缺执行中状态**：仪表盘快捷操作直接宣告结果且无过程；「正在扫描系统…」永不收尾 | `prototype.html:379`（`toast('内存清理已完成，释放 1.42 GB')` 但未跳转内存清理屏、无进度）；`prototype.html:389`（`toast('正在扫描系统…')` 无完成态）；`prototype.html:404,409`（直接声称"已生成维护报告"/"备份已启动"）；仪表盘建议卡 `prototype.html:485`（"一键清理"同样直报完成）；对比：优化流程已有 5 步进度（`js/interactions.js:182-227`） | 用户无法判断操作是否生效，且与优化页的真实闭环体验割裂 | 统一"执行中（进度/骨架）→ 完成（结果卡 + Toast + 写日志）/ 失败"三段式；快捷操作要么跳转到对应屏执行，要么就地弹进度 | **P0** |
| IX-03 | **死开关：14 个设置开关中仅 2 个接线**；启动项 / 计划任务开关同样无接线 | 设置渲染 `js/tables.js:238-256`；仅 `ui-mode`（`:258-262`）与 `dark-mode`（`:263-267`）有 `addEventListener('change')`；其余 12 项（动态效果/紧凑模式/每日自动扫描/空闲时深度清理/清理前确认/保留还原点/自动更新/参与预览计划/发送匿名数据/模糊敏感路径/阻止可疑启动项/记录操作审计，`js/data.js:92-118`）无监听；启动项开关 `js/tables.js:169`、计划任务开关 `:200` 亦无监听 | 评审点开关无效，判定"设置页是壳" | 全部开关接线（至少给出可见状态反馈）：紧凑模式接 `compact` 类、动态效果接动效开关、清理前确认接 confirm 策略 | **P0** |
| IX-04 | **空态仅存在于组件库演示**，真实列表页全部无空态 | 空态唯一实现：`prototype.html:1210-1216`（组件库"暂无匹配记录"）；真实列表页：进程表 `:909`（`id="processBody"`）、日志列表 `:1070`、启动项 `:965`、计划任务 `:1024`、维护 `:1038`、通知列表 `:1313` 均无空态分支；规范要求见 `docs/design/interaction_standards.md`（空状态节） | 搜索无结果 / 数据为空时页面出现"空白卡"，体验断裂（回归 D5 部分） | 抽出统一空态组件（图标 + 标题 + 说明 + 主操作），接入 6 个列表；搜索类空态带"清除筛选"动作 | **P1（回归 D5）** |
| IX-05 | **错误态完全缺失**：原型无任何失败/异常视图（Flutter 已有） | 原型：`grep` 未发现错误态结构（error 仅出现在日志筛选 tab `prototype.html:1061`）；Flutter 对照实现：`lib/screens/system_optimization_screen.dart:180-207`（错误卡 + 重试）、`lib/screens/c_drive_cleaner_screen.dart:42-48`（失败 Toast） | 评审看不到失败路径，交互完备性无法评估 | 补统一错误态组件（内联错误卡 + 重试 + "详情见日志"），至少在仪表盘/清理/优化/日志 4 处演示失败分支 | **P1** |
| IX-06 | **键盘可达性不完整**：导航项可 Tab 但不可 Enter/Space 激活；Esc 仅在命令面板内处理；表格行无键盘选择模型 | 导航项 `tabindex="0"`（`prototype.html:113-167`）但未见 Enter/Space 处理；全局 keydown 处理 `js/interactions.js:96`（仅 Esc/Ctrl+K 等，且 cmdk 内独立处理 `:500-505`）；表格行仅 checkbox `onchange`（`js/tables.js:67`），无 `aria-selected`/方向键；规范要求 Esc 关闭 Dialog/Drawer/Menu/Tooltip/命令面板（`docs/design/interaction_standards.md:100`） | 键盘用户无法完成核心操作；评审的无障碍项不达标 | 导航项补 Enter/Space 激活 + `role="button"`/方向键移动；统一 Esc 关闭栈；表格行补 `aria-selected`、`↑↓` 移动、`Space` 勾选 | **P1** |
| IX-07 | **二次确认覆盖不完整**：原型已全量覆盖，Flutter 只在部分破坏性操作接线 | 原型 `confirmDialog`（`js/interactions.js:113`）覆盖：结束进程 `:127-128`、深度清理 `:130-131`、磁盘清理推荐 `:143-144`、系统清理 `:150-151`、清空日志 `:168-169`、一键应用推荐 `:176-177`、单项优化 `:259`、批量结束 `:290`；Flutter：`showSysConfirm`（`lib/widgets/dialogs/confirm_dialog.dart:22`，注释明确"焦点默认落在取消"）**全仓仅 1 处调用**——`lib/screens/process_manager_screen.dart:42`，另有日志清空专用确认 `lib/screens/log_viewer/log_clear_dialog.dart:1-8`；而 **C 盘清理执行**（`c_drive_cleaner_screen.dart:51-68` 直接 `provider.startCleanup()`）与**一键应用全部优化**（`system_optimization_screen.dart:80-95` 直接 `applyAllOptimizationSuggestions()`）**无二次确认** | 清理/优化属破坏性操作，产品端误点即生效；原型与产品端行为分叉 | Flutter 在清理执行与一键优化前接入 `showSysConfirm(destructive: true)`；原型侧确认弹窗焦点默认"取消"需在双端固化并纳入验收 | **P1** |
| IX-08 | **加载/骨架态覆盖不均**：仅仪表盘有"模拟加载"与骨架演示，其他屏无加载态 | 仪表盘 `prototype.html:269`（`toggleSkeletonDemo()`）；骨架组件仅组件库演示 `prototype.html:1199-1206`；其余屏（内存/磁盘/清理/优化/进程/日志/网络/计划/维护）无加载分支 | 数据加载中的界面表现不可评审 | 为 6 个数据屏补骨架/加载态（与 Flutter `SysSkeleton` 对齐，见 `lib/widgets/skeleton.dart`） | **P1** |
| IX-09 | **向导/表单类交互缺校验与步骤**：「新任务」「添加启动项」「编辑任务」仅有 toast 占位，无表单 | `prototype.html:1020`（`openNewTask()`）、`prototype.html:930`（`addStartup()`）、`js/tables.js:200`（`toast('编辑任务：…（演示）')`） | 高级用户核心工作流（新建计划任务）无法评审 | 补轻量表单弹层（字段 + 校验 + 提交反馈），至少覆盖「新任务」一条 | **P2** |

### 重点③-A 视觉方向候选需求（Phase 2 定向回应）

> 用户明确：视觉方向**尚未拍板**，要求设计系统专家先提 2-3 个候选，看过对比再定。以下为本阶段归纳的**约束条件**，供候选方案设计时逐条满足。

| 编号 | 需求 | 证据/理由 | 优先级 |
|------|------|-----------|--------|
| VIS-D1 | 候选方案必须能覆盖 **19 屏（或合并后 17 屏）× 三态主题**，并在候选对比稿中给出至少 3 种屏型的样例（总览/表格密集/图表密集） | 屏数与三态：`prototype.html` 15 处 section + `css/tokens.css:7,64,93` | **P1** |
| VIS-D2 | 候选必须就 **Fluent/WinUI 原生感的保留程度**做出明确表态（当前调性锚点为 Fluent：标题栏/导航栏/窗口控制，见 `prototype.html:95-161`） | 现状调性归纳（§1.3） | **P1** |
| VIS-D3 | 候选需给出**品牌表达策略**：现有三色渐变（`css/tokens.css:41-43,157-158`）是否收缩、是否仅限 Logo/CTA | `docs/design/design_system.md:22`（禁用无意义渐变） | **P1** |
| VIS-D4 | 候选需回答**「报警感」控制策略**：健康度/指标卡如何在不超 3 种强语义色的前提下表达严重度 | `design_system.md:22`；当前仪表盘已收敛为 中性+warning+destructive（`prototype.html:316,332,348`） | **P1** |
| VIS-D5 | 候选需附带**密度与节奏规范**（卡片内距、栅格列数、标题字号层级），并说明与现有"紧凑密度层"的关系 | 密度层：`css/layout.css:325`（v1.8.29 紧凑层）；列数摆动：`prototype.html:305,567,602,696,933` | **P1** |
| VIS-D6 | 候选需覆盖**暗色与高对比两态**的对比度验证方法（至少给关键文字的对比度结论） | `docs/design/prototype_audit.md:97`（C4 自标注"暗色需复核 AA"）；contrast 令牌 `css/tokens.css:93-99` | **P1** |
| VIS-D7 | 候选需给出**微交互清单**（hover/focus/按压/进度/骨架/成功失败反馈的时长与曲线），并与 `prefers-reduced-motion` 降级策略一致 | 现有动效 `prototype.html:73-84`、降级 `css/layout.css:302-303` | **P2** |

### 重点③-B 视觉打磨执行项（VIS）

| 编号 | 问题 | 证据（实查） | 影响 | 建议措施 | 优先级 |
|------|------|--------------|------|----------|--------|
| VIS-01 | **紧凑模式是死开关，密度层无法验证**：CSS 有紧凑密度层，设置里有开关，但 JS 无接线 | CSS `css/layout.css:325`（紧凑密度层 v1.8.29）；设置项 `js/data.js:95`（紧凑模式）；`grep "compact" docs/design/prototype/js/*.js` 仅命中 data.js 该项，无实现 | 无法对比"标准/紧凑"两态，密度优化缺验收手段 | 接 `compact` 类到根元素并实现两态切换（与 IX-03 合并处理） | **P1** |
| VIS-02 | **卡片层次偏平**：卡片默认无阴影、与背景同色阶，仅靠 1px 边框分层 | `docs/design/design_system.md:22`（"卡片默认无阴影，仅 hover 加深"）；`css/components.css` 卡片样式；仪表盘 4 卡 `prototype.html:307,323,339,355` | 长时间浏览数据屏时层次疲劳，重点卡不突出 | 引入"表面层级"（surface-1/2/3 + 边框色阶 + 极轻阴影），异常/目标卡用 `section-bar` 强调（已有 `prototype.html:375,443` 可复用） | **P2** |
| VIS-03 | **间距与栅格节奏未模板化**：同层级页面的列数/间距在 2/3/4/5 之间摆动 | `prototype.html:305`（4 列指标）、`:567`（4 列）、`:602`（2 列）、`:696`（3 列）、`:933`（4 列）、`:982`（3 列） | 页面切换时"重心"漂移，整体专业感受损 | 定义 3 套版式模板（总览 4 卡+主图；列表 工具栏+表；详情 主+侧）并逐页套用 | **P2** |
| VIS-04 | **外部 CDN 依赖导致离线不可用、版本漂移** | `prototype.html:10`（tailwind CDN）、`:13`（`lucide@latest` 无锁版本）、`:16`（Chart.js 4.4.1 锁定） | 评审环境无外网时原型直接不可用；`@latest` 随时可能破坏图标名 | 锁定全部依赖版本；将 3 个库本地化到 `docs/design/prototype/vendor/`；`prefers-reduced-motion` 与图表降级需在无网时同样成立 | **P2** |
| VIS-05 | **桌面外壳缺标准窗口控件**：仅保留关闭按钮 | `prototype.html:97-100`（注释："最小/最大化已在 UI 简化中移除"）；对比 Flutter 真实窗口管理 `lib/main.dart:66-98`（含窗口状态持久化 `window_state_service.dart`） | 桌面应用原型"不像桌面应用"，且与产品端行为不一致 | 恢复最小化/最大化/还原三按钮（可为纯视觉态），体现窗口状态持久化 | **P2** |
| VIS-06 | **占位身份信息**：标题栏展示虚构用户"Liam Chen / 系统管理员"，产品端无用户体系 | `prototype.html:89-95`（头像 + 姓名 + 角色）；`grep` Flutter 无对应用户组件 | 评审可能误判存在账号体系 | 改为中性"本机用户"或不显示身份区，避免暗示不存在的功能 | **P2** |
| VIS-07 | **可访问性细节待补**：canvas 图表仅有 `aria-label`、无数据表替代；焦点环依赖 `focus-ring` 类 | 图表 `prototype.html:616,622,745,985`（`role="img"` + `aria-label`）；`focus-ring` 见 `docs/design/design_system.md:22`（3px ring） | 读屏用户拿不到图表数据 | 为 4 个图表补 `<table>` 摘要（可用 `sr-only`）+ 图表摘要文案 | **P2** |

### 重点④ 信息架构调整（IA）

| 编号 | 问题 | 证据（实查） | 影响 | 建议措施 | 优先级 |
|------|------|--------------|------|----------|--------|
| IA-01 | **导航分组语义漂移**：Flutter 把 5 个"工具页"塞进"监控中心"组，且代码注释声称与原型一致，实际不一致 | Flutter 分组定义 `lib/models/navigation_defaults.dart:17-22`（monitoring=监控中心 / tools=系统工具 / settings=日志与设置 / other=其他），实际归入 `monitoring` 的 8 项含 内存清理/磁盘分析/系统清理/系统优化/性能优化（`:58-102`）；注释 `navigation_defaults.dart:26` 写"分组与原型一致：监控中心 / 系统工具 / 日志与设置"，而原型实为 **概览 / 优化工具 / 管理 & 设置**（`prototype.html:109,124,149`） | 侧栏语义与注释双错，用户找不到"磁盘分析"这类工具 | 以语义正确为准重建 3 组（如：概览 / 优化与清理 / 监控与运维 / 日志与设置），并同步原型与 Flutter；注释改为引用唯一分组常量 | **P1** |
| IA-02 | **简单版可见集合不一致**：两边都是 8 项但成员不同 | 原型 simple 8 项：`prototype.html:113,128,131,134,137,140,143,165`（含 系统清理，无 性能优化）；Flutter `lib/models/navigation_defaults.dart:5-14`（含 `performance-optimizer`，**无** `c-drive-cleaner`） | 同一"简单版"在原型与产品端内容不同，评审结论不可迁移 | 定义唯一 simple 集合常量（建议：仪表盘/内存清理/存储清理/系统优化/进程/启动项/日志与设置/应用设置），双端引用 | **P1** |
| IA-03 | **组件库入口可见性不一致**：原型刻意移出导航（仅专家版命令面板可达），Flutter 侧栏可见并新造"其他"分组 | 原型：导航无组件库（`prototype.html:113-167` 仅 14 项），命令面板条目带注释"组件库为开发者/设计校验页，仅在专家版命令面板可达（A1/A2：移出终端用户左导航）"（`js/data.js:181-182`）；Flutter：`navigation_defaults.dart:187-195`（id `component_showcase`，`visible: true`，`group: 'other'`） | 终端用户导航出现开发向页面，产品边界混淆（回归 A1） | 收敛为一种：建议原型做法（移出产品导航）——Flutter 侧 `visible: false` 并去掉 `other` 分组，改为设置内"调试/关于"入口或命令面板 | **P1（回归 A1）** |
| IA-04 | **「总览 → 钻取」层级未落到导航语义**：性能监控实质是仪表盘细粒度视图，但两者仍并列；产品端无面包屑、无返回概览 | 原型已加关系说明与返回按钮：`prototype.html:558`（"仪表盘的实时细节视图：…"）、`:561`（"返回概览"按钮），但仍为并列导航项（`:116` vs `:113`）；Flutter 侧无任何面包屑（`grep -rn "breadcrumb" lib/` 无命中），仅 AppBar 标题（如 `performance_monitor_screen.dart:46-48`） | 普通用户困惑"该看哪个"，高级用户缺少钻取路径感 | 在总览屏给出明确钻取入口（指标卡 → 对应监控细节），监控屏保留返回与面包屑；导航分组中把"性能监控/系统信息"呈现为仪表盘的子级（缩进或副标题） | **P1** |
| IA-05 | **优化/清理入口膨胀至 6 个**：原型 4 个并列（内存/磁盘/系统清理/系统优化），产品端再增 性能优化 + C 盘清理 | 原型并列项：`prototype.html:128,131,134,137`；Flutter 追加：`navigation_defaults.dart:94-102`（performance_optimizer）、`:76-84`（c_drive_cleaner，标题却复用"系统清理"）；l10n 中两词条并存 `lib/l10n/app_zh.arb:27`（C盘清理）、`:253`（系统清理） | 新手选择焦虑；且 Flutter 侧"系统清理"标题指向 C 盘清理路由，语义错位 | 归并为「优化中心」（建议中心 + 分类入口）与「清理中心」（系统清理 + 磁盘清理 + 历史），原型给出归并后的 IA（见待决问题 Q3） | **P1** |
| IA-06 | **面包屑覆盖不足**：原型仅 5/15 屏有；Flutter 全缺；规范要求的组件文件不存在 | 原型有面包屑的屏：`prototype.html:556,975,1016,1032,1045`（性能监控/网络/计划任务/维护/日志）；Flutter `grep -rn "breadcrumb" lib/` 无命中；规范要求"二级及以下视图在 `CustomAppBar`（`lib/widgets/custom_app_bar.dart`）左侧显示面包屑"（`docs/design/interaction_standards.md:71`），而该文件**不存在**（`ls lib/widgets | grep app_bar` 无结果） | 规范与实现脱节；深层页面无法判断位置 | 原型补齐所有二级屏面包屑（含清理/优化/进程/启动项/设置）；Flutter 新建 `custom_app_bar.dart` 并接入面包屑；同步文档 | **P1** |
| IA-07 | **移动端 Drawer 双端不一致**：原型已实现（≤768 汉堡 + 抽屉 + 遮罩），Flutter 完全无 Drawer，且规范要求存在 | 原型：汉堡按钮 `prototype.html:64`（`toggleNavDrawer()`）、遮罩 `prototype.html:193`、实现 `js/app.js:220-231`；规范：移动端 SideNav 转 Drawer（`interaction_standards.md:69`）、断点表 `:126`；Flutter：`grep -rn "Drawer" lib/` 无命中，`main_layout.dart` 仅 `Row` + `SideNavigation`（`:25-30`，`showSideNavOnMobile: false`） | 窄窗/小屏下产品端无法导航，原型与产品行为分叉 | 先拍板断点策略（见待决问题 Q5）：若保留移动/窄窗形态，Flutter 补 Drawer + `showSideNavOnMobile` 逻辑；若为纯桌面，则两处同步删除该断点承诺并改文档 | **P1** |
| IA-08 | **「关于 / 设置」入口形态不一致**：原型页脚按钮 + 弹层；Flutter 独立屏 + `visible:false` 隐藏项 | 原型：页脚按钮 `prototype.html:241-246`（`openAbout()`）、关于弹层 `:1338-1357`、实现 `js/interactions.js:395-403`；Flutter：`/about` 独立屏 `main.dart:431`、`about_screen.dart:7`，导航项 `navigation_defaults.dart:177-185`（`visible: false`） | 同一入口两种心智模型；隐藏项还会造成"页面存在但无处进入" | 二选一：关于保留弹层（则原型无需新增屏）或升级为独立屏（则 Flutter 需给可见入口，如设置页内"关于"卡片） | **P2** |
| IA-09 | **通知中心双端不一致**：原型有通知抽屉（未读角标 3 → 已读/跳转），Flutter 无 | 原型：铃铛 `prototype.html:126-130`（badge 3）、抽屉 `:1307-1313`、数据 `js/data.js:187-191`、未读角标更新 `js/app.js:255`（`updateNotifBadge`）；Flutter：`grep -rn "notification" lib/widgets lib/screens` 仅命中设置页通知偏好（`lib/screens/settings/notification_settings.dart`），无消息中心 | 原型承诺的能力在产品端不存在 | 明确范围：本期保留原型通知中心作为演示（并在 spec 标注 planned），或从原型移除避免过度承诺 | **P2** |

---

## 3. 与 Flutter 端的最小颗粒度映射缺口表

> 映射判定依据：原型 `id="screen-*"`（`docs/design/prototype/prototype.html`）、Flutter 路由→组件映射（`lib/main.dart:397-434`）、Flutter 屏幕 `Key('screen-*')`（各 screen 文件）、导航项定义（`lib/models/navigation_defaults.dart:28-196`）。**逐条实查，无推测。**

| 原型 screen id | 原型行 | Flutter route | Flutter screen 文件 | Flutter Key | 状态 | 处置建议 |
|----------------|--------|---------------|---------------------|-------------|------|----------|
| `screen-dashboard` | `:258` | `/dashboard` | `lib/screens/dashboard/dashboard_screen.dart` | `screen-dashboard`（`:57`） | 已对齐 | 保持；补空态/错误态/钻取入口（IX-04、IA-04） |
| `screen-monitoring` | `:553` | `/performance-monitor` | `lib/screens/performance_monitor_screen.dart` | `screen-monitoring`（`:45`） | 已对齐 | 补面包屑（IA-06）；明确为仪表盘钻取页（IA-04） |
| `screen-system-info` | `:628` | `/system-info` | `lib/screens/system_info_screen.dart` | `screen-system-info`（`:105`） | 已对齐 | 补面包屑 |
| `screen-memory` | `:684` | `/memory-optimizer` | `lib/screens/memory_optimizer_screen.dart` | `screen-memory`（`:55`） | 已对齐 | 级别选择联动主按钮（原型 `:691` vs `:719-739`） |
| `screen-disk` | `:751` | `/disk-management` | `lib/screens/disk_management_screen.dart` | `screen-disk-management`（`:65`） | **命名不一致** | 统一为 `screen-disk`（或双端统一为 `screen-disk-management`） |
| `screen-system-clean` | `:797` | —（无路由） | —（`SystemCleaner` 模块仅被 `lib/modules/system_optimizer.dart:13` 引用，无 UI） | — | **Flutter 缺屏** | 按 Q2 决定：新增系统清理屏，或与 C 盘清理合并为一屏 |
| `screen-optimize` | `:832` | `/system-optimization` | `lib/screens/system_optimization_screen.dart` | `screen-optimize`（`:139`） | 已对齐 | 保持；补失败态演示 |
| `screen-process` | `:874` | `/process-manager` | `lib/screens/process_manager_screen.dart` | `screen-process`（`:72`） | 已对齐 | 补空态 + 键盘选择模型（IX-04、IX-06） |
| `screen-startup` | `:924` | `/startup-manager` | `lib/screens/startup_manager_screen.dart` | `screen-startup`（`:47`） | 已对齐（原型标题"启动项管理" vs 导航"启动项"文案微差） | 统一文案；修数据口径（ALIGN-05） |
| `screen-network` | `:972` | `/network-monitor` | `lib/screens/network_monitor_screen.dart` | `screen-network`（`:63`） | 已对齐 | 补面包屑 |
| `screen-scheduled-tasks` | `:1013` | `/scheduled-task` | `lib/screens/scheduled_task_screen.dart` | `screen-scheduled-task`（`:102`） | **命名不一致**（复数 s） | 统一为 `screen-scheduled-task`（取 Flutter 现状） |
| `screen-maintenance` | `:1029` | `/maintenance-task` | `lib/screens/maintenance_task_screen.dart` | `screen-maintenance-task`（`:63`） | **命名不一致** | 统一；并确认"维护任务"与"计划任务"的边界（当前两者都含周期概念） |
| `screen-logs` | `:1042` | `/log-viewer` | `lib/screens/log_viewer_screen.dart` | `screen-logs`（`:142`） | 已对齐（route 与 Key 命名口径不同） | 保持 Key=`screen-logs`，文档记录 route↔Key 对照 |
| `screen-settings` | `:1075` | `/settings` | `lib/screens/settings_screen.dart` | `screen-settings`（`:34`） | 已对齐（内容差异大：原型 5 组 14 开关 vs Flutter 8 分区含"导航设置"） | 原型补"导航设置"分区；统一分区命名（原型 `js/data.js:91-118` vs `lib/screens/settings/settings_sidebar.dart:21-37`） |
| `screen-components` | `:1087` | `/component-showcase` | `lib/screens/component_showcase_screen.dart` | `screen-component-showcase`（`:23`） | **命名不一致 + 可达性不一致** | 统一命名；可达性按 IA-03 收敛（建议移出产品导航） |
| —（原型缺屏） | — | `/c-drive-cleaner` | `lib/screens/c_drive_cleaner_screen.dart` | `screen-c-drive-cleaner`（`:76`） | **原型缺屏**（且 Flutter 导航标题复用"系统清理" `navigation_defaults.dart:77-80`，与原型 `screen-system-clean` 撞名） | 原型新增"C 盘清理"屏；Flutter 导航标题改为"C盘清理"（与 `lib/l10n/app_zh.arb:27` 一致） |
| —（原型缺屏） | — | `/performance-optimizer` | `lib/screens/performance_optimizer_screen.dart` | `screen-performance-optimizer`（`:37`） | **原型缺屏** | 原型新增"性能优化"屏，或与"系统优化"合并（Q3） |
| —（原型缺屏） | — | `/cleanup-history` | `lib/screens/cleanup_history_screen.dart` | `screen-cleanup-history`（`:59`） | **原型缺屏**（原型仅 `:804` toast 占位） | 原型新增"清理历史"屏；并把 `:804` 死按钮接过去 |
| —（原型为弹层） | `:1338`（overlay） | `/about` | `lib/screens/about_screen.dart` | `screen-about`（`:50`） | **形态不一致** | 按 IA-08 拍板：弹层保留 或 升级独立屏+可见入口 |

**缺口汇总（可直接作为验收清单）**

| 缺口类型 | 数量 | 明细 |
|----------|------|------|
| 已对齐 | 13 | dashboard / monitoring / system-info / memory / optimize / process / startup / network / logs / settings（含 Key 与 route 命名口径差异）+ disk、scheduled-tasks、maintenance 功能等价 |
| 命名不一致 | 4 | disk、scheduled-tasks、maintenance、components |
| 原型缺屏 | 3（+1 形态） | C 盘清理、性能优化、清理历史（+ 关于形态） |
| Flutter 缺屏 | 1 | 系统清理（`screen-system-clean`，`SystemCleaner` 无 UI） |

---

## 4. 待决问题（需用户拍板 · 最多 5 条）

| # | 待决问题 | 备选 | **推荐** | 推荐理由 |
|---|----------|------|----------|----------|
| Q1 | **版本号权威源与展示口径** | A) `pubspec.yaml` 为唯一源，构建注入原型与 About；B) 原型独立版本线（原型x.y.z）；C) 保留现状人工维护 | **A** | 现状 7 个版本值（ALIGN-01）已使评审不可溯源；B 会让"原型版本 vs 应用版本"再次分叉，正是当前问题的成因 |
| Q2 | **「系统清理」与「C 盘清理」是否合并** | A) 保留两屏（系统清理=临时/缓存/回收站；C 盘清理=扫描大文件/重复文件）；B) 合并为「清理中心」一屏 + Tab；C) 删除原型系统清理屏，只保留 C 盘清理 | **B** | Flutter 侧 `SystemCleaner` 无 UI 而 `CDriveCleaner` 已是完整功能（ALIGN-03），合并既能消除 Flutter 缺屏、又避免原型新增无落点的屏；Tab 形式可复用现有"可清理项 + 预计释放"版式 |
| Q3 | **「系统优化」与「性能优化」的关系** | A) 两屏并列（现状）；B) 归一为「优化中心」，屏内分"系统优化/性能优化"两个分组；C) 保留两屏但在导航中呈现为父子 | **B** | 两者能力重叠（建议列表 + 一键应用），Flutter 已有两屏（`system_optimization_screen.dart:97-133` 五步流程 与 `performance_optimizer_screen.dart:60-110` 实时统计+建议），并列会持续放大 IA-05 的选择焦虑 |
| Q4 | **视觉方向候选的选取方式** | A) Phase 2 出 2-3 个风格方向对比稿（同 3 类屏型示例），用户看完再定；B) 先按现有 Fluent 深化，不做方向探索 | **A** | 用户已明确要求"看过对比后再拍板"；候选需同时满足 VIS-D1~D7 约束（含三态主题与密度的可实施性） |
| Q5 | **响应式/断点策略底线** | A) 纯桌面定位：最小窗口 1024×720，取消 ≤768 Drawer 承诺，双端同步删断点；B) 保留窄窗形态：Flutter 补 Drawer，原型保留汉堡；C) 桌面为主、平板折叠栏 + 取消手机态 | **A 或 C（需用户选一个）** | Flutter 以 `window_manager` 设最小尺寸（`lib/main.dart:70-78`、`window_state_service.dart` 的 `minWidth/minHeight`），当前 `grep "Drawer" lib/` 为 0 → 若选 B 需新增实现；若选 A/C，则 `interaction_standards.md:69,126` 的移动断点条目需同步修订，避免文档与实现继续分叉（IA-07） |

---

## 5. 附：证据索引（便于 Phase 2/3 复核）

- 原型屏幕与导航：`docs/design/prototype/prototype.html:113-167`（侧栏 14 项 3 组）、`:258-1087`（15 屏）
- 原型覆盖层：`:1296`（命令面板）、`:1307`（通知中心）、`:1338`（关于）
- 原型脚本：`js/app.js:10`（版本常量）、`:44-50`（主题循环）、`:235-247`（演示数据角标）、`:253-257`（启动注入）
- 原型交互：`js/interactions.js:113-180`（确认弹窗族）、`:182-227`（优化流程）、`:395-403`（关于弹层）、`:500-505`（命令面板键盘）
- 原型表格：`js/tables.js:27-55`（真实分页）、`:238-267`（设置渲染，仅 2 个开关接线）
- 原型数据：`js/data.js:32-41`（启动项 8 行）、`:91-118`（设置 5 组）、`:167-182`（命令面板）、`:187-191`（通知）
- 令牌：`css/tokens.css:7`（亮）、`:64`（暗）、`:93`（高对比）、`:41-43,157-158`（品牌）
- Flutter 映射：`lib/main.dart:397-434`；`lib/models/navigation_defaults.dart:5-196`
- Flutter 屏幕 Key：见 §3 表格逐行引用
- 规范文档：`docs/design/design_system.md:3,5,7,22`、`interaction_standards.md:69,71,100,126`、`prototype_audit.md:114-117,158-174`
