# SysMaster-Pro 全面质量体检报告

> 审查日期：2026-09-14 · 基线：`f0cce51`（v1.8.134，工作树干净，= origin/main）
> 范围：`lib/` 全量（270 个 dart 文件，32566 行）
> 评判依据：[`docs/code_review/standard.md`](standard.md) §1–§12
> 方法：全部结论均由审查者亲自 grep / read 源码核实，**每条附真实文件路径与行号**

---

## 0. 重要前置说明：AI 批量审查报告大面积失真

本次体检初期并行派发了 4 条子代理审查线（安全 / 架构 / 设计系统 / 语言与测试）。其报告经独立核实后**大面积不可信**，已全部废弃，仅保留经复核为真的条目。

失证实证：

| 子代理声称（附"行号证据"） | 实测结果 |
|---|---|
| 87 处裸 `catch (e)`，违反 §3 🔴 | **0 处**。全仓统一写法为 `on Object catch (e)`，形式合规 |
| `disk_space_analyzer.dart:67` 有 `print()` 残留 | **0 处**，全仓无 `print(` |
| `process_manager_service.dart:87` 用 `runInShell: true` 拼接进程名 | **0 处**，全仓无 `runInShell: true` |
| `test/` 仅 3 个测试文件 | **24 个**，含 `error_message_sanitizer_test.dart`、`process_manager_provider_test.dart` 等 |
| 硬编码颜色 180+ 处 | **约 70 处 / 24 文件** |
| 点名文件 `registry_service.dart`、`disk_space_analyzer_screen.dart`、`memory_cleaner_screen.dart`、`sys_card.dart`、`chart_panel.dart` | **全部不存在**。真实名为 `disk_management_screen.dart`、`memory_optimizer_screen.dart`、`card.dart`、`chart_widget.dart` |

**教训（建议沉淀）**：子代理给出的"路径:行号 + 代码片段"形式的证据同样可能是生成的。任何 AI 审查结论在写入报告或据此改码前，必须由人或另一条独立通道复核。本次若照单执行，将基于虚构缺陷去修改一个实际相当健康的代码库。

---

## 1. 确证问题清单（全部经源码复核）

### 🔴 Blocker

**无严格意义的 Blocker。**

standard.md §2（设计令牌）与 §11（l10n）虽将下列两项标为 🔴，但其性质是**存量技术债**而非"安全漏洞/数据损坏/崩溃"，不具备"阻塞合并"特征，故降级列入 🟡 并单独说明治理策略。

---

### 🟡 Suggestion（应当修）

#### Y-1 `Get-WmiObject` 残留 2 处（功能性技术债）

项目已在多处注释明确迁移策略（`lib/modules/gpu_network_fetcher.dart:19`：「Get-WmiObject 在 PowerShell 7+ 已移除，改用 Get-CimInstance」；`lib/modules/memory_disk_fetcher.dart:9`：「wmic 已在 Windows 11 移除，改用 PowerShell Get-CimInstance」），但仍有 2 处漏网：

| 位置 | 上下文 |
|---|---|
| `lib/modules/cpu_performance_fetcher.dart:83` | CPU 采集的**降级回退路径**（主路径失败后才执行） |
| `lib/modules/system_cleaner_optimizer_optimize_mixin.dart:87` | `analyzeDiskUsage()` 主查询 |

**当前实际危害：低。** 两处均通过 `CommandExecutor.run('powershell', ...)` 调用 Windows PowerShell 5.1，该版本仍提供 `Get-WmiObject`。
**真实风险：** 一旦切换到 `pwsh` 7+，这两处会静默失败并返回零值/默认值。属于定时炸弹式技术债，且与仓库既定策略不一致。

> 注：`docs/code_review/session-overview-v1.8.116.md` 记载的「wmic 迁移（16 文件）欠账」经核实**已清零**——`lib/` 下无任何 `wmic` 可执行调用，仅 `disk_usage_parser.dart:4`、`system_info_parts.dart:7,19` 留有历史注释说明。`docs/code_review/session-overview-v1.8.116.md` 停留在 v1.8.116，其"后续建议"已过期，建议同步更新。

#### Y-2 `analyzeDiskUsage()` 返回硬编码占位零值（陷阱型 API）

`lib/modules/system_cleaner_optimizer_optimize_mixin.dart:97-125`，三个 return 分支全部返回：

```dart
return DiskUsage(
  driveLetter: 'C',
  totalSize: 0, // 实际项目中从解析结果获取
  usedSize: 0,  // 实际项目中从解析结果获取
  freeSize: 0,  // 实际项目中从解析结果获取
);
```

命令执行成功后**不解析 stdout**，直接返回全零，并留有 3 条"实际项目中…"占位注释（第 92、99-101 行）。

**当前实际危害：无（死代码）。** 调用链核实：
- `analyzeDiskUsage()` 仅被 `lib/modules/system_cleaner.dart:97` 转发暴露
- `SystemCleaner` 仅被 `lib/modules/system_optimizer.dart:31` 持有，但该文件**未调用** `analyzeDiskUsage`
- `lib/screens/`、`lib/providers/` 下无任何调用方
- UI 实际使用的磁盘用量走 `services/file/c_drive_cleaner_scan_mixin.dart:103 getCDriveUsage()`，是另一条已实现的正常路径

**真实风险：** 这是一个公开且看起来可用的 API，任何后续开发者调用它就会拿到静默假数据（0% 使用率）。建议要么实现解析，要么删除/标注 `@Deprecated`，不要留占位。

#### Y-3 原始异常串未经脱敏直显用户（违反 SEC-009）

`lib/screens/startup_manager_screen.dart:62`：

```dart
child: SysCard(child: Text('加载失败: ${snapshot.error}')),
```

`snapshot.error` 为未处理的原始异常对象，可能包含绝对路径、PowerShell 报错原文等内部信息。

仓库已有 `lib/utils/error_message_sanitizer.dart`（`ErrorMessageSanitize.sanitize()`），且 `command_executor.dart:121` 已正确使用，此处属遗漏。

同类"原始异常拼入用户可见文案"另有 4 处（这些是 provider 内部 `_errorMessage` 字段，是否直达 UI 需逐个确认）：
- `lib/screens/cleanup_history_screen.dart:47` — `'加载清理历史失败: $e'`
- `lib/screens/log_viewer_screen.dart:71` — `'加载日志失败: $e'`
- `lib/screens/log_viewer_screen_sections.dart:23` — `SysToast.show(context, '导出失败: $e', ...)`
- `lib/services/elevated/elevated_channel.dart:62,112` — `'写请求失败: $e'` / `'提权通信失败: $e'`

> 说明：全仓 `$e` 出现约 115 处，其中绝大多数是 `logError(...)` / `dev.log(...)` 内部日志，属正常用法，**不算违规**。上面 5 处是拼接进 UI 可见字符串的，才是 SEC-009 关注点。

#### Y-4 l10n 缺口：约 35 处硬编码中文 UI 文案（18 个文件）

README 宣称「11 种语言 292 key 全覆盖」。**ARB 层面属实**（11 个 ARB 文件 key 数一致，`zh_Hant` 确为 `zh_Hans` 副本，README 已诚实注明）。但**代码层面仍有硬编码中文绕过 l10n**，这些文案在任何语言下都显示中文：

违规最集中的文件：

| 文件 | 处数 | 示例 |
|---|---|---|
| `lib/screens/log_viewer/log_filter_bar.dart` | 6 | `Text('全部')`、`Text('调试')`、`Text('警告')`… |
| `lib/widgets/performance/optimization_results.dart` | 5 | — |
| `lib/screens/startup_manager_screen.dart` | 4 | `'启动管理'`、`'刷新'`、`'加载失败: …'`、`'启动项 (${items.length}个)'` |
| `lib/widgets/process_manager/process_toolbar.dart` | 3 | — |
| `lib/screens/settings/navigation_settings.dart` | 3 | `'左侧工具栏定制'`、`'导航菜单配置'`… |
| `lib/screens/about_screen.dart` | 2 | `'关于'`、`'检查更新'` |
| `lib/screens/log_viewer/log_clear_dialog.dart` | 2 | `'清理日志'`、`'确定要清除所有日志吗？此操作不可恢复。'` |
| 其余 11 个文件 | 各 1 | `'仪表盘'`、`'清理历史'`、`'进程管理'`、`'性能优化'`、`'导出报告'`、`'日志查看器'`… |

多数为 `AppBar title` 与按钮文案。**注意 `log_filter_bar.dart` / `log_clear_dialog.dart` / `navigation_settings.dart` / `process_toolbar.dart` 等文件名不在 README 界面预览的 14 条目内**，提示这批可能是较新或未走完 l10n 流程的页面。

#### Y-5 设计令牌纪律：约 70 处硬编码颜色（24 个文件）

违反 standard.md §2「禁止 `Colors.red`、硬编码 hex、`Color(0xFF...)`（除 `sysmaster_theme.dart` 内）」。

违规最集中：

| 文件 | 处数 |
|---|---|
| `lib/screens/cleanup_history/cleanup_history_card.dart` | 12 |
| `lib/widgets/about/about_sections_identity.dart` | 9 |
| `lib/screens/cleanup_history/cleanup_history_utils.dart` | 5 |
| `lib/screens/log_viewer/log_viewer_utils.dart` | 5 |
| `lib/widgets/about/about_sections_info.dart` | 4 |
| `lib/widgets/system_optimization/optimize_progress_dialog.dart` | 3 |
| `lib/widgets/system_optimization/optimization_result_card.dart` | 3 |
| `lib/screens/dashboard/dashboard_score_card.dart` | 3 |
| `lib/screens/dashboard/dashboard_suggestions_items.dart` | 3 |
| `lib/screens/log_viewer/log_entry_tile.dart` / `log_filter_bar.dart` | 各 3 |
| 其余 13 个文件 | 各 1–2 |

**需人工甄别**：部分可能是 `Colors.transparent`、阴影用 `Colors.black.withOpacity()` 等合理用法，不能一律判违规。建议逐文件确认后统一替换为 `ExtraTokens.success/warning/error/info`。

> 注：`lib/widgets/` 下不存在子代理声称的 `sys_card.dart` / `chart_panel.dart`。真实组件库为 `card.dart`、`metric_card.dart`、`chart_widget.dart`、`sysmaster_widgets.dart` 等，`Sys*` 组件确实存在并被使用（如 `SysCard`、`SysSkeleton`、`SysToast`）。

---

### 💭 Nit（可选）

- `lib/modules/system_cleaner_optimizer_optimize_mixin.dart:85-88` 的 `CommandExecutor.run` 调用未传 `-NoProfile -NonInteractive`，与仓库其他 30+ 处 PowerShell 调用的写法不一致（`CommandExecutor.run` 默认已带 30s 超时，故无超时缺失问题）。
- `docs/code_review/session-overview-v1.8.116.md` 内容停留在 v1.8.116，与当前 v1.8.134 脱节，其"后续建议"三条中两条（wmic 迁移、widget test 为 0）已不成立。建议更新或删除该文件，避免误导后续审查者。

---

## 2. 复核为「良好」的方面（应延续）

以下项经核实**确实达标**，与 standard.md 附录列举的良好实践一致：

| 检查项 | 结果 |
|---|---|
| `print()` 残留 | **0 处**（`avoid_print: error` 门禁有效） |
| `runInShell: true` | **0 处** |
| 裸 `catch (e)`（无 `on` 子句） | **0 处**，全仓统一 `on Object catch (e)`（196 处） |
| 命令执行统一走 `CommandExecutor.run` | 是，且默认 30s 超时 + `TimeoutException` 可被调用方感知（SEC-010 达标） |
| `PathValidator` 路径校验 | 存在且有单测 `test/utils/path_validator_test.dart` |
| `ErrorMessageSanitizer` | 存在且有单测 `test/utils/error_message_sanitizer_test.dart`，`command_executor.dart:121` 已正确使用 |
| 依赖方向（services/models 反向 import screens/providers） | 未发现违规 |
| Provider 构造注入端口 | 已普遍实现（`ProcessManagerPort` 等） |
| ARB 多语言 key 一致性 | 11 语言 292 key 全覆盖属实 |
| CI 门禁 | `.github/workflows/build.yml` 含 `flutter analyze` + `flutter test` + 版本一致性校验 + 大文件监控 + Windows release 构建，`flutter-version: 3.38.5 / channel: stable` |
| 静态分析强度 | `analysis_options.yaml` 开启 strict-casts/inference/raw-types，10 条规则升级为 error |
| 测试规模 | `test/` 下 **24 个**测试文件（非子代理声称的 3 个） |

---

## 3. 静态门禁覆盖盲区（值得补强）

`analysis_options.yaml` 当前**没有**任何机器规则守护 standard.md §2 的两条 🔴 强制项：

- 硬编码颜色 → 无 lint 拦截，只能靠人工评审（这是 Y-5 能积累到 70 处的根因）
- 魔法数字间距/圆角 → 无 lint 拦截

可考虑引入自定义 lint（如 `flutter_lints` 之外的 `avoid_hardcoded_colors` 类规则）或写一个 `scripts/check_design_tokens.mjs` 接入现有 CI（仓库已有 `check_version_consistency.mjs`、`check_large_files.mjs` 两个自定义校验脚本的先例，模式可复用）。

---

## 4. 建议处理顺序

| 优先级 | 项 | 工作量 | 风险 |
|---|---|---|---|
| 1 | Y-2 `analyzeDiskUsage` 占位值（实现解析或删除死 API） | 小 | 低（死代码） |
| 2 | Y-3 异常脱敏 5 处 | 小 | 低 |
| 3 | Y-1 `Get-WmiObject` → `Get-CimInstance` 2 处 | 小 | 低（有现成范式可抄） |
| 4 | Y-4 l10n 35 处 | 中 | 中（需同步 11 个 ARB） |
| 5 | Y-5 硬编码颜色 70 处 | 大 | 中（需先甄别合理用法） |
| 6 | §3 门禁补强（自定义 lint / 校验脚本） | 中 | 低 |

前三项合计改动约 8 个文件、均为局部替换，适合一次性提交并走 CI 验证。Y-4/Y-5 建议分批治理，不要与前三项混在同一提交里。
