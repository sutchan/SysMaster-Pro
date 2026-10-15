# SysMaster-Pro 剩余开发任务清单

**文档版本**: 1.8.166
**创建日期**: 2026-09-12
**更新日期**: 2026-10-15
**对应应用版本**: v1.8.166
**来源**: 产品审查报告 + 现有 ROADMAP + 测试覆盖分析 + 代码/提交历史核查 + 全面质量体检报告

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；v2.0 切换后本文按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

（历史任务清单，已完成/归档；进行中任务见 [tasks.md §0](../tasks.md)。）

> 本文档是项目剩余开发工作的**可执行任务清单**。每项任务含编号、优先级、预估工作量、验收标准和依赖关系。优先级定义：P0=阻塞性、P1=高、P2=中、P3=低。

---

## 一、环境与工程基础（P0-P1）

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-01 | 修复 Flutter SDK 工具链：将 SDK 从 `E:\Program Files\` 移至非保护目录（如 `E:\Dev\Flutter`），或授予写权限 | P0 | 2h | `flutter doctor` 无错误；`flutter analyze`/`test`/`run` 可正常执行；`engine.stamp` 可写入 | 无 | ⬜ 待开始 |
| T-02 | 提交未提交的版本发布改动（5 文件：pubspec.yaml v1.8.117→1.8.118、CHANGELOG.md、README.md、CI_CD.md、build.yml） | P1 | 15min | `git status` 干净；commit message 含版本号 | 无 | ✅ 已完成 (2026-09-12, 57805fb) |
| T-03 | 修复 `docs/ROADMAP.md` 编码乱码（GBK→UTF-8） | P1 | 30min | 文件内容中文正常显示；与现有规划内容一致 | 无 | ✅ 无需处理（文件本身为 UTF-8，乱码为 PowerShell 读取误判） |
| T-04 | 配置 CI 流水线自动运行 `flutter analyze`/`flutter test`/`flutter build` | P1 | 4h | PR 提交时自动触发 analyze+test+build（`.github/workflows/build.yml`，windows-latest 云端 runner） | 无（CI 在云端，不依赖本地工具链 T-01） | ✅ 已完成 (build.yml 已落地，gen-l10n→analyze→test→build 四门禁) |

---

## 二、测试覆盖补齐（P1-P2）

### 2.1 新功能单元测试

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-05 | 健康评分计算逻辑测试：验证 CPU(25%)+内存(25%)+磁盘(50%) 加权公式；边界值（0/100）；三级状态阈值（≥85优秀/≥70良好/<70需关注） | P1 | 3h | 测试文件 `test/utils/health_score_calculator_test.dart`；覆盖 ≥10 个用例；全部通过 | T-01 | ✅ 已完成 (b4396f7，25 用例全通过) |
| T-06 | 系统建议生成逻辑测试：验证磁盘≥85%触发红色建议、内存≥70%触发蓝色建议、CPU≥80%触发红色建议、最多显示3项、空状态 | P1 | 3h | 测试文件 `test/utils/system_suggestion_generator_test.dart`；覆盖 ≥8 个用例；全部通过 | T-01 | ✅ 已完成 (b4396f7，21 用例全通过) |
| T-07 | 一键优化流程状态机测试：验证 5 步推进顺序、每步间隔、完成后结果数据正确、对话框自动关闭 | P1 | 4h | 测试文件 `test/utils/optimize_progress_state_machine_test.dart`；覆盖 ≥6 个用例；全部通过 | T-01 | ✅ 已完成 (b4396f7，30+ 用例全通过) |

### 2.2 UI 组件与屏幕测试（当前零覆盖）

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-08 | 核心屏幕 Widget 测试（仪表盘/系统优化/进程管理/启动项）：验证页面渲染无异常、关键组件存在、交互回调正确 | P2 | 8h | 4 个测试文件；每个屏幕 ≥5 个用例；全部通过 | T-01 | ⬜ 待开始 |
| T-09 | 自定义组件测试（SysCard/SysButton/SysBadge/Switch/Toast）：验证样式属性、交互状态、无障碍标签 | P2 | 6h | 测试文件 `test/widgets/sysmaster_widgets_test.dart`；覆盖 ≥15 个用例 | T-01 | ⬜ 待开始 |
| T-10 | 集成测试：端到端验证"打开应用→查看仪表盘→一键优化→查看结果"主流程 | P3 | 8h | `test/integration/main_flow_test.dart`；在 Windows 桌面环境可运行 | T-01, T-08 | ⬜ 待开始 |

---

## 三、功能开发（P1-P3）

### 3.1 短期规划（对齐 ROADMAP v1.9.x）

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-11 | 计划任务独立 Screen：独立路由 `/scheduled-task`，含 CRUD、启用/禁用、下次执行时间 | P1 | 8h | 独立页面可访问；CRUD 完整；与维护任务页面分离 | 无 | ✅ 已完成（`scheduled_task_screen.dart` + `/scheduled-task` 路由已落地，独立于维护任务页，且纳入简单版核心路由） |
| T-12 | 界面模式（简单/专家）交互细化与持久化校验：验证切换后导航过滤正确、设置持久化、专家专属页面回退逻辑 | P1 | 4h | 简单版仅显示核心路由；专家版显示全部；刷新后模式保持；从专家页切回简单版自动回退仪表盘 | 无 | ✅ 已完成（`kCoreRoutesInSimpleMode` 核心路由集 + `app_settings` 界面模式过滤已实现，简单版仅展示核心高频功能） |
| T-13 | 安全报告 SEC-001~010 修复回归测试固化：将已修复的 10 项安全问题转化为自动化回归测试 | P1 | 6h | 10 个测试用例对应 SEC-001~010；纳入 CI 流水线 | T-04 | ✅ 已完成 (2026-09-14, `test/security/security_regression_test.dart`) |
| T-14 | 文档体系版本展示位统一管理：编写自动化校验脚本，确保 README/CHANGELOG/pubspec/原型/关于页面版本号一致 | P2 | 3h | 脚本可检测版本不一致；CI 中运行；不一致时报错 | T-04 | ✅ 已完成 (2026-09-14, `f0cce51`) |

### 3.2 中期规划（对齐 ROADMAP v1.10.x-v2.x）

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-15 | 启动项管理增强：延迟启动功能、启动影响评估（耗时/资源）、批量操作 | P2 | 12h | 可设置延迟启动时间；显示每项启动耗时影响；支持多选禁用/启用 | 无 | ⬜ 待开始 |
| T-16 | 磁盘管理增强：大文件扫描、重复文件检测、磁盘健康度（SMART） | P2 | 16h | 可扫描指定目录大文件；重复文件检测；显示 SMART 健康状态 | 无 | ⬜ 待开始 |
| T-17 | 网络监控增强：网速测试、连接历史、流量统计 | P2 | 12h | 内置测速功能；显示连接历史记录；实时流量统计图表 | 无 | ⬜ 待开始 |

### 3.3 扩展性功能（ROADMAP 标记为"暂缓"，需产品决策）

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-18 | **产品决策**：AI 优化建议引擎（`ai-recommend` spec）——确认实现或从 spec 降级 | P2 | 1h 决策 | 明确去向：排入版本 / 降级为探索性 / 移除 spec | 无 | ⬜ 待决策 |
| T-19 | **产品决策**：远程监控（`remote-monitor` spec）——确认实现或从 spec 降级 | P2 | 1h 决策 | 明确去向：排入版本 / 降级为探索性 / 移除 spec | 无 | ⬜ 待决策 |
| T-20 | **产品决策**：插件系统（`plugin-system` spec）——确认实现或从 spec 降级 | P2 | 1h 决策 | 明确去向：排入版本 / 降级为探索性 / 移除 spec | 无 | ⬜ 待决策 |

---

## 四、原型与实现一致性维护（P2）

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-21 | 建立原型-实现一致性审查清单：每次原型迭代后，按清单对照检查 Flutter 实现 | P2 | 2h | 清单文档含 20+ 检查项；纳入 PR 模板 | 无 | ✅ 已完成 (2026-09-14, `f0cce51`) |
| T-22 | 当前原型 vs 实现细节差距扫描：逐页对比视觉细节（间距/圆角/色值/图标/动画） | P2 | 6h | 输出差距清单；高优先级差距排入修复 | 无 | ⬜ 待开始 |
| T-23 | 原型版本号与实现同步机制：原型 HTML 版本号自动从 pubspec.yaml 读取 | P3 | 2h | 原型构建时自动注入版本号；无需手动同步 | T-14 | ⬜ 待开始 |

---

## 五、代码质量与可维护性（P2-P3）

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-24 | `flutter analyze` 全量清理：修复所有 warning 和 info 级问题 | P2 | 8h | `flutter analyze` 输出 0 issue | T-01 | ⬜ 待开始 |
| T-25 | 大文件持续监控：设置单文件 300 行阈值，超过自动提醒拆分 | P3 | 2h | CI 中检测；超过阈值警告 | T-04 | ✅ 已完成 (2026-09-14, `f0cce51`) |
| T-26 | 无障碍（a11y）审计：检查所有屏幕的语义标签、焦点顺序、屏幕阅读器兼容性 | P3 | 8h | 输出审计报告；关键问题修复 | T-01 | ⬜ 待开始 |

---

## 六、质量体检报告衍生任务（2026-09-14 第二轮）

> 来源：[`docs/code_review/quality-audit-2026-09-14.md`](code_review/quality-audit-2026-09-14.md)（基线 `f0cce51`）。
> 该报告已推翻 4 条 AI 子代理审查线的**大部分结论**（"87 处裸 catch""`print()` 残留""`runInShell: true`""`sys_card.dart`/`chart_panel.dart` 等文件"经核实全部为假），下列条目均为**经源码逐条复核为真**的问题。

### 6.1 本轮已修复

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-27 | Y-1 `Get-WmiObject` 残留清理（2 处）：`cpu_performance_fetcher.dart` CPU 降级回退路径、`system_cleaner_optimizer_optimize_mixin.dart#analyzeDiskUsage` → 改 `Get-CimInstance`，对齐仓库既定迁移策略 | P2 | 1h | `lib/` 下无 `Get-WmiObject` 实际调用（仅注释）；Windows PowerShell 与 pwsh 7+ 均可用 | 无 | ✅ 已完成 (2026-09-14) |
| T-28 | Y-2 `analyzeDiskUsage()` 陷阱型占位值修复：解析 PowerShell 键值行输出真实 `Size`/`FreeSpace`，失败路径收敛到 `_emptyDiskUsage()`，删除 3 条"实际项目中…"占位注释 | P1 | 2h | 命令成功返回真实容量（`usedSize = totalSize - freeSize`）；命令还原实测 exit 0 且两行键值可解析 | 无 | ✅ 已完成 (2026-09-14) |

### 6.2 待办

| 编号 | 任务 | 优先级 | 预估 | 验收标准 | 依赖 | 状态 |
|------|------|--------|------|----------|------|------|
| T-29 | Y-3 原始异常串脱敏：5 处把 `$e`/`snapshot.error` 直接拼进**用户可见文案**（`startup_manager_screen.dart:62`、`cleanup_history_screen.dart:47`、`log_viewer_screen.dart:71`、`log_viewer_screen_sections.dart:23`、`elevated_channel.dart:62,112`）统一走 `ErrorMessageSanitizer.sanitize()`（SEC-009 遗漏项） | P1 | 2h | 5 处均脱敏；UI 不出现绝对路径 / PowerShell 报错原文 | 无 | ⬜ 待开始 |
| T-30 | Y-4 l10n 缺口治理：约 35 处硬编码中文 UI 文案（18 文件），最集中 `log_filter_bar.dart`(6)、`optimization_results.dart`(5)、`startup_manager_screen.dart`(4)、`process_toolbar.dart`(3)、`navigation_settings.dart`(3) | P2 | 8h | 界面文案无硬编码中文；`app_en.arb`+`app_zh.arb` 同步新增键；11 语言 ARB key 数保持一致 | T-01 | ⬜ 待开始 |
| T-31 | Y-5 设计令牌纪律：约 70 处硬编码颜色（24 文件），最集中 `cleanup_history_card.dart`(12)、`about_sections_identity.dart`(9) | P2 | 12h | 先甄别 `Colors.transparent`/阴影等合理用法并加白名单，其余替换为 `ExtraTokens.*`/主题令牌；`sysmaster_theme.dart` 外无 hex/`Color(0xFF…)` | 无 | ⬜ 待开始 |
| T-32 | §3 静态门禁补强：新增 `scripts/check_design_tokens.mjs`（硬编码颜色 / 魔法数字间距圆角）接入 `build.yml`，复用 `check_version_consistency.mjs` 的既有模式 | P2 | 6h | 脚本可检出违规并 exit 1；CI 中运行；支持白名单避免误报 | T-04 | ⬜ 待开始 |
| T-33 | openspec specs 与实现一致性复核：当前 `../openspec/specs/` 仅 13 个 spec，而 ROADMAP/实现涉及 `scheduled-tasks`、maintenance-tasks、disk-analyzer、system-cleaner、system-info 等无对应 spec | P2 | 4h | 输出差异清单；补齐缺失 spec 或修正 ROADMAP 引用 | 无 | ⬜ 待开始 |
| T-34 | 文档状态滞后同步：`docs/ROADMAP.md` R-02（界面模式）、R-04（版本校验）仍标 🟢 规划中但已实现；根 `docs/code_review/session-overview-v1.8.116.md` 停在 v1.8.116，其"后续建议"两条（wmic 欠账、widget test 为 0）已不成立 | P3 | 2h | 两处文档状态与实际一致；无过期结论误导后续审查 | 无 | ⬜ 待开始 |

> 附注（2026-09-14，v1.8.137 更新）：原报告 1 个存量超限文件 `test/utils/value_equality_test.dart`（427 行，阈值 300）**已拆分完成**——按职责拆为共用夹具 `value_equality_fixtures.dart` 与 5 个测试文件（`value_equality_core_test.dart`/`async_state_equality_test.dart`/`disk_model_value_equality_test.dart`/`settings_model_value_equality_test.dart`/`system_monitor_value_equality_test.dart`，21 用例全保留）；同时拆分 `test/providers/process_manager_provider_test.dart`（216 行）为 `process_manager_fakes.dart` + `process_manager_provider_loading_test.dart`/`process_manager_provider_actions_test.dart`（9 用例全保留）。当前 `node scripts/check_large_files.mjs` 通过（无文件超 300 行），`lib`/`test` 亦无 >200 行手写文件。
> 附注（2026-09-14，v1.8.137）：`.gitignore` 曾以 `scripts/` 整目录忽略吞掉 CI 门禁脚本，导致 `build.yml` 报 `MODULE_NOT_FOUND: scripts/check_version_consistency.mjs`。已移除 `scripts/` 忽略并新增 `!scripts/*.mjs` 例外；后续新增 `scripts/` 下脚本无需再改忽略规则。

---

## 七、任务统计与优先级分布

| 优先级 | 数量（剩余） | 预估总工时（剩余） | 占比 |
|--------|------|-----------|------|
| P0（阻塞性） | 1 | 2h | 2% |
| P1（高） | 1 | 2h | 2% |
| P2（中） | 14 | 101h | 81% |
| P3（低） | 4 | 20h | 16% |
| **合计** | **20（已完 14）** | **125h（约 16 人天）** | 100% |

> 已完成 14 项（T-02、T-03、T-04、T-05、T-06、T-07、T-11、T-12、T-13、T-14、T-21、T-25，本轮新增 T-27、T-28），累计耗时约 42h，未计入上表剩余工时。
> 进度约 41%（34 项中已完成 14 项）。剩余工时由上轮 91h 回升至 125h，原因是新增质量体检衍生任务 6 项（T-29~T-34，合计 34h）——属**新发现的存量技术债入账**，非已完成工作回退。
> 剩余项分布：环境/工具链 1 项（T-01）、测试覆盖 3 项（T-08/09/10）、功能增强 3 项（T-15/16/17）、产品决策 3 项（T-18/19/20）、原型一致性 2 项（T-22/T-23）、代码质量 5 项（T-24、T-29~T-32）、文档与规范一致性 2 项（T-33/T-34）、无障碍 1 项（T-26）。

### 建议执行顺序

**第一阶段（立即）**：T-29（异常脱敏 5 处，2h，安全相关、收益/成本比最高）→ T-01（本地 Flutter 工具链修复，解锁本地验证）

**第二阶段（本周）**：✅ 已完成 T-13（安全回归测试）、T-14（版本统一校验脚本）、T-27/T-28（质量体检 Y-1/Y-2 修复）

**第三阶段（下周）**：T-08 → T-09（UI/Widget 测试，当前覆盖为 0，优先补短板）→ T-24（flutter analyze 全量清理）→ T-10（集成测试）

**第四阶段（后续）**：T-30（l10n 缺口）→ T-31（设计令牌，按文件分批）→ T-32（门禁补强，防 Y-5 类问题复发）→ T-33/T-34（文档与规范一致性）→ T-15~T-17（中期功能增强）+ T-18~T-20（产品决策）+ 其余 P2/P3 任务（T-22 原型差距扫描、T-23 原型版本同步、T-26 无障碍审计）

---

## 八、依赖关系图

```
T-01 (Flutter工具链, ⬜) ──→ 解锁本地验证 T-08/09/10/24/30（CI 已可云端验证，但本地无法排障）

T-04 (CI流水线, ✅ 已完成) ──→ T-13 (安全回归测试, 门禁内补安全用例)
                          ──→ T-05/06/07 (新功能测试, ✅ 已完成)
                          ──→ T-08/09 (UI测试) ──→ T-10 (集成测试)
                          ──→ T-24 (analyze清理)
                          ──→ T-26 (无障碍审计)
                          ──→ T-32 (设计令牌门禁脚本, 复用 check_*.mjs 模式)

T-04 (CI流水线, ✅) ──→ T-14 (版本校验脚本) ──→ T-23 (原型版本同步)

质量体检链（2026-09-14 第二轮）：
  T-27 (Get-WmiObject → Get-CimInstance, ✅) ─┐
  T-28 (analyzeDiskUsage 占位值, ✅)          ─┴─→ 消除"静默假数据"类缺陷
  T-29 (异常脱敏, ⬜) ──→ 补齐 SEC-009 覆盖缺口
  T-30 (l10n 缺口, ⬜) ──→ 与 T-24 (analyze 清理) 同批处理更高效
  T-31 (设计令牌, ⬜) ──→ T-32 (门禁脚本, 防复发)
  T-33 (openspec 一致性, ⬜) / T-34 (ROADMAP+overview 状态, ⬜) ──→ 独立，无前置

T-18/19/20 (产品决策) ──→ 决定是否启动对应功能开发
```

> 注：T-04 与 T-01 无强依赖——CI 在 GitHub 云端 windows-latest runner 运行（gen-l10n→analyze→test→build），不依赖本地 Flutter 工具链，故 T-04 已先行完成。T-01 仅影响本地开发排障体验。

---

## 九、本轮核查修正（2026-09-14）

本次基于代码与提交历史（v1.8.118 → v1.8.135）核查，修正以下清单偏差：

### 9.1 已误判/已完成的任务
| 任务 | 原状态 | 核查结论 |
|------|--------|----------|
| T-04 CI 流水线 | ⬜ 待开始 | ✅ 已完成（`.github/workflows/build.yml`，2026-09-14 核查；原文档错误认为依赖 T-01 本地工具链） |
| T-11 计划任务独立页 | ⬜ 待开始（标注"复用维护任务 Tab"） | ✅ 已完成（`scheduled_task_screen.dart` + `/scheduled-task` 独立路由已落地，非复用维护任务 Tab） |
| T-12 界面模式 | ⬜ 待开始 | ✅ 已完成（`kCoreRoutesInSimpleMode` + `app_settings` 界面模式过滤已实现） |
| T-05/T-06/T-07 新功能测试 | ✅ 代码完成 | ✅ 已完成（`b4396f7`，76+ 用例全通过，已并入 CI 门禁） |

### 9.2 已完成但未记入本清单的重要工作（其他任务轨道交付）
- **Win11 核心功能修复**：`385ce51` 将全部 `wmic` 调用迁移至 PowerShell，修复 Win11 功能失效（涉及 process/network/disk/system_info 多模块）。
- **移除演示数据 + 接入真实机器检测**：`695094b`（v1.8.131，对应 `docs/development/remove-demo-data-tasklist.md` 任务清单）。
- **移除组件库演示页**：`5e8767a` 重构删除 `component_showcase_screen`。
- **系统信息页本地化**：`4ef36e3` 系统信息页接入 i18n。
- **磁盘使用率修复**：`1977e65` 修复磁盘使用率恒为空并抽离解析函数。
- **安全审计 + Provider 集合泄漏修复**：`e7aa75d` 全仓安全审计与可变集合外泄修复。
- **i18n 字符串补齐**：`cd6d5fa` 新增多语言字符串。
- **版本一致性校验与监控（T-14/T-25）+ 原型一致性清单（T-21）**：`f0cce51`（2026-09-14）。新增 `scripts/check_version_consistency.mjs`（核对 pubspec/README/CHANGELOG/关于页/原型版本号）与 `scripts/check_large_files.mjs`（单文件 300 行阈值预警），接入 `build.yml`；修复 `about_screen._appVersion`（1.8.78→1.8.134）与 `prototype` 各版本展示位（1.8.130→1.8.134）；新增 `docs/design/prototype-consistency-checklist.md`（25 项检查）。bump 至 v1.8.134。
- **安全回归测试固化（T-13）**：新增 `test/security/security_regression_test.dart`（SEC-001~010 十项：命令注入类静态扫描 + 校验类纯函数单测 + 超时真实断言），随 `flutter test` 纳入 CI；同步版本展示位并 bump 至 v1.8.135。
- **质量体检 Y-1/Y-2 修复（T-27/T-28，2026-09-14 第二轮）**：`cpu_performance_fetcher.dart` 降级回退路径与 `analyzeDiskUsage()` 的 `Get-WmiObject` → `Get-CimInstance`；`analyzeDiskUsage()` 实现真实 stdout 解析并删除占位零值。命令串已用 `spawnSync('powershell', …)` 还原实跑验证（exit 0，输出 `Size=223775432704` / `FreeSpace=64995782656`）。

### 9.3 文档/规范一致性待办（已立项）
- **openspec specs 与实现脱节**：`../openspec/specs/` 现仅 13 个 spec（ai-recommend、dashboard、design-system、log-viewer、memory-cleaner、network-monitor、performance-monitor、plugin-system、process-manager、remote-monitor、settings、startup-manager、system-optimizer），而 ROADMAP/实现涉及的 `scheduled-tasks`、maintenance-tasks/disk-analyzer/system-cleaner/system-info 等无对应 spec。→ **已立为 T-33**。
- **ROADMAP 状态滞后**：R-01（计划任务独立页）已修正为 ✅ 并标注核查日期；**R-02（界面模式）、R-04（版本校验）仍标 🟢 规划中，实际均已实现**（见 T-12、T-14）；根 `docs/code_review/session-overview-v1.8.116.md` 停在 v1.8.116。→ **已立为 T-34**。
- **测试覆盖缺口**：`test/` 下 **25 个测试文件**全部为 unit test（utils/services/modules/providers/models/security），**screen/widget 测试为 0**，T-08/T-09 仍是最大短板，建议优先于中期功能开发前补齐。

### 9.4 第二轮核查修正：质量体检报告（2026-09-14）

以 [`docs/code_review/quality-audit-2026-09-14.md`](code_review/quality-audit-2026-09-14.md) 为输入，新增 T-27~T-34 共 8 项（2 项已完成、6 项待办），并修正旧清单中的不实数据：

| 旧描述 | 实测修正 |
|--------|----------|
| 屏幕层硬编码中文 ~150 条 / 28 文件 | **约 35 处 / 18 文件**（Y-4 → T-30） |
| `Colors.*` 74 处 / 58 文件 | **约 70 处 / 24 文件**（Y-5 → T-31） |
| 测试文件 24 个 | **25 个**（新增 `test/security/security_regression_test.dart`） |
| "wmic 迁移欠账" | **已清零**（`lib/` 无 `wmic` 可执行调用，仅 3 处历史注释）；残留问题实为 `Get-WmiObject` 2 处（T-27 已修） |

> 同时警示：本轮 4 条 AI 子代理审查线的报告**大部分结论为虚构**（含"路径:行号+代码片段"形式的伪证据）。后续任何 AI 审查结论，写入报告或据此改码前须经人/独立通道复核——该教训已固化在体检报告 §0。

---

*本文档随项目进展持续更新。完成任务后将状态从 ⬜ 改为 ✅，并记录完成日期和 commit hash。*
