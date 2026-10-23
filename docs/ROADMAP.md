# 发展路线图（Roadmap）

**文档版本**: 1.8.197
**更新日期**: 2026-10-23
**作者**: Sut
**对应应用版本**: 1.8.197

> 本文件是项目未来发展的**单一来源**。所有中长期规划在此追踪；历史 OpenSpec 规范（`openspec/specs/`，R-13 前的 Flutter/Dart 需求锚点）已归档，仅供回溯。状态定义见 §1，具体条目见 §2–§4。
>
> **🟢 R-13 Rust/Tauri 2 重写已完成（M-24）**：项目已从 Flutter/Dart 全面迁移至 **Rust（`crates/`）+ Tauri 2 宿主（`src-tauri/`）**，前端为**纯静态 HTML/JS 落地页 `site/`**（经 `tauri-build` 内嵌进 exe，**无 Node/React 构建步骤**）。原 Flutter 专项（R-02/R-04/R-07/R-08/R-09）已随 Dart 栈移除；npm 工程（package.json / `src` React 前端 / node_modules）已删除，CI 仅保留 `scripts/check_version_consistency.mjs`（版本门禁，build.yml 明文保留）。任务拆分与里程碑见 [tasks.md §0](tasks.md)。

## 1. 状态定义

| 状态 | 含义 |
|------|------|
| 🟢 规划中 (Planned) | 已确认方向，尚未启动开发，可能有占位 spec |
| 🔵 进行中 (In Progress) | 已在 feature 分支开发或已有 WIP PR |
| ✅ 已完成 (Done) | 已合入 main 并随发布版本交付 |
| ⏸ 暂缓 (Paused) | 因依赖/资源原因暂停 |
| 🔄 评审中 (Review) | 已实现，等待安全/代码审查或用户验收 |

## 2. 短期规划（下一个 MINOR，目标 v1.9.x）

| 编号 | 方向 | 关联 spec / Issue | 状态 |
|------|------|-------------------|------|
| R-01 | 补齐计划任务独立 Screen（当前复用维护任务 Tab） | `scheduled-tasks` | ✅ 已完成（计划任务 Screen 已用 Rust 实现并接入导航路由；原为 Flutter `scheduled_task_screen.dart`，R-13 后随 Dart 栈移除） |
| R-02 | 界面模式（简单/专家）交互细化与持久化校验 | `design-system`（已归档） | 🟢 规划中（R-13 后在 Rust/Tauri 下重新评估） |
| R-03 | 安全报告 SEC-001~010 修复回归测试固化 | `security_best_practices_report.md` | 🔵 进行中 |
| R-04 | 文档体系版本展示位统一治理（自动化校验脚本） | `docs/docs-changelog.md` | ✅ 已完成（`scripts/check_version_consistency.mjs` 已接入 CI） |

## 3. 中期规划（未来 2–3 个 MINOR，目标 v1.10.x–v2.x）

| 编号 | 方向 | 关联 spec / Issue | 状态 |
|------|------|-------------------|------|
| R-05 | **AI 优化建议引擎**：基于本地遥测给出调优推荐（无云端依赖） | `ai-recommend`（占位，已归档） | ⏸ 暂缓（占位 spec，本轮不实现） |
| R-06 | **远程监控**：同局域网多机状态汇总看板 | `remote-monitor`（占位，已归档） | ⏸ 暂缓（占位 spec，本轮不实现） |
| R-07 | 启动项管理增强：延迟启动、影响评估 | `startup-manager`（已归档） | 🟢 规划中 |
| R-08 | 测试覆盖率提升至 80% 门禁（CI 强制） | `docs/testing/` | 🔵 进行中（优先补齐 Rust 核心模块单测） |
| R-09 | 自动更新通道（增量更新 + 签名校验） | `docs/build/ci-cd.md` | 🟢 规划中 |

## 4. 长期规划（v2.x+，愿景级）

| 编号 | 方向 | 关联 spec / Issue | 状态 |
|------|------|-------------------|------|
| R-10 | **插件机制**：第三方模块以 OpenSpec spec 形式注册 | `plugin-system`（占位，已归档） | ⏸ 暂缓（占位 spec，本轮不实现） |
| R-11 | 跨平台支持（Linux/macOS 基础监控） | `project.md` 技术栈扩展 | ⏸ 暂缓（R-13 采用 Tauri 2 后技术上更可行，但产品定位仍仅 Windows；R-13 完成后（项目仍维持 1.8.x 版本线，未升 2.0）再评估） |
| R-12 | 团队协作/集中策略下发（企业版） | — | 🟢 规划中 |
| **R-13** | **Rust/Tauri 2 全面重写（已完成）**：系统语言 Rust（`crates/`）+ Tauri 2 宿主（`src-tauri/`），前端为纯静态 `site/`（HTML/JS，内嵌，无 Node/React 构建）；一次性重写（选型 2026-10-15 确认，M-24 完成） | [tasks.md §0](tasks.md)（M-01~M-24） | ✅ 已完成（2026-10-17 M-24；Flutter/Dart 栈整体移除，npm 工程删除） |

## 5. 非目标（明确不做）

- 不做云端账号体系与用户数据上传（隐私优先，本地优先架构）。
- ~~不引入 Riverpod（保持 Provider）~~ **R-13 后状态管理改用 Rust 状态 + Tauri 命令/事件通道**（Provider/Riverpod 均随 Flutter 栈移除）。
- 不在应用内嵌第三方 AI 大模型推理（AI 仅基于本地规则/遥测）。

## 6. 与历史 OpenSpec 的关系（已归档）

- 历史 OpenSpec 规范体系（`openspec/specs/<feature>/spec.md`）为 **R-13 前的 Flutter/Dart 需求锚点**，已随重构归档，仅供回溯，不再约束现行 Rust 实现。
- 占位 spec 标记 `status: planned`，仅含目标描述，无实现约束。
- 路线图中标 ✅ 的 Flutter 时代条目曾在对应 spec 的 CHANGELOG 记录交付版本（历史）。

## 7. 历史开发任务（Flutter/Dart 时代，R-13 前，已随重构移除，仅供回溯）

> ⚠️ **本节为 R-13 前的 Flutter/Dart 开发记录**，Dart 栈已随 R-13 移除；其中 `.dart` / `.arb` / `flutter analyze` 等引用均为历史，现行架构见 §4 R-13 与 [tasks.md §0](tasks.md)。保留供回溯。

经 2026-09-01 完善度核查，项目（彼时 Flutter 主线）已完成度很高（16 屏全接入、真实系统数据、完整 UAC 提权代理、无 TODO 残留）。本轮不实现占位 spec（R-05/R-06/R-10 已标 ⏸ 暂缓），聚焦**质量加固与细节收敛**：

> 📌 **勘误（v1.8.145）**：本文件 §7.1/§7.2 中「12 语言」「多语言全覆盖」为当时记录，现已不成立——`lib/l10n/` 已确认无 `.arb` 真源、应用层零引用、非中文条目实为英文原文占位，已于 v1.8.145 整体移除。当前界面语言为中文硬编码，无语言切换入口，详见 `docs/standards/l10n-standard.md`。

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

- [项目架构规范](项目架构规范.md) §10 演进规划（本文件细化来源）
- [OpenSpec 索引](openspec/README.md)（R-13 前的 Flutter/Dart 规范，已归档，仅供回溯）
- [安全审查报告](technical/security_best_practices_report.md)
