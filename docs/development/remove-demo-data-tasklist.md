# 去除演示数据 / 检测接入真实机器数据 — 开发任务清单

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；v2.0 切换后本文按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

（历史任务清单，已完成/归档；进行中任务见 [tasks.md §0](../tasks.md)。）

- **状态**：已完成实施（2026-09-14，版本 v1.8.131）
- **日期**：2026-09-14
- **负责人**：待分配
- **关联决策**：仅清理 `lib/` 业务数据；`prototype/*.html` 不动。（注：`component_showcase_screen` 已于 v1.8.132 从应用 UI 移除——它是原型规范而非应用功能。）

## 实施结果

- 任务 1–4 全部完成，`read_lints` 0 诊断，新增 `test/modules/startup_boot_time_parser_test.dart`。
- 任务 5 版本 bump：`pubspec.yaml` 1.8.130 → 1.8.131，`CHANGELOG.md` 新增小节，`README.md` 徽章/页脚同步。
- CI 四道门禁（gen-l10n → analyze → test → build windows --release）需由 CI 复跑验证（本地环境跳过 flutter 命令）。

## 背景与目标

SysMaster-Pro 是 Windows 系统监控应用，绝大多数检测已通过 PowerShell / CIM / 注册表 / schtasks 接入真实机器数据（约 50 处命令调用）。但仍有 3 处写死假数据（含 1 处含糊的乐观默认），本任务清单用于系统性移除这些演示数据，使全部检测均基于真实机器数据，采集失败时不展示假数据而改显式空/错误态。

## 范围

| 项 | 处理 |
|----|------|
| `lib/` 业务假数据 | ✅ 清理 |
| `component_showcase_screen.dart`（UI 组件库，无机器数据） | ❌ 不动 |
| `prototype/*.html`（解耦设计原型，自带 mock） | ❌ 不动 |
| `MaintenanceTask.defaults`（预设维护任务，命令真实、仅 note 文案为示意） | ⏸ 超出范围，按需追加 |

## 任务 1 — 移除进程样本假数据

**目标**：删除 `_sampleProcesses()` 模拟进程，真实采集失败时返回空列表而非样本。

- 删除 `lib/services/system/process_manager_samples_mixin.dart`（整文件，含 `_sampleProcesses()`）
- `lib/services/system/process_manager_service.dart`：移除 `part 'process_manager_samples_mixin.dart';` 指令
- `lib/services/system/process_manager_listing_mixin.dart:19-29`：两处 fallback 改为
  - 真实为空 → 返回 `[]`
  - 异常 → `logError` 后返回 `[]`，不再回退样本
- **已核实**：除 listing mixin 外无其它引用 `_sampleProcesses`

## 任务 2 — 移除计划任务默认值假数据

**目标**：删除 `ScheduledTask.defaults` 写死任务，schtasks 失败/空时返回空列表。

- `lib/models/scheduled_task.dart:86`：删除 `ScheduledTask.defaults`
- `lib/modules/scheduled_task_service.dart:25/28/34/42`：四处 `return ScheduledTask.defaults` 改为返回 `[]`（保留 `dev.log` 错误日志）
- **已核实**：0 测试 / 其它引用 `ScheduledTask.defaults`

## 任务 3 — 启动耗时统计接入真实事件日志（实质开发）

**目标**：用真实启动耗时替换硬编码 `totalStartupTime=45s` / `criticalPathTime=30s` 及每项 `startTime:5s` 占位。

- 删除 `lib/modules/startup_manager_query_mixin.dart:161-162,168-169,174-188` 的硬编码常数
- 新增**纯解析函数**（库级私有，便于单测）：从 `Microsoft-Windows-Diagnostics-Performance/Operational` 的 **EventID=100** 解析 `BootTime` / `MainPathBootTime`
- 新增查询函数 `_getLastBootDuration()`：执行
  `wevtutil qe Microsoft-Windows-Diagnostics-Performance/Operational /q:"*[System[(EventID=100)]]" /f:text /c:1`
  - 失败 / 超时 → 返回 `null`
- `getStartupTimeStats()`：
  - 成功 → `totalStartupTime = 解析 BootTime`、`criticalPathTime = 解析 MainPathBootTime`
  - 失败 / 异常 → 返回 `StartupTimeStats(Duration.zero, Duration.zero, [])`，**不给假 30s/20s**
- 补 `test/` 单测覆盖 `_parseBootDuration`（真实 wevtutil 输出样例）
- **约束**：遵守跨 mixin 调用铁律——新函数若被其它分片调用，须在 `on` 基类声明抽象桩

## 任务 4 —（建议）健康分乐观默认

**目标**：避免采集全失败时误导用户。

- `lib/modules/system_info_monitor.dart:139` `getSystemHealthStatus` 全失败兜底：不再返回假满分 `performanceScore:100` + 全 `normal`，改为显式错误态（如返回带 `isError` 标记的对象或 `null`），由 UI 展示「检测不可用」

> 是否纳入本次待确认（建议纳入）。

## 任务 5 — 验证与收尾

- `flutter analyze`（CI 门禁，不加 `--fatal-infos`）+ 本地 `read_lints` 0 诊断
- `flutter test` 全绿（含任务 3 新单测）
- 全局搜索确认无残留 `_sampleProcesses` / `ScheduledTask.defaults` / 硬编码启动耗时占位
- 版本 bump（`pubspec.yaml` 单一来源）：
  - `pubspec.yaml` `version` 升 patch
  - `CHANGELOG.md` 新增对应小节
  - `README.md` 版本徽章 / 页脚同步
  - 源文件无统一头注释版本，仅同步上述单一来源

## 验收标准

- [ ] 应用在任何检测模块均不展示写死进程 / 计划任务 / 启动耗时假数据
- [ ] 真实 Windows 上所有检测经 PowerShell/CIM/注册表取数正常
- [ ] 采集失败时 UI 显式空 / 错误态，无静默假数据
- [ ] CI 四道门禁（gen-l10n → analyze → test → build windows --release）通过
