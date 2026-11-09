# SysMaster-Pro 组件库规范

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**：文档与规范工程师
**对应原型**：`prototype/prototype.html` v1.7.2
**令牌权威来源**：`lib/theme/sysmaster_theme.dart`（与原型 `:root` 1:1）、`docs/design/design_system.md`
**组件实现**：已建组件见各条目 Flutter 列（`lib/widgets/...`），统一由 `lib/widgets/sysmaster_widgets.dart` 导出

> **🟢 纯 Rust 主线（已切换，当前 v1.8.205 · 2026-11-07 文档同步）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

> **v2.0 落地**：设计令牌 v2.0 落地为 CSS 自定义属性（`:root` 变量），Material Widget 组件 → React 组件（`src/components/`），令牌语义不变。

> 每个组件含：**用途 / 视觉规范 / 状态 / 尺寸 / 可访问性 / 对应原型类名 / 对应 Flutter 实现**。原型类名取自 `prototype.html` 实际 class；Flutter 实现优先指向 `lib/widgets` 既有文件，缺失项标注"建议新建"路径。所有令牌见 `design_system.md`。

---

## 0. 组件分层总览

| 层 | 说明 | 组件 |
|----|------|------|
| **基础（Base）** | 原子级可复用单元 | Button、Badge、Switch/Toggle、Input/Textarea、Progress、Card、Data Table、Tabs、Accordion、Dialog/Modal、Toast、Tooltip、Skeleton |
| **复合（Compound）** | 由基础组件组合的业务无关组件 | SideNav、MetricCard、ProcessRow、StartupRow、DiskUsageSegment、AlertStack、CleanupLevelCard |
| **业务（Business）** | 模块特有组件 | 见第 3 节，按 17 模块 API 映射 |

---

## 1. 基础组件（Base）

### 1.1 Button 按钮

| 项 | 内容 |
|----|------|
| 用途 | 触发动作；主操作唯一高亮 |
| 原型类名 | `.btn .btn-primary / .btn-secondary / .btn-outline / .btn-ghost / .btn-destructive`；尺寸 `.btn-sm / .btn-lg / .btn-icon` |
| 变体 | `primary`（主 CTA）、`secondary`（次级）、`outline`（描边）、`ghost`（透明 hover 显现）、`destructive`（危险） |
| 尺寸 | 默认 `h=2.25rem(36px)`，`sm=1.875rem(30px)`，`lg=2.75rem(44px)`，`icon=36×36px` |
| 状态 | Default · Hover（背景 `.9` 透明度）· Pressed（`:active` `scale(.98)`）· Focus-Ring（`focus-visible` 3px ring）· Disabled（`opacity:.5; pointer-events:none`） |
| 最小点击 | 推荐 ≥ 44px（触控）；图标按钮用 padding 撑开到 44×44 |
| 可访问性 | `focus-visible` 保留 3px ring；Tab 可聚焦；Enter/Space 触发；`aria-disabled` 替代 `disabled` 以保留聚焦（可选） |
| Flutter | ✅ 已建 `lib/widgets/buttons/primary_button.dart`（`SysButton`：5 变体 × 4 尺寸）；`onPressed:null`/`enabled:false` 即 Disabled |

```css
/* 原型实现（节选） */
.btn { height:2.25rem; padding:0 .875rem; border-radius:var(--radius);
  transition: transform .15s ease, background-color .2s ease, border-color .2s ease, box-shadow .2s ease; }
.btn:active { transform: scale(.98); }
.btn-primary { background:hsl(var(--primary)); color:hsl(var(--primary-foreground)); }
.btn-destructive { background:hsl(var(--destructive)); color:hsl(var(--destructive-foreground)); }
```

### 1.2 Badge 徽章

| 项 | 内容 |
|----|------|
| 用途 | 状态/分类标签；6 语义色 |
| 原型类名 | `.badge .badge-default / .badge-primary / .badge-success / .badge-warning / .badge-destructive / .badge-info` |
| 语义色 | default（次级）、primary、success、warning、destructive、info |
| 状态 | 静态、可关闭（右上角 ×，仅业务需要时启用） |
| 视觉 | `padding:.125rem .6rem; border-radius:999px; font-size:.72rem; font-weight:600`；底色为语义色 `/.12`，文字为语义色，边框 `/.25` |
| 可访问性 | `role="status"`；可关闭时提供 `aria-label="关闭"` |
| Flutter | ✅ 已建 `lib/widgets/badge.dart`（`SysBadge`：6 语义色）；进程影响等级/启动项状态/日志级别复用 |

### 1.3 Switch / Toggle 开关

| 项 | 内容 |
|----|------|
| 用途 | 启停类二元设置（启动项、开关项、设置项） |
| 原型类名 | `.switch > input + .switch-slider` |
| 状态 | On（`background:primary`、滑块右移 1rem）· Off · Loading（旋转/禁用） |
| 尺寸 | `44 × 26px`（触控宽 44） |
| 可访问性 | `role="switch"` + `aria-checked`；Tab 可聚焦；Space 切换 |
| Flutter | 复用 `Switch` + `Semantics`；状态来自 `lib/providers/settings_provider.dart` 等 |

### 1.4 Input / Textarea 输入框

| 项 | 内容 |
|----|------|
| 用途 | 文本录入（搜索、路径、命名） |
| 原型类名 | `.input`（单行）`.textarea`（多行） |
| 状态 | Default · Focus（`border-color:ring; box-shadow:0 0 0 3px ring/.25`）· Error（`border-color:destructive` + 下方 12px 错误文本）· Disabled · Loading |
| 尺寸 | 高度 `2.25rem(36px)`，`padding:0 .75rem`；Textarea 自动高度、`padding:.65rem .75rem` |
| 可访问性 | `label` 与 `id` 关联；错误态 `aria-invalid="true"` + `aria-describedby` 指向错误文本；占位符用 `muted-foreground` |
| Flutter | ✅ 已建 `lib/widgets/text_field.dart`（`SysTextField`：focus=ring、error=destructive）；错误文本对接安全层 |

### 1.5 Progress 进度条

| 项 | 内容 |
|----|------|
| 用途 | 任务进度（扫描/清理/导出） |
| 原型类名 | `.progress > .progress-fill` |
| 状态 | **Determinate**（0→100% 填充）· **Indeterminate**（左右循环，无法获取真实进度时） |
| 视觉 | 高 `.5rem`；底色 `muted`；填充 `primary`；圆角 `999px` |
| 可访问性 | `role="progressbar"` + `aria-valuenow/min/max`；indeterminate 时 `aria-valuenow` 省略 |
| Flutter | ✅ 已建 `lib/widgets/progress.dart`（`SysProgress`：track=muted、fill=primary、indeterminate 支持）；取消按钮对接各模块 `setProgressCallback` |

### 1.6 Card 卡片

| 项 | 内容 |
|----|------|
| 用途 | 信息容器 |
| 原型类名 | `.card`（`.card-hover` 可选悬浮） |
| 视觉 | `background:card; border:1px solid border; border-radius:var(--radius); box-shadow:0 1px 0 rgba(15,23,42,.03),0 2px 8px -4px rgba(15,23,42,.06)` |
| 状态 | 静止 / Hover（`.card-hover`：`translateY(-2px)` + 阴影加深） |
| 可访问性 | 非交互卡不加 `button` role；可点击卡用 `Semantics` 标注 |
| Flutter | ✅ 已建 `lib/widgets/card.dart`（`SysCard`：0 阴影+描边+token 圆角+hover 抬升）；`CardWidget` 已委托 `SysCard` 自动获得新样式 |

### 1.7 Data Table 数据表格

| 项 | 内容 |
|----|------|
| 用途 | 进程、启动项、日志、计划任务等列表 |
| 原型类名 | `.table`（表头 `uppercase; letter-spacing:.04em; font-size:12px`） |
| 视觉规范 | 斑马纹**关闭**（信息密度已足够）；行 hover 显示「操作」折叠按钮；首列全选/多选 Checkbox；宽度溢出时 `overflow-x:auto` |
| 状态 | 默认行、hover 行、`selected` 行、空行（空状态） |
| 可访问性 | `role="table"` + `caption`；列头 `scope="col"`；排序按钮 `aria-sort` |
| Flutter | 建议 `lib/widgets/data_table_widget.dart`；进程表对接 `lib/modules/process_manager.dart` |

### 1.8 Tabs 标签页

| 项 | 内容 |
|----|------|
| 用途 | 同页多视图切换（仪表盘指标分组、设置四象限、网络多视图） |
| 原型类名 | 包裹 `rounded-lg bg-muted p-1`；active tab 白底 + 阴影 |
| 状态 | Default / Active / Hover；切换内容 `fadeIn 200ms` |
| 可访问性 | `role="tablist"` + `role="tab"` + `aria-selected`；左右方向键切换 |
| Flutter | 复用 `TabBar` + `AnimatedSwitcher`；内容淡入 200ms |

### 1.9 Accordion 折叠面板

| 项 | 内容 |
|----|------|
| 用途 | 分组详情（优化项明细、日志详情、清理类别） |
| 原型类名 | `.accordion-item / .accordion-trigger / .accordion-content / .accordion-icon` |
| 视觉 | 箭头 `chevron-down`，展开旋转 180°；`max-height` 过渡 300ms |
| 状态 | 单行展开 / 可多开 |
| 可访问性 | `button` + `aria-expanded`；内容区 `role="region"` |
| Flutter | ✅ 已建 `lib/widgets/accordion.dart`（`SysAccordionItem`，基于 `ExpansionTile`，chevron 旋转） |

### 1.10 Dialog / Modal 对话框

| 项 | 内容 |
|----|------|
| 用途 | 二次确认、详情、设置弹窗 |
| 原型类名 | `.dialog`（建议，原型以 confirm 函数实现） |
| 视觉 | 大卡圆角（`radius*1.4`）、glass 遮罩；标题 H3、正文 Body |
| 状态 | 打开（淡入+scale）、关闭（反向）；危险操作按钮 `destructive` |
| 可访问性 | `role="dialog"` + `aria-modal="true"`；**焦点默认在"取消"**；`Esc` 关闭；焦点陷阱（focus trap） |
| 关键规则 | 破坏性操作（结束进程、禁用启动项、深度清理）必须二次确认，Enter/Space 不触发默认危险按钮 |
| Flutter | ✅ 已建 `lib/widgets/dialogs/confirm_dialog.dart`（`showSysConfirm`：焦点默认取消、Esc 关闭、role=dialog）；对接终止进程/禁用启动项 |

### 1.11 Toast 轻提示

| 项 | 内容 |
|----|------|
| 用途 | 后台任务完成/失败反馈 |
| 原型类名 | `.toast-root`（右下角）`.toast`（success/warning/error 三色） |
| 状态 | 出现（`slide-in-right` 300ms）/ 自动消失（2.2s）/ 手动关闭（critical） |
| 规则 | 最多同屏 3 条；critical 需手动关闭；三色对应 success/warning/destructive |
| 可访问性 | `role="status"`（普通）/ `role="alert"`（错误）；`aria-live="polite"` |
| Flutter | ✅ 已建 `lib/widgets/toast.dart`（`SysToast.show(context, msg, type)`：右下浮层、滑入、2.2s 自动消失） |

### 1.12 Tooltip 工具提示

| 项 | 内容 |
|----|------|
| 用途 | 图标释义、字段说明、图表数据点 |
| 原型类名 | 原生 `title` 或 `.tooltip` |
| 视觉 | 深色小气泡、`Caption` 字号、延迟 150ms 显示 |
| 可访问性 | 图表 tooltip 必须**可键盘触发**（焦点聚焦数据点显示） |
| Flutter | 复用 `Tooltip`；图表内用 `fl_chart` 的 `touchCallback` + 自定义 tooltip |

### 1.13 Skeleton 骨架屏

| 项 | 内容 |
|----|------|
| 用途 | 取代 loading spinner，避免布局跳动 |
| 原型类名 | `.skeleton`（`bg-gradient` 2 色 + `animation:pulse 1.4s`） |
| 规则 | 骨架布局与实际内容**严格一致**（卡片级粒度）；轮询 soft-update 期间不闪烁 |
| 可访问性 | `aria-busy="true"` 容器；`aria-hidden` 于装饰性骨架 |
| Flutter | ✅ 已建 `lib/widgets/skeleton.dart`（`SysSkeleton`：脉冲动画、aria-hidden） |

---

## 2. 复合组件（Compound）

### 2.1 SideNav 侧边导航

| 项 | 内容 |
|----|------|
| 用途 | 全局导航；240px 完整 / 72px 折叠 / 移动抽屉 |
| 原型类名 | `.sidenav`（建议） |
| 视觉 | 宽 240px，收起 72px；Active 项 `background:primary/.10; color:primary` |
| 交互 | 顶部折叠切换；移动端左侧 Drawer 滑出（`slide-in-right`） |
| 可访问性 | `aria-current="page"` 暴露当前页；Tab 可遍历；`Esc` 关闭抽屉 |
| Flutter | 已有 `lib/widgets/side_navigation.dart`（`SideNavigation`）；已随 `AppTheme`→`SysMasterTheme` 桥接自动获得新令牌配色（折叠/drawer 待补） |

### 2.2 MetricCard 指标卡

| 项 | 内容 |
|----|------|
| 用途 | 仪表盘/监控页核心指标（CPU/内存/磁盘/网络） |
| 结构 | 顶部 icon chip（24px Lucide）→ 大号数值 + 小单位 → 底部迷你 sparkline（纯 CSS，非 Chart.js）→ hover-lift |
| 视觉 | `.card.card-hover`；数值用 Display 字号；sparkline 用 `success/warning/primary` 描边 |
| 状态 | 正常（success 描边）/ 警告（warning，如 C 盘 >75%）/ 危险（destructive） |
| Flutter | ✅ 已建 `lib/widgets/metric_card.dart`（`SysMetricCard`：icon chip+大数值+sparkline（CustomPaint 无依赖）；数据来自 `performance_monitor.dart`） |

### 2.3 ProcessRow 进程行

| 项 | 内容 |
|----|------|
| 用途 | 进程列表单行（`screen-process`） |
| 结构 | `[图标24px] · 进程名 + 用户名 · CPU% · MEM% · PID(Mono) · [操作]` |
| 交互 | hover 显现「终止/详情」按钮，避免误触；默认按 **CPU 降序** |
| 可访问性 | 操作按钮 `aria-label` 含进程名与 PID；终止走二次确认 |
| Flutter | 建议 `lib/widgets/rows/process_row.dart`；数据 `process_manager.getProcessList` |

### 2.4 StartupRow 启动项行

| 项 | 内容 |
|----|------|
| 用途 | 启动项列表单行（`screen-startup`） |
| 结构 | 名称 + 发布者 · 「启动耗时」+「影响等级」Badge · 右侧 `[启用/禁用] switch` |
| 交互 | 禁用态斜体 + 不透明度 65%；影响等级低/中/高用 Badge |
| Flutter | 建议 `lib/widgets/rows/startup_row.dart`；数据 `startup_manager.getStartupImpactAnalysis` |

### 2.5 DiskUsageSegment 磁盘分段条

| 项 | 内容 |
|----|------|
| 用途 | 磁盘占用可视化（`screen-disk`） |
| 结构 | 彩色分段条 + 每段 label；点击段 → 跳转对应目录 Top-N |
| 视觉 | 段色用 brand/info/success/warning 序列；hover 高亮 |
| Flutter | 建议 `lib/widgets/disk/disk_usage_segment.dart`；数据 `disk_space_analyzer.getFileTypeDistribution` |

### 2.6 AlertStack 告警栈

| 项 | 内容 |
|----|------|
| 用途 | 全局右侧告警（最多 3 条） |
| 视觉 | 右上浮层；2.2s 自动淡出；critical 需手动关闭 |
| 状态 | info / warning / critical 三色 |
| Flutter | 建议 `lib/widgets/alert_stack.dart`（与 Toast 共用通道或独立） |

### 2.7 CleanupLevelCard 清理级别卡

| 项 | 内容 |
|----|------|
| 用途 | 内存清理/系统清理的"轻度/中度/深度"三选一 |
| 结构 | icon chip + 文本描述 + 预计释放量 |
| 选中态 | `border-color:primary; background:primary/.10%` |
| 交互 | 单选；选中后联动预估释放空间 |
| Flutter | 建议 `lib/widgets/cleanup_level_card.dart`；级别映射 `lib/modules/system_cleaner.dart` 的清理强度 |

---

## 3. 业务组件（Business — 按模块映射）

> 仅列出各模块**特有**业务组件；通用交互复用第 1/2 节组件。API 取自 `lib/modules/*.dart` 真实方法。

| 模块（feature） | 原型屏幕 id | 业务组件 | 数据 API（lib/modules） | 关键状态/交互 |
|----------------|-------------|----------|--------------------------|----------------|
| 内存清理 | `screen-memory` | MemoryBar（物理/缓存/分页）、CleanupLevelCard、MemoryTrendChart | `system_cleaner.scanJunkFiles` / `cleanJunkFiles`；`process_manager` 内存 | 清理级别选择；simulate 模式预览；清理中 Progress |
| 系统清理 | `screen-system-clean` | CleanupCategoryCheck（临时文件/浏览器缓存/回收站/WinSxS/旧日志）、ReleaseEstimateRing、StreamLogList | `system_cleanup.scanJunkFiles(List<JunkType>)`、`cleanupJunkFiles`、`getCleanupHistory` | 执行前预估 X GB/Y 项；执行中流式日志；执行后 JSON 报告 |
| 进程管理 | `screen-process` | ProcessRow、ProcessSearch、ProcessSortHeader、ProcessTreePanel | `process_manager.getProcessList(simulate)`、`getProcessDetail(pid)`、`terminateProcess(pid,force)`、`setProcessPriority`、`suspend/resumeProcess`、`getProcessTree` | 默认 CPU 降序；搜索/PID；结束二次确认；风险评级 `assessProcessRisk` |
| 启动项管理 | `screen-startup` | StartupRow、ImpactBadge、OneClickOptimize | `startup_manager.enable/disable/delete/addStartupItem`、`getStartupImpactAnalysis`、`getStartupTimeStats` | 一键优化仅禁用"高影响非系统"且二次确认 |
| 磁盘分析 | `screen-disk` | DiskUsageSegment、LargeFileRow、DuplicateGroupCard、DirectorySizeCard | `disk_space_analyzer.getDiskInfo`、`getLargeFiles`、`getDuplicateFiles`、`getFileTypeDistribution`、`deleteFile/directory` | 无大文件空状态；删除走确认 |
| 网络监控 | `screen-network` | NetworkSpeedGauge、AdapterRow、ConnectionRow、PortRow、PingPanel | `network_monitor.getNetworkSpeed`、`getNetworkTraffic(range)`、`getNetworkConnections`、`closeConnection`、`getNetworkAdapters`、`setAdapterEnabled`、`scanPorts`、`ping` | 适配器启停 Switch；连接关闭确认 |
| 计划任务 | `screen-scheduled-tasks` | ScheduledTaskRow、NewScheduledTaskDialog（SysSwitch 启停/表单校验） | `scheduled_task_service.ScheduledTaskService`（`listTasks`/`setEnabled`/`createTask`，封装 `schtasks` 查询/启停/创建，CSV 解析 + 异常降级） | 启停经 `schtasks /Change`；创建经 `schtasks /Create`；查询为空降级内置默认 |
| 维护任务 | `screen-maintenance` | MaintenanceTaskCard、MaintenanceResultDialog（monospace 输出/耗时） | `maintenance_task_service.MaintenanceTaskService.runTask`（经 CommandExecutor 执行只读/分析命令：chkdsk/sfc/dism/defrag/winsxs/smart） | 命令均为只读/分析模式（`/verifyonly`、`/Analyze`、`/CheckHealth`），不自动修改系统；结果弹窗展示输出 |
| 日志查看 | `screen-logs` | LogRow（级别色）、LogFilter、ExportLogDialog | `log_manager.logEntries`、`getLogsByLevel/Tag`、`clearLogs`、`exportLogs(path)` | 无日志空状态（success 色）；导出路径白名单校验 |
| 性能监控 | `screen-monitoring` | MetricCard ×N、TrendLineChart、GpuCard | `performance_monitor.getCpu/Memory/Disk/Gpu/NetworkData`、`getCpuHistory` 等、`start/stopMonitoring`、`setUpdateInterval` | 2s 轻量更新；60s 整页刷新；失焦降频 |
| 系统信息 | `screen-system-info` | InfoSection（CPU/内存/主板/GPU/网卡/OS/程序/服务）、HealthStatusBadge | `system_info_monitor.getSystemOverview`、`getCpuInfo/MemoryInfo/DisksInfo`、`getSystemHealthStatus` | 健康评分；温度告警 warning |
| 系统优化 | `screen-optimize` | OptimizeCard（视觉/电源/系统保护/启动项）、OptimizeToggle | `system_optimizer.getVisualEffectsSettings/set`、`getPowerSettings/setPowerPlan`、`getSystemProtectionSettings/set`、`getOptimizationSuggestions` | 设置立即持久化 |
| 仪表盘 | `screen-dashboard` | MetricCard ×4、TrendChart、TopProcessTable、QuickActionGrid | 聚合上述模块首屏数据（CPU/Mem/Disk 预取） | 首屏 ≤4 卡 + 1 图 + 1 快捷；>768 单列；>480 仅核心 2 项 |
| 设置 | `screen-settings` | SettingsGroup（外观/扫描清理/更新/隐私安全）、SettingsSwitch、ThemePicker | `lib/providers/settings_provider.dart` | 四象限；更改立即持久化；顶部"已保存"Toast |
| 设计系统 | `screen-components` | 全部基础/复合组件画廊 | — | 令牌可视化自检页 |

---

## 4. Flutter 组件库使用指南

所有已建组件由 `lib/widgets/sysmaster_widgets.dart` 统一导出，令牌源自 `lib/theme/sysmaster_theme.dart`：

```dart
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

SysCard(
  title: '内存',
  icon: Icon(Icons.storage),
  child: const Text('内容'),
);

SysMetricCard(
  label: '内存', value: '42', unit: '%',
  icon: Icons.storage, status: SysMetricStatus.normal,
  sparkline: [30, 35, 42, 38, 45],
);

final ok = await showSysConfirm(
  context: context,
  title: '结束进程',
  message: '确定结束 notepad.exe (PID 1234)？',
  destructive: true,
);
if (ok) { /* terminateProcess */ }

SysToast.show(context, '清理完成', type: SysToastType.success);
```

> 迁移状态：基础组件（第 1 节）已全部建；复合组件（第 2 节）中 SideNav、MetricCard 已建；业务组件（第 3 节）随各模块屏幕迭代迁移。`AppTheme` 已桥接 `SysMasterTheme`，尚未迁移的屏幕也会自动获得新令牌配色。

**版本历史**

| 版本 | 日期 | 内容 | 作者 |
|------|------|------|------|
| 1.0.0 | 2026-07-21 | 初版，基础/复合/业务三层，对接 17 模块 API | 文档与规范工程师 |
| 4.0.0 | 2026-07-21 | 初始化 shadcn/ui Flutter 组件库（SysButton/SysBadge/SysCard/SysTextField/SysProgress/SysConfirmDialog/SysToast/SysSkeleton/SysAccordionItem/SysMetricCard）；`AppTheme` 桥接 `SysMasterTheme`；Dashboard 参考实现 | 设计系统与组件工程师 |
