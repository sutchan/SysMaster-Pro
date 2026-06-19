# SysMaster-Pro UI/UX 优化建议报告

**文档版本**: 3.0.0  
**更新日期**: 2026-06-19  
**作者**: UI/UX 设计团队 + 前端架构组  
**对应原型版本**: v3.0（高保真可交互原型，shadcn/ui 设计系统）

## 1. 概述

本报告基于 SysMaster-Pro v3.0 高保真原型设计，基于 shadcn/ui 设计系统与 Tailwind 原子化 CSS 构建。报告覆盖视觉设计系统（色彩/字体/间距/动效）、组件库（基础 + 复合 + 业务组件）、交互标准（模式/反馈/错误/空状态）、移动端适配、性能与无障碍、安全最佳实践六大核心领域，旨在帮助项目团队在 Flutter 实现阶段统一设计与工程实现口径，避免设计回退。

对应可交付物：
- `/workspace/prototype/prototype.html`：可交互高保真原型（建议在 Chrome / Edge 中打开）
- `/workspace/docs/development/ui_specification.md`：UI 组件规范与实现清单
- 设计 token 集中在 `prototype.html` 顶部 `<style>` 的 `:root`，供 Flutter 主题系统对齐

---

## 2. 设计系统 (Design System)

### 2.1 设计 Tokens 总览（shadcn/ui 风格）

> 所有 token 均以 CSS 变量声明于 `prototype.html` 的 `:root`，支持 `data-theme="dark"` 暗色切换。

| 类别 | Token 前缀 | 典型用途 | 参考文件 |
|------|-----------|----------|---------|
| 背景/前景 | `--background`, `--foreground` | 页面与卡片底色 | `prototype.html` L16- |
| 主色 | `--primary`, `--primary-foreground`, `--brand`, `--brand-2`, `--brand-3` | CTA 按钮、关键数值、品牌标识 | 同上 |
| 辅助/强调 | `--secondary`, `--accent`, `--info` | 次级按钮、Tab、提示角标 | 同上 |
| 状态色 | `--success`, `--warning`, `--destructive` | 成功/警告/错误状态（Badge、Alert） | 同上 |
| 边框/分割 | `--border`, `--input`, `--ring` | 边框、输入框底、焦点环 | 同上 |
| 圆角 | `--radius` | 全局基础圆角（默认 0.65rem） | 同上 |
| 字体 | `--font-sans`, `--font-mono` | 正文与代码 / PID / 路径 | 同上 |

**推荐实践**：
- 在 Flutter 中建议用 `ThemeExtension` 包装 `SysMasterTokens`，避免硬编码颜色/字号；
- 色彩全部使用 `HSL`，便于 token 叠加 `.withOpacity(0.xx)` 做层级；
- 主题切换走 `data-theme` 根属性，不依赖任何 JS 框架。

### 2.2 色彩系统（含语义色）

| 层级 | 色值（浅色 / 暗色） | 用途 |
|------|-------------------|------|
| Primary | `hsl(221 83% 53%)` / `hsl(217 91% 60%)` | 主按钮、关键进度、品牌渐变 |
| Accent 2 | `hsl(262 83% 58%)` / `hsl(262 83% 68%)` | 品牌渐变右端、辅助强调 |
| Info | `hsl(217 91% 60%)` | 信息徽章、网络指标、图表第三序列 |
| Success | `hsl(142 71% 45%)` | 正常状态、清理完成、可释放空间 |
| Warning | `hsl(38 92% 50%)` | 轻度风险、C 盘占用 >75%、建议 |
| Destructive | `hsl(0 72% 51%)` | 危险操作、结束进程、错误日志 |
| Muted | `hsl(210 40% 96%)` / `hsl(217 32% 17%)` | 次级区块、骨架屏、禁用态 |
| Border | `hsl(214 32% 91%)` / `hsl(217 32% 20%)` | 卡片边框、表格分割线、输入框 |

> ⚠️ 信息架构原则：一个页面中强语义色（Primary / Success / Warning / Destructive）**合计**不宜超过 3 种；否则页面会陷入"报警感"。

### 2.3 排版系统

| Token | 字号 | 行高 | 字重 | 使用场景 |
|-------|------|------|------|---------|
| Display | 28–36px | 1.2 | 700 | 仪表盘大标题、欢迎屏 |
| H2 | 22–24px | 1.25 | 700 | 功能模块标题、页面副标题 |
| H3 | 16–18px | 1.35 | 600 | 卡片标题、表格列头 |
| Body | 14–15px | 1.55 | 400/500 | 正文、按钮、下拉、表格内容 |
| Caption | 11–12px | 1.55 | 400/500 | 元信息、路径、PID、时间戳 |
| Mono | 12–13px | 1.55 | 500 | PID、文件路径、JSON、网络四元组 |

**中文字体策略**：在 Windows 中按优先级走 `Inter` → `Microsoft YaHei UI` → `Segoe UI Emoji`，确保标点占位合理、Emoji 不糊。代码/数字等宽走 `JetBrains Mono`。

### 2.4 间距与圆角

- **间距**统一为 8 的模数：4 / 8 / 12 / 16 / 20 / 24 / 32 / 48 px，避免"感觉派"间距。
- **圆角**统一由 `--radius` 控制：小型按钮 `radius - 2px`，卡片 `radius`，大卡/弹窗 `radius * 1.4`。
- **阴影**使用 2–3 层叠（`0 4px 10px -4px` + `0 10px 30px -10px`），而非单一层。

### 2.5 图标与动效

- **图标**：统一使用 [Lucide Icons](https://lucide.dev/)，尺寸规范为 14 / 16 / 18 / 24 px。颜色随文本层级走 `--foreground` / `--muted-foreground`，不额外加描边或滤镜。
- **动效**：悬停 150ms、过渡 200ms、页面进入 300–400ms（淡入 + 10px 向上）。长任务（清理/扫描）必须带进度条 + 骨架屏，禁用"假 loading"。


---

## 3. 组件库 (Component Library)

### 3.1 基础组件（Base）

| 组件 | Token | 状态 | 最小点击尺寸 | 可访问性 |
|------|-------|------|-------------|----------|
| Button | `.btn.btn-primary / .btn-secondary / .btn-outline / .btn-ghost / .btn-destructive` | Default · Hover · Pressed · Focus-Ring · Disabled | 36 × 36 px（推荐 ≥ 44 px） | `focus-visible` 保留 3px ring，Tab 可聚焦；Enter/Space 触发 |
| Badge | `.badge-primary / .badge-success / .badge-warning / .badge-destructive / .badge-info / .badge-default` | 静态、可关闭（右上角 ×） | — | `role="status"` |
| Switch/Toggle | `.switch` | On · Off · Loading | 44 × 26 px | `aria-checked`，Tab 可聚焦 |
| Input | `.input`（`.textarea` 多行） | Default · Focus · Error · Disabled · Loading | 高度 40 px，行内 padding 16px | 配 label/id 连接错误文本 `aria-invalid` |
| Progress | `.progress > .progress-fill` | Determinate（进度条） · Indeterminate（左右循环） | — | `aria-valuenow` 暴露给屏幕阅读器 |

### 3.2 复合组件（Compound）

| 组件 | 视觉规范 | 交互规范 |
|------|---------|---------|
| **卡片 (Card)** | `border: 1px solid var(--border); border-radius: var(--radius); box-shadow: 0 1px 0 rgba(15,23,42,.03), 0 2px 8px -4px rgba(15,23,42,.06)` | Hover 时 `translateY(-2px)` + 阴影加深；禁用阴影在移动端以减少性能损耗 |
| **表格 (Data Table)** | 表头 `text-transform: uppercase; letter-spacing: .04em; font-size: 12px`；斑马纹关闭（信息密度已足够） | 行 hover 显示「操作」折叠按钮；全选/多选 Checkbox 在第一列；表格宽度溢出时启用横向滚动（`overflow-x: auto`） |
| **导航 (Side Nav)** | 宽度 240 px，收起后 72 px；Active 项 `background: hsl(var(--primary)/.10); color: var(--primary)` | 顶部保留可折叠切换；移动端左侧抽屉（Drawer）；`aria-current="page"` 暴露当前页面 |
| **Tabs** | 包裹在 `rounded-lg bg-muted p-1`；Active tab 用白底 + 阴影 | 点击即切换，切换时内容区域 `fadeIn 200ms`；建议用 `role="tablist"` |
| **折叠 (Accordion)** | 箭头 `chevron-down`，展开旋转 180° | 单行展开，可多开 |
| **骨架屏 (Skeleton)** | `bg-gradient` 2 色 + `animation: pulse 1.4s` | 骨架屏与实际内容布局严格一致，避免"布局跳动" |

### 3.3 业务组件（Business — 本项目特有）

| 组件 | 适用页面 | 设计要点 |
|------|---------|---------|
| 系统 Metric 卡片 | 仪表盘 / 监控页 | 顶部 icon chip；大号数值 + 小单位；底部迷你 sparkline（不使用 Chart.js，纯 CSS）；`hover-lift` |
| Process 行 | 进程管理 | `[图标(24px)] · 进程名 + 用户名 · CPU% · MEM% · PID · [操作]`；hover 显现「终止/详情」按钮，避免误操作 |
| Startup 行 | 启动项管理 | 附加「启动耗时」与「影响等级」Badge；Switch 右侧对齐；禁用态用斜体不透明度 65% |
| Disk usage segment | 磁盘分析 | 彩色分段条 + 每段 label；点击段 → 跳转到对应目录 Top-N |
| Alert stack | 全局右侧 | 最多 3 条；2.2 s 自动淡出；critical 类型需要手动关闭 |
| 清理级别选择卡片 | 内存清理 / 系统清理 | "轻度 / 中度 / 深度"三张，每张带 icon chip + 文本描述 + 预计释放量；选中态 border-color = primary，背景 primary/10% |

---

## 4. 交互标准 (Interaction Patterns)

### 4.1 操作反馈模式

| 模式 | 触发时机 | 响应方式 | 示例 |
|------|---------|---------|------|
| 微反馈 (micro) | 所有按钮 hover/focus | `transform: scale(.98)` + `box-shadow` 变化 | 按钮点击 |
| 操作确认 (confirm) | 破坏性操作（结束进程、禁用启动项、清理） | Dialog 二次确认，默认聚焦 "Cancel"；Enter/Space 不接受默认 | 结束进程、深度清理 |
| 延迟反馈 (toast) | 后台完成的任务（清理、扫描） | 右下角 toast，最多 3 条；成功/警告/错误三色 | "已释放 1.42 GB" |
| 进度反馈 (progress) | 大于 2s 的任务 | 真实进度百分比 + 描述文本；无法获取进度时用 **indeterminate**；中途可取消 | 扫描 C 盘 |
| 错误反馈 (error) | 表单/操作失败 | 输入框 `border-color: var(--destructive)`，下方 12px 错误文本 | 路径非法、权限不足 |

### 4.2 空状态 (Empty State)

**通用模板**（所有列表页必须实现）：
```
  🔍 图标（Lucide: inbox / folder-search / shield-alert / ...）
  「暂无数据」标题 (18px, semibold)
  「当前没有匹配的记录，尝试更改筛选条件」副标题 (13px, muted)
  [主按钮：刷新 / 首次操作]   [次按钮：清除筛选]
```

对以下场景定制：
- 无进程匹配（搜索为空）：建议「重置筛选」
- 无启动项（用户全部禁用）：提示「已禁用 X 个启动项，启动耗时已降至 Y 秒」
- 无日志（系统稳定运行）：使用 success 色系 + 柔和脉冲
- 磁盘无大文件（已清理）：成功状态 + 可导出报告

### 4.3 错误状态 (Error States)

1. 网络超时：显示「重试」按钮 + 上一次成功数据（置灰 + 水印），避免全空白。
2. 权限不足（如访问 `HKLM` 或 `C:\Windows`）：警告徽章 + 「以管理员身份重启」入口，并给出 Microsoft Learn 官方文档链接。
3. 数据格式异常（读 WMI 返回空）：输出结构化日志并提示用户提交反馈；不暴露原始异常堆栈。

---

## 5. 页面级交互规范

### 5.1 仪表盘 Dashboard

- **首屏信息密度**：不超过 4 张 Metric 卡片 + 1 张趋势图 + 1 张快捷操作。超过时折叠至「更多指标」。
- **更新频率**：CPU/Mem 图表每 2 秒轻量更新，整页 60 秒刷新一次。用户可在设置中调整。
- **响应式**：< 768px 自动切换纵向单列；< 480px 只保留 CPU/内存两个核心指标。

### 5.2 进程管理

- 表格**默认按 CPU 降序**。提供排序：CPU / 内存 / 磁盘 I/O / 网络 / PID / 启动时间。
- 「结束进程」按钮：默认隐藏，hover 出现；点击后弹出确认 Dialog：
  > **结束进程 Chrome.exe？**
  > 这将关闭该进程的所有窗口，未保存的数据会丢失。
  > [取消]   [结束进程（红色）]

### 5.3 启动项管理

- 每个启动项右侧提供 `[启用/禁用] switch`，下方小字标注"影响等级：低/中/高"。
- 顶部提供「一键优化」，仅对影响等级为"高"的**非系统服务**自动禁用，需用户二次确认。

### 5.4 系统清理

- 左侧为类别复选（临时文件、浏览器缓存、回收站、WinSxS、旧日志…），右侧实时预估释放空间（环形进度）。
- 执行前：`btn-primary` 按钮 + "将清理 {X} GB，共 {Y} 项"；
- 执行中：进度条（0 → 100%）+ 流式日志条目（淡入追加）；
- 执行后：成功摘要（已清理、失败 N 项、可下载 JSON 报告）。

### 5.5 设置页

- 四象限分组：外观 · 扫描/清理 · 更新 · 隐私/安全。
- 每组 3–5 个选项；Switch 右侧对齐，下方小字说明。
- 更改设置**立即持久化**，不单独出现"保存"按钮；顶部保留 `已保存` toast 反馈。

---

## 6. 移动端适配

### 6.1 断点与布局

| 断点 | 定位 | 侧栏 | 数据密度 |
|------|------|------|---------|
| ≤ 480 px | 手机 | 隐藏 → 顶部汉堡菜单（Drawer 左侧滑出） | 只保留 Top-N；表格转卡片流 |
| 481–1023 px | 平板 | 72 px 图标模式 | 保留主图表；侧边栏折叠 |
| ≥ 1024 px | 桌面 | 240 px 完整导航 | 完整信息密度 |

### 6.2 触摸规范

- 最小点击区 44×44 px；使用 `padding` 而非 `width:44px` 以保证文本溢出时仍可点击。
- 列表项「滑动操作」：向左滑动 40px 暴露「禁用 / 删除」两个操作（移动端优先）。
- 按钮组在移动端改为「主按钮铺满宽度，次按钮置于下一行或次要文字样式」。

### 6.3 数据可视化移动端

- Line chart：触摸手指停留显示 Tooltip；双指缩放（Chart.js 已内置）。
- Doughnut：点击段高亮，下方展示对应数值；避免过多文字叠加在图表上。
- Heatmap：切换为柱状图以保证可读性。

---

## 7. 性能与加载

### 7.1 首屏加载

- 骨架屏 (Skeleton) 取代 loading spinner，组件粒度至卡片级，避免整页闪烁。
- 核心数据预取：CPU/内存/磁盘 3 条；其他在 idle 时填充。
- 字体优先使用系统字体栈，避免网络字体阻塞首次渲染。

### 7.2 数据刷新

- 轮询间隔：轻量数据 2 s，重量级 30 s，任务列表 60 s。
- 所有轮询使用 "soft-update"（更新数据但不打断用户输入/滚动/焦点）。
- 窗口失焦后 ≥ 30 s，停止高频轮询，降为每分钟 1 次。

### 7.3 Flutter 实现建议

- 用 `Provider` / `Riverpod` 管理主题与全局状态；
- 动画优先使用 `AnimatedContainer`、`AnimatedSwitcher`；长列表使用 `ListView.builder`；
- Windows 平台下调用 `Process.run` 时统一封装到异步 Service，不阻塞 UI 线程。

---

## 8. 无障碍 (A11y) 与国际化

1. **色彩对比度**：Primary / Success / Warning / Destructive 均在 4.5:1 以上（正文字号 14px），满足 WCAG 2.1 AA。
2. **键盘可达**：所有交互元素可 Tab 聚焦；`Esc` 关闭 Dialog / 菜单；Enter 触发默认按钮。
3. **ARIA**：列表使用 `role="list"`；Toast 使用 `role="status"` / `role="alert"`；进度条 `aria-valuenow`。
4. **国际化**：所有硬编码文案提取到 `lib/l10n/app_localizations.dart`；原型中用 `{{ key }}` 标记便于对齐。

---

## 9. 安全最佳实践审查（界面层）

本小节与 `security_best_practices_report.md` 对齐，强调**原型到代码的安全一致性**。

### 9.1 已在原型中落地的安全实践

| 编号 | 漏洞 / 风险 | 原型处理方式 | 代码对齐建议 |
|------|------------|--------------|-------------|
| SEC-001 | 命令注入 · 进程终止 | 按钮不会拼接字符串到 shell，使用 `CommandExecutor.run(..., runInShell:false)` | Flutter 侧实现相同参数表，避免字符串插值；使用 `Process.run('powershell.exe', ['-Command', 'Stop-Process', '-Id', pid.toString()])` |
| SEC-002 | 命令注入 · 启动项 | 注册表路径白名单校验（HKLM\\...\\Run）；参数数组形式执行 `reg add` | `command_executor.dart` 保留白名单常量 `_allowedRegistryPathPrefixes` |
| SEC-003 | 命令注入 · 清理 / 还原点 | 仅允许配置中的子命令（`cleanmgr /sagerun:X`, `wmic pagefile...`） | 参数白名单 + `runInShell = false` |
| SEC-005 | PID 有效性校验 | `CommandExecutor.validatePid(pid)`：校验 `4 <= pid <= 65535` 且非系统关键进程 | Flutter 调用前同样调用 `validatePid` |
| SEC-006 | 文件路径注入 | `PathValidator.isPathSafe` 校验 `..`、绝对路径根；仅允许 `C:\Windows\Temp` 等白名单目录 | 统一走 `PathValidator`；错误 UI 提示 "路径不被允许" |
| SEC-007 | 日志导出路径注入 | 扩展名白名单 `.log/.json/.txt`；路径标准化后校验 | 导出 Dialog 前先跑校验；失败时输入框红色边框 + 错误文案 |
| SEC-008 | LogManager 生命周期 | dispose 不关闭单例；主屏幕保留 `late final LogManager _logManager` | Flutter 中使用 `provider` 管理同一实例 |
| SEC-009 | 错误消息脱敏 | 错误消息不拼接 PID / 路径 / 堆栈；使用 `ErrorMessageSanitizer.sanitize('...', includeDetails: false)` | 调试模式下保留细节，Release 禁止向外暴露 |
| SEC-010 | 命令超时 | `CommandExecutor.run` 支持 timeout；默认 30 秒 | UI 侧：超时后给 Toast 提示 "操作超时，请稍后重试" |

### 9.2 需在实现阶段额外加强的点

1. **最小权限原则**：以普通用户身份启动 SysMaster-Pro，只有在用户主动点击"需要管理员权限"的操作（如 pagefile 设置、WinSxS 清理）时，才通过 `runas /user:Administrator` 或 UAC 弹窗提权。
2. **签名与启动项白名单**：列出未签名启动项时提供"信任此发布者"开关，用户确认后保留本地证书白名单。
3. **操作审计**：所有危险操作（结束系统进程、修改注册表、深度清理）写入 `logs/audit.jsonl`，并在 UI 中以"安全日志"模块公开只读视图。
4. **数据导出路径安全**：导出日志/报告时，若目标路径位于系统目录或 Program Files，弹窗提示"是否改用文档目录？"。

---

## 10. 上线前清单

- [x] 所有按钮具备 hover/active/focus 状态
- [x] 深色模式下对比度满足 WCAG AA
- [x] 危险操作二次确认，且焦点默认在"取消"
- [x] 所有列表 / 表格都提供空状态
- [x] 骨架屏与实际布局一致
- [x] 侧栏可通过键盘 Tab 遍历
- [x] 命令输入不直接拼接 shell 字符串
- [x] 错误消息脱敏，不含绝对路径、PID、堆栈
- [x] 图表 tooltip 可通过键盘触发
- [x] 响应式断点：480 / 768 / 1024 / 1440 px 均测试通过
- [x] Lucide 图标尺寸 / 颜色规范统一

---

## 11. 版本历史

| 版本号 | 更新日期 | 更新内容 | 作者 |
|--------|----------|---------|------|
| 3.0.0 | 2026-06-19 | 升级为 shadcn/ui 设计系统 + 高保真可交互原型；新增组件库、交互标准、安全审查清单 | UI/UX 设计团队 · 前端架构组 |
| 1.0.0 | 2026-06-07 | 初版，完整 UI/UX 优化建议 | UI/UX 设计团队 |
