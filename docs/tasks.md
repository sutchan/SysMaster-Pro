# SysMaster-Pro 任务看板与执行计划 (Tasks)

**文档版本**: 1.8.146  
**更新日期**: 2026-10-04  
**最后更新时间戳**: 2026-10-04 (UTC+8)  
**项目状态**: 进行中（T-12 / T-13 / T-13-R2 均已交付，余下为特性扩展）  

> **本次更新说明**：经代码级复核确认 **T-12** 的真实硬件采集（`hardware_service` 条件导出 + PowerShell/WMI + Web 桩 + `about_screen` 异步加载）此前已落地，此前"UI 占位"判断已过期；本批次同时完成 **T-13** 智能空闲感知触发器的真实化（新增 `IdleTriggerService` 调度核心 + `SystemLoadService` CPU 采样 + 全局输入事件接入），并顺带修复了 `hardware_service_real.dart` 的编译错误。T-12 / T-13 状态由「部分完成」更新为「已完成」，剩余工作转为各维护动作的执行器深化（见下方 T-13-R2）。
>
> **T-13-R2 范围澄清（2026-10-04）**：代码级复核确认，本项目的「垃圾清理 / 内存整理 / 自启巡检 / 日志归档」四类维护能力**当前均为 mock**——逻辑内嵌在 `main.dart` 的私有 State 方法（`_handleClean` / `_handleTrimMemory` / `_handleToggleStartup` / `_addLog`），仅修改内存状态与弹 SnackBar，无任何真实系统 API 调用；仪表盘指标亦由 `_startMetricsSimulation()` 随机模拟。因此 T-13-R2 的"使空闲触发真正执行清理动作而非仅登记"在本应用语境下 = **将上述 mock 维护逻辑抽离为无头 `MaintenanceExecutor` service，并让 `IdleTriggerService` 的 `onTrigger` 真实调用它**（按各启用计划执行对应动作、累加累计释放量、写审计日志），而非仅把 `lastRun` 改为时间戳。是否进一步改为调用真实 Windows API（EmptyWorkingSet / 删除临时文件 / 读注册表 Run 键 / 日志落盘）属更大的独立特性，不在本任务范围。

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

| 任务编号 | 剩余工作 | 优先级 | 状态 |
| :--- | :--- | :---: | :---: |
| **T-13-R2** | 维护计划**执行器**深化：将内嵌于 `main.dart` 的 mock 维护逻辑（垃圾清理 / 内存整理 / 自启巡检 / 日志归档）抽离为无头 `MaintenanceExecutor` service，并让 `IdleTriggerService.onTrigger` 真实调用它，使空闲触发真正执行清理动作而非仅更新 `lastRun` 时间戳 | P1（中） | ✅ 已完成（v1.8.143） |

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
