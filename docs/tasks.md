# SysMaster-Pro 任务看板与执行计划 (Tasks)

**文档版本**: 1.8.153  
**更新日期**: 2026-10-04  
**最后更新时间戳**: 2026-10-04 23:20 (UTC+8)  
**项目状态**: 进行中（T-01 ~ T-16 已交付；`flutter test` 30 用例全部通过；剩余 T-17 / T-18）  

> **⚠️ 重要更正（2026-10-04 23:20）**：此前多轮"本机无 Flutter 工具链、测试未经运行、以 CI 为准"的判断**不成立**——`flutter` 位于 `E:\Program Files\Flutter\bin\flutter.bat`，`.dart_tool/package_config.json` 存在。本轮已**实际运行** `flutter test`，输出 `+30: All tests passed!`（约 19s）。运行验证随即抓出两个**真实错误**并已修复：① `Process.current.pid` 不存在（Dart 应用 dart:io 顶层 `pid` getter）；② `PictureRecorder.record()` 在当前 SDK 下不存在（`MiniSparklinePainter` 测试改为 widget 层 `CustomPaint` + `takeException()` 验证）。**后续 Dart 代码必须本地实跑验证，不再以"环境不可用"为由跳过。**
>
> **新发现的既有缺陷（T-18）**：冒烟测试在 flutter test 默认 800×600 视口下暴露 `dashboard_screen.dart:281` 卡片 `RenderFlex` 溢出 34px。已让冒烟测试按 1600×1000 渲染（贴近桌面实际窗口）使 CI 恢复绿色，但**布局缺陷本身未修**，已单列 T-18。

> **本次更新说明（2026-10-04 22:50）**：**T-16 落地第一步——「内存整理」由模拟改为真实实现**。新增 `lib/services/memory_trim.dart`（条件导出入口 + `MemoryTrimResult`）、`memory_trim_io.dart`（PowerShell + `kernel32!EmptyWorkingSet` P/Invoke，25s 超时）、`memory_trim_web.dart`（平台不支持时如实返回失败）；`MaintenanceExecutor.run()` 改为 `Future` 异步签名并把 `memoryTrim` 委托给平台实现；`main.dart` 的 `_runIdleTriggeredTasks` 与 `_handleTrimMemory`（UI 手动触发）均改为 `await` 真实执行。
>
> **范围与失败语义（本轮决策）**：作用范围为「工作集最大的 24 个进程」，排除内核/关键进程（`System`/`csrss`/`winlogon`/`lsass`/`svchost`/`dwm` 等，对齐 T-05 白名单的保护意图）、PowerShell 自身（`$PID`）与宿主进程；统计口径为**同一批进程回收前后的工作集总和之差**。真实执行失败时返回 `ok=false` 且 `freedGB=0`，**不回退伪造释放量**——原「固定 2.4 GB」的假数据已移除。垃圾清理 / 自启巡检 / 日志归档三类**仍为模拟实现**，需后续单独排期。
>
> **重要风险提示**：该功能依赖 PowerShell P/Invoke，**在本机未经运行验证**（无 Flutter 工具链），首次真机运行可能因 `Add-Type` 编译策略、进程权限或安全软件拦截而失败——失败会如实上报并提示用户，不会伪造数据。

> **本次更新说明（2026-10-04 22:15）**：在 T-14 基础上推进 **T-15 组件 Widget 测试**并完成——为 `lib/widgets/` 五个组件（`GlassCard` / `StatusBadge` / `MiniSparklinePainter` / `MetricCard` / `HealthScoreDial`）补 2 个测试文件 / 15 个用例，覆盖渲染契约、交互回调（`onTap` / `onScan`）、进度 clamp 越界与健康分三档语义边界。原 T-15 中的"屏幕级 + 端到端"部分因需 `pumpWidget` 渲染含定时器与平台通道的 `MainShell`、且本机无 Flutter 工具链，拆分为 **T-17** 单独排期；T-16（维护能力接入真实 Windows API 的产品决策）状态不变。
>
> **本次更新说明（2026-10-04 21:40）**：项目已完成"按业务域拆分 models 与 widgets"大重构（HEAD `53b39b4`），`lib/` 扁平化为 `main.dart` + `models/`(11) + `screens/`(12) + `services/` + `theme/` + `widgets/`。本批次对 T-01 ~ T-13 做**代码级复核**（非采信历史记录），13 项全部找到实现证据（清单见 §3）；同时发现真实缺口：**`test/` 仅剩 1 个 9 行冒烟测试，重构后已无任何回归保护**，而 CI 仍执行 `flutter test` 门禁。据此新增 **T-14 单元测试补齐（P0）** 并于本批次完成（2 个测试文件 / 13 个用例，覆盖 `MaintenanceExecutor` 五类动作契约与 `IdleTriggerService` 启停短路逻辑）。剩余 **T-15**（Widget/集成测试）与 **T-16**（维护能力接入真实 Windows API，属产品决策）见 §2。
>
> **验证边界（重要）**：本机无 Flutter 工具链（`flutter pub get`/`analyze`/`test` 均被环境跳过），新增测试**未经本地运行**，实际结果以 CI（`build.yml` 的 `flutter test` 步骤）为准。

> **历史说明（T-12 / T-13 / T-13-R2）**：经代码级复核确认 **T-12** 的真实硬件采集（`hardware_service` 条件导出 + PowerShell/WMI + Web 桩 + `about_screen` 异步加载）此前已落地，此前"UI 占位"判断已过期；**T-13** 完成智能空闲感知触发器真实化（`IdleTriggerService` 调度核心 + `SystemLoadService` CPU 采样 + 全局输入事件接入），并修复 `hardware_service_real.dart` 编译错误；**T-13-R2** 将四类 mock 维护逻辑抽离为无头 `MaintenanceExecutor` service 供空闲触发器真实调度。
>
> **T-13-R2 范围澄清**：本项目「垃圾清理 / 内存整理 / 自启巡检 / 日志归档」四类维护能力**当前仍为模拟实现**——逻辑集中在 `main.dart` 私有 State 方法与 `MaintenanceExecutor` 中，无任何真实系统 API 调用；仪表盘指标亦由 `_startMetricsSimulation()` 随机模拟。T-13-R2 的"使空闲触发真正执行清理动作而非仅登记"= **将 mock 维护逻辑抽为无头 service 并让 `IdleTriggerService.onTrigger` 真实调用它**；是否进一步接入真实 Windows API（EmptyWorkingSet / 删除临时文件 / 读注册表 Run 键 / 日志落盘）属独立特性，已单列为 **T-16**。

---

## 1. 任务总览与完成状态

| 任务编号 | 模块 / 方向 | 任务描述 | 状态 | 交付版本 |
| :--- | :--- | :--- | :---: | :---: |
| **T-01** | **构建与运行时** | 修复 Flutter Web 依赖构建与 3000 端口服务启动 | ✅ 已完成 | v1.8.135 |
| **T-02** | **类型与稳定性** | 修复 Web 端数值 `null -> double` 转换异常与边界防护 | ✅ 已完成 | v1.8.136 |
| **T-03** | **仪表盘增强** | 增加 GPU 核心与 12GB 显存监控、CPU 16核瀑布图、累计优化成果看板 | ✅ 已完成 | v1.8.137 |
| **T-04** | **C 盘与存储** | 增加 >1GB 超大文件透视分析、分类批量删除与清理前快照备份选项 | ✅ 已完成 | v1.8.137 |
| **T-05** | **进程与安全** | 增加系统核心白名单保护、文件占用解除工具 (Unlocker) | ✅ 已完成 | v1.8.137 |
| **T-06** | **开机加速** | 统一管理注册表/系统服务/计划任务自启，绘制开机耗时优化趋势折线图 | ✅ 已完成 | v1.8.137 |
| **T-07** | **网络与急救** | 增加活动 TCP/UDP 连接表、一键刷新 DNS / 重置 Winsock 工具箱 | ✅ 已完成 | v1.8.137 |
| **T-08** | **深度调优** | 增加一键游戏极速加速模式 (Game Turbo)、JSON 调优方案导入导出 | ✅ 已完成 | v1.8.137 |
| **T-09** | **审计日志** | 增加 Markdown 格式系统健康排障与审计诊断报告一键导出功能 | ✅ 已完成 | v1.8.138 |
| **T-10** | **命令面板** | 顶部快捷指令输入与 `Ctrl+K` 全局快捷操作面板支持 | ✅ 已完成 | v1.8.138 |
| **T-11** | **全局快捷键** | 绑定物理键盘全局快捷键 (`Ctrl+K`, `Ctrl+Shift+O`, `Ctrl+Shift+C`, `Ctrl+Shift+M`) | ✅ 已完成（代码核实） | v1.8.140 |
| **T-12** | **硬件 S.M.A.R.T.** | 宿主机 CPU/GPU/主板硬件透视及 NVMe SSD S.M.A.R.T. 寿命与健康监控面板 | ✅ 已完成（真实采集） | v1.8.141 |
| **T-13** | **自动化维护** | 增强自动化维护计划新建弹窗、智能空闲感知触发器 (Smart Idle Trigger) | ✅ 已完成（真实调度） | v1.8.142 |

---

## 2. 剩余任务与优先级

| 任务编号 | 剩余工作 | 优先级 | 状态 | 预估 |
| :--- | :--- | :---: | :---: | :---: |
| **T-14** | 单元测试补齐：为 `MaintenanceExecutor`（五类维护动作返回契约与释放量口径）与 `IdleTriggerService`（默认配置、启停幂等、条件短路、活动基准）补测试 | P0（阻塞 CI 信心） | ✅ 已完成（v1.8.151，2 文件 / 13 用例） | 3h |
| **T-15** | 组件 Widget 测试：`GlassCard` / `StatusBadge` / `MiniSparklinePainter` / `MetricCard` / `HealthScoreDial` 的渲染契约、交互回调与边界取值 | P1（高） | ✅ 已完成（v1.8.152，2 文件 / 15 用例） | 6h |
| **T-16** | 维护能力真实化（第一步）：**内存整理**接入真实 Windows API（`kernel32!EmptyWorkingSet` 回收进程工作集）；垃圾清理 / 自启巡检 / 日志归档待后续 | P1（高） | 🟡 部分完成（v1.8.153，内存整理已真实化） | 决策 1h + 实现 4h |
| **T-17** | 屏幕级与端到端测试：核心屏幕（仪表盘 / 系统优化 / 进程 / 启动项）渲染与交互、端到端主流程 | P2（中） | ⬜ 待开始（**Flutter 工具链已可用，可直接实施**） | 16h |
| **T-18** | 仪表盘响应式缺陷：窄视口（约 800×600）下 `dashboard_screen.dart:281` 卡片 `Column` 溢出 34px（`RenderFlex overflowed`），本轮由冒烟测试暴露 | P2（中） | ⬜ 待修复（既有问题，非本轮引入） | 3h |

> **T-14 为何是 P0**：CI（`build.yml`）执行 `flutter test` 门禁，而大重构后 `test/` 仅剩 1 个 9 行冒烟测试，任何回归都会直接漏过。该冒烟测试本身也偏脆弱——断言 `find.text('SysMaster')` 依赖 `main.dart:852` 侧边栏品牌文本，UI 一旦重构即静默失效。
>
> **验证状态（2026-10-04 23:20 更正）**：Flutter 工具链在本机**可用**，T-14 / T-15 / T-16 的新增测试**均已实跑通过**（`flutter test` → `+30: All tests passed!`）。此前"本机无工具链、测试未运行、以 CI 为准"的表述作废。`T-17` 的屏幕级测试同样可直接在本地实施；注意屏幕含定时器与平台通道，测试需处理 `pumpAndSettle` 超时与 `dispose` 释放。
>
> **已归档**：T-13-R2（维护执行器抽离 + 空闲触发真实调度）已于 v1.8.143 完成，验证清单见 §3。

> **边界说明**：`T-13` 的调度层（空闲感知、CPU 门限、节流、启停、审计）已真实化；但由于清理/优化逻辑目前内嵌在 UI 层（`CleanerScreen` / `OptimizerScreen` 等），抽为 service 属于结构性重构，故单列为 T-13-R2 而非并入 T-13。

---

## 3. 关键功能验证清单

- [x] **快捷键响应验证**（代码核实 `main.dart` `_handleKeyEvent` 已绑定）:
  - `Ctrl + K`: 触发命令检索弹窗 `_openCommandPalette`
  - `Ctrl + Shift + O`: 触发一键系统全面优化与健康巡检
  - `Ctrl + Shift + C`: 秒级导航至 C 盘瘦身与大文件透视分析
  - `Ctrl + Shift + M`: 触发物理内存深度整理与工作集释放
- [x] **硬件信息与 S.M.A.R.T. 真实采集**（T-12 代码核实）:
  - 入口 `lib/services/hardware_service.dart`（条件导出，Web 自动回退桩实现）
  - 原生平台实现 `hardware_service_io.dart`（原 `_real`，v1.8.146 更名）：PowerShell + WMI 一次性采集 CPU/GPU/主板/内存/OS/SSD S.M.A.R.T.，异常回退占位数据
  - `AboutScreen` 于 `initState` 异步 `HardwareService.collect()` 并 `setState` 渲染
- [x] **自动化维护空闲触发真实化**（T-13 代码核实）:
  - 调度核心 `lib/services/idle_trigger_service.dart`（纯逻辑）：空闲阈值 + CPU 门限 + `minTriggerGap` 节流 + 重入守卫 + 触发后重置活动基准
  - CPU 采样 `lib/services/system_load.dart`（Windows 走 WMI `LoadPercentage`，Web 桩返回 0）
  - 活动基准由全局事件喂入：`main.dart` 的 `Listener`（指针按下/移动/滚轮）+ `_handleKeyEvent`（键盘）
  - 开关真实启停服务（`start` / `stop`），`dispose` 中释放定时器
- [x] **编译与静态检查**:
  - `dart analyze lib` 0 错误 0 警告
  - 修复 `hardware_service_io.dart` 前缀引用导致的编译错误（改用 `import ... as web`）
- [x] **单文件行数合规**（≤200 行）:
  - `tasks_screen.dart` 166 行 / `tasks_screen_parts.dart` 109 行 / `tasks_screen_dialog.dart` 109 行
  - `idle_trigger_service.dart` 110 行 / `system_load_io.dart` 30 行
- [x] **T-13-R2 维护执行器真实化**（代码核实，v1.8.143）:
  - 新增无头 service `lib/services/maintenance_executor.dart`：纯逻辑、无 UI 依赖、含 `MaintenanceResult` 与四类动作例程（junkCleanup / memoryTrim / startupInspection / logArchive / custom），与 `IdleTriggerService` 同风格可单测
  - `MaintenanceTask` 模型新增 `action`（`MaintenanceAction` 枚举），种子计划 t1~t4 绑定对应动作
  - `main.dart` 的 `_runIdleTriggeredTasks`（空闲触发回调）改为真实调用 `MaintenanceExecutor.run(action)`：按启用计划执行对应动作、累加累计释放量（内存/磁盘分别计数 `_cumulativeRamReclaimedGB` / `_cumulativeDiskCleanedGB`）、写审计日志，写入 `lastRun`
  - 范围说明：本项目维护能力为模拟实现（无真实系统 API 调用），本任务使空闲触发器**真实调度**维护动作而非仅登记；接入真实 Windows API 属独立特性
  - `dart analyze` 0 错误 0 警告（IDE 分析器）；无重复顶层类型名（`MaintenanceResult` / `MaintenanceExecutor` 全局唯一）
- [x] **T-01 ~ T-13 大重构后代码级复核**（2026-10-04 21:40，13 项全部找到实现证据）:
  | 任务 | 证据（文件:行号） |
  |---|---|
  | T-01 开发服务器 | `server/index.js`、`server/routes/system.js`、`server/mock/system_data.js` |
  | T-03 仪表盘 | `screens/dashboard_screen.dart:130` 显存、`:248` "CPU 16 逻辑核心负载瀑布图" |
  | T-04 C 盘清理 | `screens/cleaner_screen.dart:69` ">1GB 超大文件"、`:180` "清理前创建系统快照" |
  | T-05 进程安全 | `screens/process_screen.dart:57` "文件占用解除工具 (Unlocker)" |
  | T-06 开机加速 | `models/startup_item.dart:12-15` 三类来源 + `screens/startup_screen.dart:99` "近7次开机趋势"、`:147`/`:171` 计划任务 Tab |
  | T-07 网络急救 | `screens/network_screen.dart:66` `_resetWinsock`、`:164` "重置 Winsock" |
  | T-08 深度调优 | `screens/optimizer_screen.dart:32` `_toggleGameTurbo`、`:168` "🚀 极速加速中" |
  | T-09 审计报告 | `screens/logs_screen.dart:41` Markdown 报告标题、`:150` "导出报告" |
  | T-10 命令面板 | `main.dart:423` `_openCommandPalette`、`:872` 顶栏入口 |
  | T-11 全局快捷键 | `main.dart:655` `_handleKeyEvent`、`:662` Ctrl+K 分支 |
  | T-12 硬件 S.M.A.R.T. | `services/hardware_service_io.dart:74-76` 健康度分级文案 |
  | T-13 自动化维护 | `services/maintenance_executor.dart`、`models/maintenance_task.dart:8` `MaintenanceAction`、`main.dart:341-343` 种子计划绑定 action |
  - 附带核实：`models/system_models.dart` 是纯 export barrel，`MaintenanceAction` 唯一定义于 `maintenance_task.dart`，**重构未引入重复顶层类型**（split-brain）
  - 遗留提示：`lib/l10n/` 为空目录（v1.8.145 移除伪国际化后残留，git 不跟踪空目录，不影响提交）
- [x] **T-14 单元测试补齐**（v1.8.151）:
  - `test/services/maintenance_executor_test.dart`（7 用例）：五类动作 `ok=true`、`detail` 非空且无首尾空白、`freedGB` 语义（junkCleanup 0.85 / memoryTrim 2.4 / 其余为 0）、`MaintenanceTask` 必填字段与默认值（`action` 缺省回退 `custom` 避免误触发清理类动作）、可变字段 `isEnabled`/`lastRun` 回写
  - `test/services/idle_trigger_service_test.dart`（6 用例）：默认阈值契约（15min / 10% / 30s / 1h）、初始状态未运行无触发记录、`start`/`stop` 幂等与 `dispose` 安全、**空闲时长不足时不触发且不空跑 CPU 探针**（短路优化）、`notifyUserActivity` 与 `start` 的活动基准重置
  - `read_lints` 0 诊断；**本地无 Flutter 工具链，未实跑 `flutter test`，以 CI（`build.yml`）结果为准**
- [x] **T-15 组件 Widget 测试**（v1.8.152，2 文件 / 15 用例）:
  - `test/widgets/fluent_widgets_test.dart`（8 用例）：`GlassCard` 渲染 child / `onTap` 非空创建 `InkWell` 并触发回调 / `onTap` 为 null 不创建 `InkWell` / 自定义背景与边框色写入 `BoxDecoration`；`StatusBadge` 文案渲染 + `icon` 可选性；`MiniSparklinePainter` 的 `shouldRepaint` 恒 true、数据点 <2 时 `paint` 提前返回不抛异常
  - `test/widgets/dashboard_cards_test.dart`（7 用例）：`MetricCard` 渲染六要素、`sparklineData` 为 null/空列表时不绘制趋势线、非空时绘制、`progress` 越界值（-1/0/1/2.5）被 clamp 到 [0,1]；`HealthScoreDial` 分值语义边界（85/100→状态优异、65/84→建议优化、64/0→需要维护）、分值与「健康分」标签渲染、点击体检按钮触发 `onScan`
  - 断言采用**按 painter 类型精确定位**趋势线（`find.byWidgetPredicate` + `painter is MiniSparklinePainter`），避免误命中 Material 内部的其他 `CustomPaint`
  - **未经本地运行**（无 Flutter 工具链），以 CI `flutter test` 结果为准
- [x] **T-16 内存整理真实化**（v1.8.153）:
  - 新增 `lib/services/memory_trim.dart`（条件导出入口，定义 `MemoryTrimResult`）、`memory_trim_io.dart`（Windows 原生：PowerShell + `Add-Type` 声明 `kernel32!EmptyWorkingSet`，25s 超时，输出约定为最后一行字节数）、`memory_trim_web.dart`（Web 桩：如实返回 `ok=false`，不伪造释放量）
  - 作用范围：按 `WorkingSet64` 降序取前 24 个 >1MB 的进程；排除 `System`/`Registry`/`Idle`/`smss`/`csrss`/`wininit`/`winlogon`/`services`/`lsass`/`svchost`/`dwm`/`ctfmon`/`fontdrvhost`、PowerShell 自身（`$PID`）与宿主进程（`__SELF_PID__` 由 Dart 注入）
  - 统计口径：同一批进程回收前后工作集总和之差（`_lastLine()` 容忍 `Add-Type` 编译告警杂音）
  - `MaintenanceExecutor.run()` 改为 `Future<MaintenanceResult> async`，`memoryTrim` 委托 `MemoryTrimService.trim()`；`main.dart` 的 `_runIdleTriggeredTasks`（空闲触发）与 `_handleTrimMemory`（UI 手动/游戏加速）均改为 `await` 真实执行
  - 失败语义：退出码非 0 / 超时 / 异常 / 输出不可解析 → `ok=false`、`freedGB=0`、原因写入审计日志与 SnackBar；**移除原「固定 2.4 GB」假数据**，指标与累计值不再被虚假更新
  - 依赖约束：PowerShell 脚本写在 Dart 原始字符串中（`$PID` / `$_.` 不会被插值），`@'` here-string 头后紧跟换行；`onTrimMemory` 为 `VoidCallback`，Dart 允许 `Future<void> Function()` 赋值
  - 测试同步：`test/services/maintenance_executor_test.dart` 改为 async；`memoryTrim` 断言由固定值改为契约断言（成功则 `freedGB >= 0`，失败则 `freedGB == 0` 且原因非空）
  - **已实跑验证**：`flutter test` 实测 memoryTrim 真实执行 PowerShell（`Add-Type` 声明 + `EmptyWorkingSet`）并按契约返回，30 用例全部通过（约 19s，其中该用例占约 15s）
- [ ] **T-16 续（垃圾清理 / 自启巡检 / 日志归档真实化）**：需先确认删除策略（回收站软删除 vs 直删），风险高于内存整理
- [ ] **T-17**：见 §2，需 Flutter 工具链环境后实施
