# SysMaster-Pro 任务看板与执行计划 (Tasks)

**文档版本**: 1.8.155  
**更新日期**: 2026-10-05  
**最后更新时间戳**: 2026-10-05 23:50 (UTC+8)  
**项目状态**: 进行中（T-01 ~ T-16 交付；**代码审查与安全审查已完成，14 项问题已修复**；剩余 T-17 / T-18 已修复待验证 / junkCleanup 决策）  

> **⚠️ 重要更正（2026-10-05 23:50）**：`E:\Program Files\Flutter` 所在的 **E: 盘当前不可访问**（本机仅 C: 盘 + `\\Tanas3` 网络共享盘），`find /c -maxdepth 4 -name flutter.bat` 与 `dart.exe` 搜索均无结果。因此**本轮无法运行 `flutter analyze` / `flutter test`**，所有 Dart 改动以 CI（`build.yml`）结果为准。
>
> 替代验证手段（本轮已采用并全部通过）：
> - **PowerShell 脚本实跑**：把 Dart 内嵌脚本还原成 `.ps1` 后用 `[ScriptBlock]::Create((Get-Content -Raw <file>))` 执行，逐条比对修复前后输出（本机执行策略为 `Restricted`，`.ps1` 不能直接运行；`powershell -Command "...Invoke-Expression..."` 会被安全策略拦截）；
> - **Node 门禁实跑**：`check_version_consistency.mjs`（13 项 = v1.8.155）、`node --check` 5 个 JS 文件；
> - **开发服务器实跑**：验证绑定面与 CORS 收敛（`VIA_LAN_IP=TIMEOUT`、`CORS(evil origin)=null`）。

> **本轮代码审查的核心结论（2026-10-05）**：详见 `docs/code_review/code-review-2026-10-05.md`。**T-12「硬件 S.M.A.R.T. 真实采集」此前的完成结论部分不成立**——`hardware_service_io.dart` 的脚本用 `\"` 在 PowerShell 中做转义（PowerShell 无反斜杠转义），导致主板/OS 采集语句解析失败、被 `G()` 的 `catch{return ''}` 吞成空串，"关于"页长期显示占位数据且无任何异常日志。已修复并实跑验证（修复前 `MB=[] OS=[]`，修复后取到真实值）。另发现顶层与嵌套分隔符冲突导致磁盘子字段静默丢失、`Select-Object -First 1 Name` 连表头一起输出两项解析缺陷。
>
> **审查方法论警告**：`code-reviewer` skill 的自动脚本仅扫描到 19 个 JS 文件，**完全未覆盖 `lib/` 的 49 个 Dart 文件**，而本轮全部真实缺陷都在 Dart 侧。该脚本输出的 3 条"严重问题"经复核**全为误报**（详见报告 §5）。Dart 代码不可依赖自动脚本。

> **历史说明（T-16续，2026-10-05 本轮）**：`startupInspection` 与 `logArchive` 已接入**真实只读** API（新增 `lib/services/startup_inspection{,_io,_web}.dart`、`log_archive{,_io,_web}.dart`，均已实跑验证）；`junkCleanup` 的**伪造释放量 0.85 GB 已移除**，改为如实报失败。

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
| **T-16** | 维护能力真实化（第一步）：**内存整理**接入真实 Windows API（`kernel32!EmptyWorkingSet` 回收进程工作集）；垃圾清理 / 自启巡检 / 日志归档待后续 | P1（高） | 🟡 部分完成（v1.8.153 内存整理；v1.8.155 自启巡检 + 日志归档已真实**只读**化；junkCleanup 待删除策略决策） | 决策 1h + 实现 4h |
| **T-17** | 屏幕级与端到端测试：核心屏幕（仪表盘 / 系统优化 / 进程 / 启动项）渲染与交互、端到端主流程 | P2（中） | ⬜待开始（**本机无 Flutter 工具链，E: 盘不可访问**；需先在有 SDK 的环境或 CI 补测） | 16h |
| **T-18** | 仪表盘响应式缺陷：窄视口（约 800×600）下 CPU 核心格子 `RenderFlex` 溢出 | P2（中） | ✅ 已修复（v1.8.155，列数自适应 + `FittedBox`兜底 + aspectRatio 1.1→2.2；**未经 flutter test 验证**） | 3h |
| **T-19** | **平台调用层失败可见性治理**（本轮审查新增，最高优先）：所有 PowerShell 调用都`catch` 成默认值，是 C-2/H-1/H-2/H-3 四个问题的共同根源。建议引入统一 `PlatformCallResult<T>` 封装，强制调用方处理失败分支，并让"回退到占位数据"在 UI 上可见 | P1（高） | ⬜ 待开始 | 6h |
| **T-20** | **junkCleanup 删除策略决策**（本轮审查新增）：明确回收站软删除 vs 直删，并移除 UI 中 Unlocker /「强制结束进程」的虚假成功提示（见审查报告 M-6，当前点击后不做任何真实操作却提示成功） | P1（高） | ⬜ 待决策 | 决策 1h + 实现 6h |

> **T-14 为何是 P0**：CI（`build.yml`）执行 `flutter test` 门禁，而大重构后 `test/` 仅剩 1 个 9 行冒烟测试，任何回归都会直接漏过。该冒烟测试本身也偏脆弱——断言 `find.text('SysMaster')` 依赖 `main.dart:852` 侧边栏品牌文本，UI 一旦重构即静默失效。
>
> **验证状态（2026-10-04 23:20 更正，2026-10-05 再次更新）**：2026-10-04 时 Flutter 工具链在本机**可用**，T-14 / T-15 / T-16 的新增测试**均已实跑通过**（`flutter test` → `+30: All tests passed!`）。但**2026-10-05 起 E: 盘不可访问，工具链再次不可用**，本轮改动均未经 `flutter test`。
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
- [~] **硬件信息与 S.M.A.R.T. 真实采集**（T-12，**2026-10-05 审查修正：部分不成立**）:
  - 入口 `lib/services/hardware_service.dart`（条件导出，Web 自动回退桩实现）
  - 原生平台实现 `hardware_service_io.dart`：PowerShell + CIM 一次性采集 CPU/GPU/主板/内存/OS/SSD S.M.A.R.T.
  - ⚠️ **此前"异常回退占位数据"的描述掩盖了一个真实缺陷**：脚本用 `\"` 做转义（PowerShell 无反斜杠转义），主板/OS 采集**恒为空**并静默回落占位值。**已修复**（反引号转义 + 字符串拼接），并顺带修正①顶层/嵌套分隔符冲突致磁盘子字段丢失②`Select-Object -First 1 Name` 连表头输出。**已实跑验证**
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
  - ⚠️ **2026-10-05 审查修正**：上条"统计口径"存在盲区——`EmptyWorkingSet` 的异常被 `catch{}` 吞掉，**非管理员运行时每个进程都失败**、差值≈0，旧逻辑却报 `ok=true` +「释放不足 0.01GB」，即把彻底失败说成"本来就够用"。已改为统计**成功回收进程数**（脚本倒数第二行输出），为 0 时如实返回 `ok=false` 并提示以管理员身份重试。**已实跑验证**（本机 `RECLAIMED=0`，新逻辑正确判失败）
  - `MaintenanceExecutor.run()` 改为 `Future<MaintenanceResult> async`，`memoryTrim` 委托 `MemoryTrimService.trim()`；`main.dart` 的 `_runIdleTriggeredTasks`（空闲触发）与 `_handleTrimMemory`（UI 手动/游戏加速）均改为 `await` 真实执行
  - 失败语义：退出码非 0 / 超时 / 异常 / 输出不可解析 → `ok=false`、`freedGB=0`、原因写入审计日志与 SnackBar；**移除原「固定 2.4 GB」假数据**，指标与累计值不再被虚假更新
  - 依赖约束：PowerShell 脚本写在 Dart 原始字符串中（`$PID` / `$_.` 不会被插值），`@'` here-string 头后紧跟换行；`onTrimMemory` 为 `VoidCallback`，Dart 允许 `Future<void> Function()` 赋值
  - 测试同步：`test/services/maintenance_executor_test.dart` 改为 async；`memoryTrim` 断言由固定值改为契约断言（成功则 `freedGB >= 0`，失败则 `freedGB == 0` 且原因非空）
  - **已实跑验证**：`flutter test` 实测 memoryTrim 真实执行 PowerShell（`Add-Type` 声明 + `EmptyWorkingSet`）并按契约返回，30 用例全部通过（约 19s，其中该用例占约 15s）
- [x] **T-16 续：自启巡检 / 日志归档真实只读化**（v1.8.155，**已实跑验证**）:
  - 新增 `lib/services/startup_inspection.dart`（条件导出 + `StartupInspectionResult`）、`startup_inspection_io.dart`、`startup_inspection_web.dart`
  - 巡检范围与「启动项管理」页三类来源对齐：注册表 `HKLM` / `WOW6432Node` / `HKCU` 三处 `Run` 键 + 两个启动文件夹的 `.lnk` 计数；**纯只读**，不写注册表、不禁用任何自启项
  - 新增 `lib/services/log_archive.dart`（条件导出 + `LogArchiveResult`）、`log_archive_io.dart`、`log_archive_web.dart`
  - 扫描 `%TEMP%` 下早于保留期（默认 30 天，`retentionDays <= 0` 回退兜底）的 `*.log`，**只统计数量与体积，不删除不移动**
  - 两者**刻意不输出自启项明细**（含用户名与安装路径），只输出聚合计数，避免明细经审计日志落盘构成敏感信息泄露
  - 实跑输出：`RUNKEY_COUNT=4` / `STARTUP_LNK=0`；`EXPIRED_COUNT=0` / `EXPIRED_MB=0`
- [~] **T-16 续：垃圾清理真实化**：需先确认删除策略（回收站软删除 vs 直删），风险高于内存整理 → 已单列为 **T-20**
  - 本轮已**移除 `junkCleanup` 硬编码的 `freedGB: 0.85`**（会让「今日已累计优化」看板每次空闲触发凭空 +0.85 GB），改为 `ok=false` + 如实说明未接入真实删除能力
  - 测试同步：`test/services/maintenance_executor_test.dart` 删除对 0.85 的断言，改为契约断言
- [ ] **T-17**：见 §2，需 Flutter 工具链环境后实施

---

## 4. 代码审查与安全性审查（2026-10-05，v1.8.155）

完整报告：**`docs/code_review/code-review-2026-10-05.md`**（15 项问题：严重 2 / 重要 7 / 一般 6；14 项已修复）。

- [x] **安全：开发服务器绑定面暴露**（严重）——`server/index.js` 的 `HOST` 由硬编码 `0.0.0.0` 改为 `process.env.HOST || '127.0.0.1'`；`cors()`（等价 `ACAO: *`）收敛为仅回环来源；`express.json()` 补 `limit: '64kb'`；补统一错误处理中间件。**实跑验证**：`VIA_LAN_IP=TIMEOUT`、`CORS(evil origin)=null`
- [x] **硬件采集静默失效**（严重）——PowerShell 无反斜杠转义，`\"` 使主板/OS 采集语句解析失败并被 `G()` 吞成空串。已修复 + 实跑验证
- [x] **硬件采集解析丢字段**（重要 ×2）——顶层/嵌套分隔符冲突致磁盘子字段静默丢失；`Select-Object -First 1 Name` 连表头输出。已修复 + 实跑验证
- [x] **内存整理把权限失败误报为成功**（重要）——见 §3T-16 条目
- [x] **`build()` 期间修改 State**（重要）——`_selectedIndex` 修正移入 `didUpdateWidget`，`build()` 内仅 `clamp` 兜底 + `addPostFrameCallback` 延迟回写
- [x] **`firstWhere` 无 `orElse` 崩溃**（重要）——3 处改为 `where(...).isEmpty` 守卫
- [x] **嵌套 `setState`**（重要）——5 处拆为顺序调用
- [x] **「一键复制报告」从未写剪贴板**（重要）——虚假成功提示，已接入 `Clipboard.setData`；并删除报告中硬编码的虚假 OS 信息
- [x] **`setState() called after dispose()`**（一般）——`_addLog` 与空闲触发链路补 `mounted` 守卫
- [x] **内存整理可重入**（一般）——新增 `_trimInFlight` 守卫
- [x] **T-18 仪表盘核心格子溢出**（一般）——列数自适应 + `FittedBox`兜底
- [ ] **M-6 Unlocker /「强制结束进程」虚假成功**（一般，**未修**）——涉及句柄枚举与进程终止等高危系统调用，需先决策 → 已单列为 **T-20**

> **审查方法论警告**：`code-reviewer` skill 的自动脚本仅扫描 19 个 JS 文件，**完全未覆盖 `lib/` 的 49 个 Dart 文件**，而本轮全部真实缺陷都在 Dart 侧；其输出的 3 条"严重问题"经复核**全为误报**。Dart 代码不可依赖自动脚本，须人工审查。
