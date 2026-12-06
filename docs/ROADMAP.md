# 发展路线图（Roadmap）

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**作者**: Sut
**对应应用版本**: 1.8.225

> 本文件是项目**战略方向 / 非目标 / 状态定义**的单一来源（路线图）。**任务追踪已迁出**：所有任务（剩余 / 未完成 / 路线图 R-01~R-13）现统一在 [`docs/tasks.md`](tasks.md) 追踪（R 任务见 §1），本文件不再承载任务表。历史 OpenSpec 规范（`openspec/specs/`，R-13 前的 Flutter/Dart 需求锚点）已归档，仅供回溯。状态定义见 §1。
>
> **🟢 纯 Rust 主线（R-13 / M-24 已完成，当前版本以仓库根 `VERSION` 为准）**：项目已从 Flutter/Dart 全面迁移至 **Rust（`crates/` 工作区）**；桌面 UI 为**纯 Rust（Iced 0.14，`crates/sm-ui`）**，`site/` 仅作独立项目介绍页（纯 HTML），**无 Node/React 构建步骤**，且由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（硬约束见 [`openspec/AGENTS.md`](openspec/AGENTS.md) §0）。`src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）。原 Flutter 专项（R-02/R-04/R-07/R-08/R-09）已随 Dart 栈移除；npm 工程已删除，CI 保留**零依赖 Node 门禁脚本**（`scripts/version_sync.mjs` / `scripts/check_version_consistency.mjs` 全槽位版本一致性 + `scripts/check_large_files.mjs` 单文件 200 行）。任务拆分与里程碑见 [tasks-done.md](tasks-done.md)。

## 1. 状态定义

| 状态 | 含义 |
|------|------|
| 🟢 规划中 (Planned) | 已确认方向，尚未启动开发，可能有占位 spec |
| 🔵 进行中 (In Progress) | 已在 feature 分支开发或已有 WIP PR |
| ✅ 已完成 (Done) | 已合入 main 并随发布版本交付 |
| ⏸ 暂缓 (Paused) | 因依赖/资源原因暂停 |
| 🔄 评审中 (Review) | 已实现，等待安全/代码审查或用户验收 |

## 2. 短期规划（下一个 MINOR，目标 v1.9.x）

> **📌 任务追踪已迁出**：R-01~R-04 的状态与归属详见 [`docs/tasks.md` §1（路线图任务）](tasks.md)（R-01/R-04 已完成、R-02 规划中、R-03 进行中）。本文件仅保留战略方向，不再承载任务追踪。

## 3. 中期规划（未来 2–3 个 MINOR，目标 v1.10.x–v2.x）

> **📌 任务追踪已迁出**：R-05~R-09 详见 [`docs/tasks.md` §1](tasks.md)（R-07/R-09 规划中、R-08 进行中、R-05/R-06 暂缓）。本文件仅保留战略方向。

## 4. 长期规划（v2.x+，愿景级）

> **📌 任务追踪已迁出**：R-10~R-13 详见 [`docs/tasks.md` §1](tasks.md)（R-12 规划中、R-10/R-11 暂缓、R-13 已完成）。R-13 即本仓库 Rust/Tauri 2 重写（M-01~M-24），其任务拆分为 `tasks.md` §0；前端经 R-13 后进一步定为**纯 Rust（Iced `crates/sm-ui`）**，`site/` 仅作独立介绍页。本文件仅保留战略方向。

## 4.1 占位项复评结论（PR-34 · 2026-11-30 产品决定）

> 对 `R-05 / R-06 / R-07 / R-10 / R-11 / R-12` 逐项给出「做 / 不做 / 何时」结论。**产品决定**（Sut 可推翻重议）；「不做」项自此不计入活跃开发任务，「暂缓」项保留在 [`tasks.md`](tasks.md) §1 但不排期。

| 编号 | 方向 | 结论 | 何时 | 核心理由 |
|------|------|------|------|----------|
| R-05 | AI 优化建议引擎（本地遥测） | **不做** | v2.0.0 发布后一个迭代复评 | 建议引擎依赖本地遥测与硬件指标（GPU / 温度 / 频率）——均「尚未接入」，无真实数据基础；当前资源聚焦发布准入 G-1~G-8 |
| R-06 | 远程监控（同局域网多机看板） | **不做** | 不排期；若 R-12 企业版立项则并入其范围评估 | 超出「Windows 单机优化工具」产品定位，且引入网络监听、认证与信任面，与隐私优先（§5）张力大 |
| R-07 | 启动项管理增强（延迟启动、影响评估） | **做** | v2.0.0 发版后首个功能迭代排期 | 当前启动项屏仅「启用 / 禁用」，启动影响估算是自然增量；先做轻量「影响估算」，「延迟启动」次之 |
| R-10 | 插件机制（第三方模块注册） | **不做** | 不排期；企业版场景出现后再评估 | 单维护者项目，插件 API 冻结与向后兼容成本远超收益，OpenSpec 注册面无实际消费者 |
| R-11 | 跨平台支持（Linux/macOS） | **不做** | 不排期（列入 §5 非目标） | 产品明示 Windows 专属；`sm-sys` 全量 Win32 FFI，跨平台无真实需求证据，双轨维护成本不可控 |
| R-12 | 团队协作 / 集中策略下发（企业版） | **暂缓** | v2.x 后按需立项 | 无企业客户需求证据；强依赖 R-06 网络面，先行单机主线收敛 |

## 5. 非目标（明确不做）

- 不做云端账号体系与用户数据上传（隐私优先，本地优先架构）。
- ~~不引入 Riverpod（保持 Provider）~~ **R-13 后状态管理改用 Rust 状态 + Iced Elm（`State` + `Message` + `update()` / `view()`）**（Provider/Riverpod 均随 Flutter 栈移除）。
- 不在应用内嵌第三方 AI 大模型推理（AI 仅基于本地规则/遥测）。
- 不做跨平台支持（Linux/macOS）：产品定位 Windows 专属（PR-34 复评结论，2026-11-30）。

## 6. 与历史 OpenSpec 的关系（已归档）

- 历史 OpenSpec 规范体系（`openspec/specs/<feature>/spec.md`）为 **R-13 前的 Flutter/Dart 需求锚点**，已随重构归档，仅供回溯，不再约束现行 Rust 实现。
- 占位 spec 标记 `status: planned`，仅含目标描述，无实现约束。
- 路线图中标 ✅ 的 Flutter 时代条目曾在对应 spec 的 CHANGELOG 记录交付版本（历史）。

## 7. 历史开发任务（Flutter/Dart 时代，R-13 前，已随重构移除，仅供回溯）

> ⚠️ **本节为 R-13 前的 Flutter/Dart 开发记录**，Dart 栈已随 R-13 移除；其中 `.dart` / `.arb` / `flutter analyze` 等引用均为历史，现行架构见 §4 R-13 与 [tasks-done.md](tasks-done.md)。保留供回溯。

经 2026-09-01 完善度核查，项目（彼时 Flutter 主线）已完成度很高（16 屏全接入、真实系统数据、完整 UAC 提权代理、无 TODO 残留）。本轮不实现占位 spec（R-05/R-06/R-10 已标 ⏸ 暂缓），聚焦**质量加固与细节收敛**：

> 📌 **勘误（v1.8.145）**：本文件 §7.1/§7.2 中「12 语言」「多语言全覆盖」为当时记录，现已不成立——`lib/l10n/` 已确认无 `.arb` 真源、应用层零引用、非中文条目实为英文原文占位，已于 v1.8.145 整体移除。当时界面语言为中文硬编码、无语言切换入口；**F-4（v1.8.204）已接入三语 i18n**（zh-CN 默认 → zh-TW → en）并提供设置屏切换与偏好持久化，详见 `docs/standards/l10n-standard.md`。

### 7.1 已交付（v1.8.55–v1.8.70，Flutter 时代）
- ✅ 日志查看器接入真实 `LogManager`，移除 mock 假数据（v1.8.55）
- ✅ 修复启动期闪退（main 预热加异常保护）+ 顶栏双 logo（v1.8.67）
- ✅ 修复 `flutter analyze` 编译错误（NavigationItem.group 可空）（v1.8.68）
- ✅ 删除重复葡语文件 `app_pt.arb`（与 `app_pt_BR.arb` 内容一致）（v1.8.69）
- ✅ UAC 提权代理（最小权限架构，v1.8.66）：主程序 asInvoker，高权限动作经 `SysMasterPro.Elevated.exe`（requireAdministrator）runas 拉起
  - 新增 C++ 代理 `windows/elevated_helper/`（白名单 op：stopService/startService/killProcess/setServiceStartType/killProcessByName，参数严格校验，绝不拼 shell）
  - 新增 Dart 通道 `lib/services/elevated/elevated_channel.dart`（临时文件握手 + 一次性 token，规避 Windows 命名管道限制）
  - 路由：进程终止、explorer 重启、服务启动类型优化等高权限写动作走提权代理，只读查询仍标准用户
- ✅ 核心模块单元测试补齐（R-08 质量加固，v1.8.70）：新增 7 个测试文件
  - `test/modules/log_manager_test.dart`：记录/级别过滤/SEC-009 脱敏/查询清空/导出路径校验(JSON 往返/超量截断)
  - `test/services/command_executor_test.dart`：PID 校验/超时/runElevated 降级返回 exitCode=-1
  - `test/utils/error_message_sanitizer_test.dart`：PID/路径脱敏、敏感模式识别（SEC-009）
  - `test/modules/disk_space_analyzer_test.dart`：单例/initialize/simulate 分支
  - `test/models/app_settings_test.dart`：默认导航项/分组合并归一化/补齐缺失路由/空路由过滤
  - `test/modules/performance_monitor_test.dart`：生命周期/clearHistory/setUpdateInterval/历史裁剪
  - `test/modules/system_optimizer_impl_test.dart`：parsePowerPlans/parseStartupItems 纯函数

### 7.2 待执行（按推荐优先级，Flutter 时代，均已完成/取代）
1. **i18n 一致性收敛（v1.8.71 已交付）**
   - ✅ 修复 `app_zh.arb`/`app_zh_TW.arb` 中 5 个遗漏翻译的 key（scheduledTask/deepCleanup/releaseMemory/systemMaintenance/systemMaintenanceDesc，此前误用英文原文）
   - ✅ 校验 12 语言 key 完整性：脚本确认 8 种非中文语言缺失同样的 14 个 key（maintenance_task 与 component_showcase 新增文案），已用 en 原文补全，12 语言均达 292/292 key 完整
   - ⚠️ 已知：10 种非中文语言中上述 19 个 key 仍为英文占位（含本轮补的 14 个 + 早期 5 个），待专业本地化补全
2. **openspec 与实现一致性复核（v1.8.72 已交付）**
   - ✅ 核对 9 个已落地 spec（dashboard/system-optimizer/settings/startup-manager/performance-monitor/memory-cleaner/process-manager/network-monitor/log-viewer）Scenario 与代码对齐，无功能性漂移
   - ✅ 修正 `design-system` spec 文件状态标注：令牌扩展 `SysMasterTokens`/`ExtraTokens` 与界面模式 `uiMode` 已真实落地，仅组件自检页为可选增强；同步 README 表 1 消除"已交付 vs 待实现"自相矛盾

### 7.3 暂缓（占位 spec，不纳入本轮）
- R-05 AI 优化建议引擎、R-06 远程监控、R-10 插件机制：保留占位 spec，待后续 MINOR 评估。

## 8. 相关文档

- [项目架构规范](standards/architecture-spec.md)（架构分层与 crate 边界；本文件为战略方向的细化来源）
- [OpenSpec 索引](openspec/README.md)（R-13 前的 Flutter/Dart 规范，已归档，仅供回溯）
- [安全设计](technical/安全设计.md) · [安全回归审计](security-regression.md)
- [任务清单](tasks.md)（未完成） · [已完成归档](tasks-done.md)
