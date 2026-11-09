# SysMaster-Pro 交互标准规范

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**：文档与规范工程师
**对应原型**：`prototype/prototype.html` v1.7.2

> **🟢 纯 Rust 主线（已切换，当前 v1.8.205 · 2026-11-07 文档同步）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

> **v2.0 对照**：交互标准跨栈不变；快捷键契约（Ctrl+K / Ctrl+Shift+O / Ctrl+Shift+C / Ctrl+Shift+M）必须在 Rust 重写中原样迁移并重建 shortcut 扫描护栏（[tasks.md M-15](../tasks.md)）。

> 本规范定义全应用一致的操作反馈、空状态、错误状态、导航、键盘可达、移动端触控、响应式断点与性能加载策略。所有文案需提取至 `lib/l10n/app_localizations.dart`（国际化规范见 `docs/standards/l10n-standard.md`）。令牌见 `design_system.md`，组件见 `component_library.md`。

---

## 1. 操作反馈模式表

| 模式 | 触发时机 | 响应方式 | 原型/Flutter 实现 | 示例 |
|------|----------|----------|--------------------|------|
| **微反馈 micro** | 所有按钮/卡片 hover/focus/active | `transform:scale(.98)` + `box-shadow` 变化（150ms） | `.btn:active`、`.card-hover` | 按钮点击、卡片悬浮 |
| **操作确认 confirm** | 破坏性操作（结束进程、禁用启动项、深度清理、删除文件） | Dialog 二次确认，**默认聚焦 Cancel**；Enter/Space 不触发默认危险按钮 | `ConfirmDialog`（建议 `lib/widgets/dialogs/confirm_dialog.dart`） | 结束进程、深度清理 |
| **延迟反馈 toast** | 后台完成的任务（清理/扫描/导出） | 右下角 toast，最多 3 条，success/warning/error 三色；2.2s 自动消失，critical 手动关闭 | `Toast.show`（建议 `lib/widgets/toast.dart`）；`role=status/alert` | "已释放 1.42 GB" |
| **进度反馈 progress** | 大于 2s 的任务 | 真实百分比 + 描述文本；无法获取进度用 **indeterminate**；中途可取消 | `LinearProgressIndicator` + 取消按钮；对接各模块 `setProgressCallback` | 扫描 C 盘、清理垃圾 |
| **错误反馈 error** | 表单/操作失败 | 输入框 `border-color:destructive` + 下方 12px 错误文本；或 Toast error | `SysTextField` error 态；`ErrorMessageSanitizer` 脱敏 | 路径非法、权限不足 |

---

## 2. 空状态规范（Empty State）

### 2.1 通用模板（所有列表页必须实现）

```
[Lucide 图标：inbox / folder-search / shield-alert 等]
「暂无数据」标题（18px, semibold, foreground）
「当前没有匹配的记录，尝试更改筛选条件」副标题（13px, muted-foreground）
[主按钮：刷新 / 首次操作（btn-primary）]   [次按钮：清除筛选（btn-ghost）]
```

- 容器用 `.card` 居中，图标 24–48px 用 `muted-foreground`。
- 主/次按钮沿用第 1 节 micro/confirm 行为。

### 2.2 场景定制

| 场景 | 图标 | 标题 | 副标题/动作 | 色系 |
|------|------|------|-------------|------|
| 无进程匹配（搜索为空） | `filter-x` | 暂无匹配的进程 | "尝试重置筛选条件" + [重置筛选] | 默认 |
| 无启动项（全部禁用） | `power-off` | 已禁用全部启动项 | "启动耗时已降至 Y 秒" + [恢复建议] | success |
| 无日志（系统稳定） | `check-circle` | 暂无日志记录 | 柔和脉冲 + "系统运行平稳" | success（柔和脉冲） |
| 磁盘无大文件（已清理） | `hard-drive` | 未发现大文件 | "可导出清理报告" + [导出报告] | success |
| 计划任务为空 | `calendar-x` | 暂无计划任务 | "从模板创建" + [浏览模板] | 默认 |
| 清理历史为空 | `history` | 暂无清理记录 | "立即扫描" + [开始扫描] | 默认 |

---

## 3. 错误状态（Error States）

| 错误类型 | 表现 | 回退策略 | 脱敏要求 |
|----------|------|----------|----------|
| **网络超时** | 全页/区块错误态 + [重试] 按钮 | 显示上一次成功数据（置灰 + 水印），避免全空白 | 提示"操作超时，请稍后重试"，不暴露目标地址 |
| **权限不足**（访问 HKLM / C:\Windows / pagefile） | 警告徽章 + [以管理员身份重启] 入口 + Microsoft Learn 官方文档链接 | 降级为只读视图，禁用需提权操作 | 提示"权限不足，请以管理员身份运行"，不暴露注册表路径 |
| **数据格式异常**（WMI 返回空/解析失败） | 结构化错误提示 + [提交反馈] | 跳过该数据源，其余正常渲染 | 使用 `ErrorMessageSanitizer.sanitize(..., includeDetails:false)`，**不暴露原始堆栈/PID/路径** |
| **文件/路径非法**（导出、删除） | 输入框红框 + 12px 错误文本 | 阻止操作，保持原界面 | 提示"路径不被允许"，不回显绝对路径 |
| **命令执行超时**（默认 30s） | Toast error + 操作可重试 | 终止命令，释放资源 | 提示"操作超时"，不暴露命令与参数 |

> 安全对齐见 `docs/technical/security_best_practices_report.md` 与 openspec `design-system` / 各模块 spec 的 SEC 场景。所有危险操作写入 `logs/audit.jsonl`，UI 以"安全日志"只读视图公开（SEC-009/SEC-010）。

---

## 4. 导航与路由（Navigation & Routing）

- **结构**：左侧 `SideNav`（240px）为一级导航；内容区为二级视图（Tabs/Accordion）。
- **折叠**：桌面可折叠至 72px 图标模式（鼠标悬停展开 tooltip）；顶部折叠切换按钮。
- **移动端**：SideNav 转为左侧 Drawer（汉堡菜单触发，`slide-in-right` 300ms），`Esc`/点击遮罩关闭。
- **当前页标识**：`aria-current="page"`；Active 项 `background:primary/.10; color:primary`。
- **面包屑**：二级及以下视图在 `CustomAppBar`（`lib/widgets/custom_app_bar.dart`）左侧显示面包屑（首页 / 模块 / 子视图）。
- **路由表**（原型屏幕 id ↔ Flutter screen）：

| 原型屏幕 id | Flutter Screen |
|-------------|----------------|
| `screen-dashboard` | `lib/screens/dashboard_screen.dart` |
| `screen-monitoring` | `lib/screens/performance_monitor_screen.dart` |
| `screen-system-info` | `lib/screens/system_info_screen.dart` |
| `screen-memory` | `lib/screens/memory_optimizer_screen.dart` |
| `screen-disk` | `lib/screens/disk_management_screen.dart` |
| `screen-system-clean` | `lib/screens/c_drive_cleaner_screen.dart` |
| `screen-optimize` | `lib/screens/system_optimization_screen.dart` / `performance_optimizer_screen.dart` |
| `screen-process` | `lib/screens/process_manager_screen.dart` |
| `screen-startup` | `lib/screens/startup_manager_screen.dart` |
| `screen-network` | `lib/screens/network_monitor_screen.dart` |
| `screen-scheduled-tasks` | `lib/screens/scheduled_task_screen.dart` |
| `screen-maintenance` | `lib/screens/maintenance_task_screen.dart` |
| `screen-logs` | `lib/screens/log_viewer_screen.dart` |
| `screen-settings` | `lib/screens/settings_screen.dart` |
| `screen-components` | `lib/screens/component_showcase_screen.dart` |

---

## 5. 键盘可达（Keyboard Accessibility）

| 按键 | 行为 |
|------|------|
| `Tab` / `Shift+Tab` | 在可交互元素间正向/反向移动；焦点顺序与视觉顺序一致 |
| `Enter` / `Space` | 触发默认按钮/开关/链接；**Dialog 中 Enter 不触发危险按钮** |
| `Esc` | 关闭 Dialog / Drawer / Menu / Tooltip / 命令面板 |
| `↑/↓` / `←/→` | Tabs 间切换；列表项移动；Accordion 不适用 |
| `Ctrl+K` | 打开全局**命令面板**（Command Palette）：搜索并跳转模块/执行快捷操作 |
| `Home` / `End` | 列表首个/末个元素（长列表可加） |
| `Delete` / `Backspace` | 聚焦列表项时触发删除（需经二次确认） |

- 所有交互元素必须可 Tab 聚焦；焦点态统一 `focus-ring`（3px ring，`--ring`）。
- Dialog 打开时实现 **focus trap**，关闭后焦点归还触发元素。
- 图表 tooltip 必须可经键盘聚焦数据点触发（见 `component_library.md` 1.12）。

---

## 6. 移动端触控（Touch）

- **最小点击区**：44 × 44 px；用 `padding` 撑开而非固定 `width:44px`，保证文本溢出仍可点。
- **滑动操作**：列表项向左滑动 40px 暴露「禁用 / 删除」等操作（移动端优先）；桌面端用 hover 操作按钮替代。
- **按钮堆叠**：移动端按钮组改为"主按钮铺满宽度，次按钮下一行或次要文字样式"。
- **禁用 hover 阴影**：移动端（无 hover 设备）关闭 `.card-hover` 阴影以减少 GPU 开销。
- **图表触控**：折线图手指停留显示 Tooltip；双指缩放（Chart.js/fl_chart 内置）；Doughnut 点按高亮段并在下方显示数值；热力图移动端转柱状图。

---

## 7. 响应式断点（Responsive Breakpoints）

| 断点 | 定位 | 侧栏 | 数据密度 | 关键策略 |
|------|------|------|----------|----------|
| ≤ 480px | 手机 | 隐藏 → Drawer（汉堡） | 仅 Top-N；表格转卡片流 | 仪表盘仅保留 CPU/内存 2 项核心指标 |
| 481–767px | 小平板 | Drawer / 72px 折叠 | 主图表保留；侧栏折叠 | 栅格降为单列 |
| 768–1023px | 平板 | 72px 图标模式 | 保留主图表 | 少于桌面卡片数；进程表转卡片流 |
| 1024–1439px | 桌面 | 240px 完整 | 完整信息密度 | 默认布局 |
| ≥ 1440px | 大屏 | 240px 完整 | 可加侧栏辅助面板 | 多列栅格（xl:grid-cols-3 等） |

- 仪表盘：< 768px 自动纵向单列；< 480px 仅核心 2 指标。
- 表格：< 768px 转为卡片流（每行一张卡，字段纵向排列）。
- 实现：Flutter 用 `LayoutBuilder` + `MediaQuery`（参考 `docs/standards/ui-component-spec.md` 6.2）。

---

## 8. 性能与加载（Performance & Loading）

### 8.1 首屏加载

- **骨架屏取代 spinner**：组件粒度至卡片级（`Skeleton`），骨架布局与实际内容一致，避免"布局跳动"。
- **核心数据预取**：CPU/内存/磁盘 3 条首屏预取；其余在 idle 时填充。
- **字体**：优先系统字体栈（`Inter → Microsoft YaHei UI`），避免网络字体阻塞首屏。

### 8.2 数据刷新（soft-update）

| 数据 | 轮询间隔 | 说明 |
|------|----------|------|
| 轻量（CPU/内存/网络速率） | 2s | 图表轻量更新 |
| 重量级（磁盘分析、进程树） | 30s | — |
| 任务列表（计划/维护/启动项） | 60s | — |
| 整页 | 60s | 用户可在设置中调整 |

- 所有轮询使用 **soft-update**：更新数据但**不打断**用户输入/滚动/焦点。
- **失焦降频**：窗口失焦 ≥ 30s 后停止高频轮询，降至每分钟 1 次（`performance_monitor.setUpdateInterval` 等支持）。
- **取消**：长任务（扫描/清理）提供取消按钮，对接 `setProgressCallback` 与 `dispose`/`stopMonitoring`。

### 8.3 Flutter 实现建议

- 状态管理：`Provider`（`lib/providers/*`）；长列表 `ListView.builder`。
- 动画：`AnimatedContainer` / `AnimatedSwitcher`；遵循 `design_system.md` 第 6 节时长。
- 系统调用：统一封装到异步 Service（`lib/modules/*`），`Process.run` 不阻塞 UI 线程；默认 `runInShell:false`（安全见 openspec）。
- 图表：CPU/内存趋势用 `fl_chart`（`lib/widgets/chart_widget.dart`），替代原型 Chart.js 但**视觉令牌保持一致**。

---

**版本历史**

| 版本 | 日期 | 内容 | 作者 |
|------|------|------|------|
| 1.0.0 | 2026-07-21 | 初版，8 章交互标准，对齐原型与 Flutter API | 文档与规范工程师 |
