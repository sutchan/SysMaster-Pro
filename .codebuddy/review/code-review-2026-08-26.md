# SysMaster-Pro Flutter/Dart 代码审查报告

> 审查日期：2026-08-26 ｜ 审查技能：flutter-dart-code-review ｜ 工程版本：pubspec 1.8.43
> 审查方式：静态审查（沙箱无法运行 `flutter analyze`/`flutter pub get`，结论以 grep + 关键文件阅读为准，标注项需本地 `flutter analyze` 复核）

## 评分卡

| 维度 | 评级 | 说明 |
|------|------|------|
| 工程健康 / 门禁 | 🔴 | `always_use_package_imports: error` 与 100% 相对导入直接冲突，门禁自相矛盾 |
| 测试 | 🔴 | 零测试（`test/` 不存在），memory 记录的 5 个 provider 测试已丢失 |
| 状态管理 / DI | 🟡 | 范本存在（ProcessManagerProvider），但 performance_monitor 双路订阅绕路 |
| 错误处理 | 🟡 | `on Object catch` 过度宽泛，掩盖 Error 子类 |
| 主题 / 设计令牌 | 🟡 | 92 处硬编码 `Colors.*` |
| 国际化 l10n | 🟡 | 手写 ARB 与生成单源冲突；屏幕硬编码中文 |
| 安全 | 🟢 | 命令执行、日志脱敏实现到位 |
| 性能 / 订阅清理 | 🟢 | dispose 取消订阅、mounted 检查到位 |

## 🔴 强制（阻断 / 高危）

### 1. 分析门禁与代码风格直接冲突
- `analysis_options.yaml` 设 `always_use_package_imports: error`（line 40）。
- 但 `lib/` 下 **81 个文件**使用 `../` 相对导入，main.dart 等使用同级相对导入（`import 'providers/...'`），全仓几乎 **100% 相对导入**。
- 后果：`flutter analyze` 会对每个相对导入报 error，**CI 将被整体阻断**，且当前工作树很可能**无法通过自身门禁**。
- 行动：本地跑 `flutter analyze` 确认报错量；ratchet 期内将该规则**降为 `warning`**，或全量迁移为 `package:sysmaster_pro/...` 导入。

### 2. 测试覆盖为零
- 全仓无 `test/` 目录、无 `*_test.dart` 文件（`Glob **/*_test.dart` → 0）。
- 项目 memory 记录「已新增 `test/providers/` 下 5 个 provider 集成测试（fake 端口）」在**当前工作树不成立**——疑似被外部修改器回退或从未提交（与 memory 警告的「未提交改动被回退」现象吻合）。
- 违反 §6：业务状态转换（loading→data/error、retry）、边界值、错误态均无自动化守护，回归风险高。
- 行动：以 `process_manager_provider` 为范本（构造注入 + fake 端口，无需 mockito）**重建测试**并接入 CI。

### 3. l10n 单一真源冲突
- `lib/l10n/app_localizations.dart`（手写，定义 `class AppLocalizations`，125KB）与 `pubspec.yaml generate: true` + `l10n.yaml output-dir: lib/l10n` 生成的文件**同名同目录**。
- 后果：运行 `flutter gen-l10n` 会**直接覆盖**手写文件；手写 Dart 一旦被编辑即丢失，造成「Dart→ARB→Dart」循环、真源不明。
- 行动：二选一——① 删除手写 `app_localizations.dart`，纯靠 gen-l10n 生成并加入 `.gitignore`；② `generate: false` + 移除 `output-dir`，保留手写版为唯一真源。

## 🟡 建议（质量）

### 4. 性能监控双路订阅 / 架构绕路
- `lib/screens/performance_monitor_screen.dart`：`final PerformanceMonitor _monitor = PerformanceMonitor();` 直接持有单例，`_subscribe()` 订阅同一 5 路流，`_toggle()` 直控 `start/stopMonitoring`——**完全绕过 `PerformanceMonitorProvider`**。
- `lib/providers/performance_monitor_provider.dart` 的 `startMonitoring()` 订阅**从未被 UI 驱动**（死代码），且其状态与屏幕本地 `_cpu/_memory/...` 冗余。
- 后果：双份流处理、重复 `setState`、Provider 状态与实际显示脱节。违反 §4「业务下沉、不直接调数据源」。
- 行动：屏幕改为 `context.watch<PerformanceMonitorProvider>()` 消费，删除屏幕内直连订阅与 `_monitor` 字段。

### 5. 过度宽泛捕获 `on Object catch`
- 全仓 **80+ 处** `on Object catch (e[, st])`。`on Object` 等价于捕获一切，**含 `Error` 子类（编程错误）**，会掩盖真实 bug（§2 明确反对捕获 `Error`）。
- 多处静默吞 `e` 不记录：`settings_provider.loadSettings`（line 29，静默回退默认）、`performance_optimizer_provider` 等。
- 行动：至少开发/调试构建改 `on Exception catch` 让 `Error` 上抛；确需吞处补 `logError(label, tag, st)`（参考 `process_manager_provider._logOpError`）。

### 6. 硬编码设计令牌（92 处 `Colors.*`）
- 违反 §3 主题规范（应使用 `Theme.of(context).colorScheme` / `SysMasterTheme`）。
- 集中点：`performance_optimizer_screen`(17)、`about_screen`(12)、`cleanup_history_card`(12)、`cleanup_history_utils`(5)、`log_filter_bar`(3)、`c_drive_cleaner_screen`(2) 等。
- 行动：迁移到 `SysMasterTheme` 令牌或 `colorScheme`；`analysis_options` 已开 `use_colored_box: true` 可辅助。

### 7. 屏幕硬编码中文未接 l10n
- 28 个 screen 文件含 CJK 字符串（≈5242 行，含注释）；部分为**用户可见文案**未走 `AppLocalizations`。
- 行动：可见文案接入 `l10n`；注释中的中文不影响运行，可后续清理。

### 8. 非中文语言 ARB 缺 key
- 9 个语言（es/fr/de/ja/ko/pt_BR/ru/ar/pt）各缺 34 key（含 4 个占位符方法），运行 gen-l10n 后回退 en（英文，非中文）。
- 行动：补齐 9 语言占位/字符串，提升覆盖（当前仅 zh/en/zh_TW 完整）。

## 💭 可选（优化）

### 9. SEC-009 残留：catch 内 `dev.log(error: e)` 泄露原始异常
- `log_manager.dart:104/156`、`command_executor.dart:130` 在 `on Object catch (e)` 中 `dev.log('...', error: e)` 将**原始 `e`（含路径）**传入控制台。消息虽已脱敏，但 `error:` 参数会打印原始栈。
- 行动：传 `ErrorMessageSanitizer.sanitize(e.toString())` 或仅传 `st`。

### 10. 服务定位 / 单例直取
- `main()`（line 36/40）与 `MainScreen.initState`（line 114）直接 `LogManager()` / `PerformanceOptimizationService()`，属服务定位模式。
- 行动：logger 可接受；跨组件依赖建议统一经 Provider/DI 注入。

### 11. `late` 使用（5 文件）
- `MainScreen._logManager`、`SettingsProvider._settings`、`about_screen`/`skeleton`/`settings_screen` 等。属可接受模式；注意 `_settings` 构造时默认、异步 `loadSettings` 覆盖，存在首帧用默认值的窗口（UI 应已由 AsyncState 处理）。观察即可。

### 12. 全局错误捕获（§12）
- 未检索到 `FlutterError.onError` / `PlatformDispatcher.instance.onError` / 自定义 `ErrorWidget.builder`。
- 行动：release 模式建议补自定义错误界面（替换红屏）与上报钩子。

## ✅ 已做得好的部分（范本）

- **AsyncState 密封状态类**（`utils/async_state.dart`）：用 `sealed` 消除布尔标志 soup，是 §4 的教科书实现。
- **Provider DI 构造注入 + 默认单例**：`process_manager_provider` 为范本（service/analyzer/logManager 可注入，UI 零改动）。
- **SEC-009 日志脱敏集中化**：`LogManager._log` 统一 `ErrorMessageSanitizer.sanitize(message+stackTrace)`，覆盖路径/PID。
- **命令执行安全**（`command_executor.dart`）：默认 `runInShell:false`、参数数组化、超时、PID 范围/关键进程校验、`PathValidator` 防遍历、回收站软删（PowerShell COM，单引号转义）。
- **`avoid_print: error` 门禁生效**：全仓 0 处 `print()`。
- **`unawaited` 正确使用**（`process_manager_provider._logOpError`）、**`mounted` 检查**、`dispose()` 取消订阅（provider/screen）均到位。
- 错误文案集中于 `*Messages`（ProcessMessages/StartupMessages/...），provider 层无硬编码中文串散落。

## 下一步（建议顺序）

1. 本地执行 `flutter pub get && flutter analyze` 取**真实基线**（沙箱无法跑，以上 §1/§3 需以实际输出复核）。
2. 解除门禁冲突：relative import 降 `warning` 或迁移 `package:` 导入。
3. 重建 `test/` 并接入 CI（从 `process_manager_provider` 范本起步，fake 端口）。
4. 解决 l10n 单源冲突（删手写或 `generate:false`）。
5. 修 `performance_monitor_screen` 双路订阅 → 纯消费 Provider。
6. 收敛 `on Object catch` → `Exception` + 补日志；迁移 92 处 `Colors.*` 到主题令牌。

---
*注：本审查基于静态扫描与关键文件阅读，未运行编译器。量化计数来自 grep：`on Object catch` 80+、`Colors.*` 92、相对导入文件 81/131、screen CJK 行 ≈5242。*
