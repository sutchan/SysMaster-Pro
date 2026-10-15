# SysMaster-Pro 代码审查标准（Code Review Standard）

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；行为契约（openspec spec + 验证清单）不变，v2.0 切换后本规范按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

> 版本：v1.0 · 建立日期：2026-08-25
> 适用：所有 `lib/**`、`test/**`、`windows/**` Dart/C++ 变更（v2.0 起为 `crates/**`、`src/**` Rust/TS 变更）
> 配套：本文与 [`process.md`](process.md)（流程）、[`checklist.md`](checklist.md)（速查）、
> [`../analysis_options.yaml`](../analysis_options.yaml)（自动门禁）、
> [`.github/PULL_REQUEST_TEMPLATE.md`](../.github/PULL_REQUEST_TEMPLATE.md)（自查）配合使用。
> 技术基线：Flutter 3.x / Dart 3（SDK `>=3.0.0 <4.0.0`）、状态管理 **Provider（ChangeNotifier）**、
> 设计系统 shadcn/ui（令牌见 `lib/theme/sysmaster_theme.dart`）。

---

## 0. 优先级体系（评审统一用语）

每位评审者必须用以下标记给每条意见定级，作者据此排序处理：

- 🔴 **Blocker（必须修）**：安全漏洞、数据丢失/损坏风险、崩溃、破坏既有契约、关键路径无错误处理。
- 🟡 **Suggestion（应当修）**：缺输入校验、可读性差、明显性能问题、缺测试、重复代码应抽取。
- 💭 **Nit（可选）**：命名微调、注释、非关键风格；可后续统一清理，不阻塞合并。

**良好代码也要被点名表扬**（如本项目 `command_executor.dart` 的命令安全封装）。评审是一堂课，不是门禁。

> **v2.0 Rust 特有检查点**（重构期间凡涉及 `crates/**`、`src/**` 的变更追加核对）：
> - `cargo clippy -D warnings` 警告是否清零；`unsafe` 块是否带 `// SAFETY:` 注释并说明理由。
> - Tauri `command` 参数是否做了校验（路径/PID/枚举白名单）；原生调用是否已替代 PowerShell 字符串拼接。

---

## 1. 架构与分层（Provider 项目约定）

本项目分层（自上而下，依赖单向向下）：

```
screens/        ← UI 编排，尽量无业务逻辑
providers/      ← ChangeNotifier 状态管理器（连接 UI 与领域层）
modules/        ← 领域编排（cleaner / optimizer / log_manager / network_monitor …）
services/       ← 平台能力封装（file / network / storage / system）
models/         ← 纯数据模型（不可变优先）
widgets/        ← 共享展示组件（Sys* 组件库）
theme/ utils/   ← 设计令牌、命令执行、校验、脱敏
```

🔴 **依赖方向**：上层可依赖下层，下层**禁止**反向 import 上层（`screens`/`providers` 不得被 `services`/`models` 引用）。
🟡 **依赖注入**：状态管理器**不得自行 `new` 服务**，应通过构造函数/MultiProvider 注入。

```dart
// 🔴 BAD — 内部直接持有具体单例，无法注入 fake 测试替身
final ProcessManagerService _service = ProcessManagerService();
final ProcessAnalyzerService _analyzer = ProcessAnalyzerService.instance;

// 🟢 GOOD — 依赖抽象端口，由外部注入（默认取单例，UI 零改动）
class ProcessManagerProvider extends ChangeNotifier {
  ProcessManagerProvider({
    ProcessManagerPort? service,
    ProcessAnalyzerPort? analyzer,
    LogManager? logManager,
  })  : _service = service ?? ProcessManagerService(),
        _analyzer = analyzer ?? ProcessAnalyzerService.instance,
        _logManager = logManager ?? LogManager();
  final ProcessManagerPort _service;
  final ProcessAnalyzerPort _analyzer;
  final LogManager _logManager;
}
```

💭 单例服务（`LogManager`、`ProcessManagerService`）可保留工厂，但应在文档注明生命周期（对应 SEC-008）。

---

## 2. 设计令牌与组件库（强制）

本项目已有完善的令牌与组件库，**禁止使用裸 Material 颜色/尺寸**。

🔴 **颜色**：一律来自 `Theme.of(context).colorScheme` 或 `Theme.of(context).extension<ExtraTokens>()`，禁止 `Colors.red`、硬编码 hex、`Color(0xFF...)`（除 `sysmaster_theme.dart` 内）。
🔴 **间距/圆角**：使用 `SysMasterTokens.spaceN` / `SysMasterTokens.radius*`，禁止魔法数字（如 `padding: 12`）。
🔴 **组件**：复用 `lib/widgets/` 的 `Sys*`（SysButton/SysCard/SysTextField/SysConfirmDialog/SysToast/SysMetricCard…），**不得**用裸 `ElevatedButton`/`Card`/`AlertDialog` 重新造轮子。
🔴 **暗色兼容**：所有界面必须在 `darkTheme` 下可正常阅读，不得假设浅色背景。
🟡 **语义色**：成功=success、警告=warning、信息=info，取自 `ExtraTokens`，不要用 primary 当 success。

```dart
// 🔴 BAD
Container(color: Colors.green, padding: const EdgeInsets.all(12),
  child: ElevatedButton(onPressed: _save, child: const Text('保存')));

// 🔴 GOOD
final extra = Theme.of(context).extension<ExtraTokens>()!;
Container(color: extra.success, padding: const EdgeInsets.all(SysMasterTokens.space3),
  child: SysButton(onPressed: _save, child: const Text('保存')));
```

---

## 3. Dart 语言陷阱（strict 模式对应）

`analysis_options.yaml` 已开启 `strict-casts / strict-inference / strict-raw-types`，以下为人工复核重点：

🔴 **裸 catch**：`catch (e)` 必须带 `on` 子句；`Error` 子类（程序 bug）不应被捕获。
🔴 **`unawaited`**：丢弃的 `Future` 必须显式 `unawaited(...)`（项目已普遍遵循，见 `process_manager_provider.dart`）。
🟡 **`final`/`const`**：局部能 `final` 就 `final`；`const` 构造函数尽量用（性能与重建优化）。
🟡 **Dart 3 现代写法**：优先 `switch` 表达式、`if-case`、记录 `(T, U)` 替代一次性 DTO；避免冗长 `is` + 强转。
🟡 **`late` 节制**：能用可空/构造注入就不用 `late`（把错误推迟到运行时）。
💭 字符串循环拼接用 `StringBuffer`；`var` 在 `final` 可用处改为 `final`。

---

## 4. Widget 与性能

🔴 **`build()` 纯净**：禁止在 `build()` 内做网络/文件 IO、重计算、`.listen()`、`async`/`Future.then`。
🔴 **禁止裸 `UniqueKey()`**：在 `build()` 里用 `UniqueKey()` 会让组件每帧重建；列表用 `ValueKey`/`ObjectKey`。
🟡 **拆分**：单 widget `build()` ≤ 80–100 行；`_build*()` 私有方法应抽成独立 widget 类（利于 const 传播与复用）。
🟡 **重建范围**：`setState`/`Consumer`(Provider) 作用域尽量小；大列表用 `ListView.builder`，禁止 `ListView(children: [大量…])`。
🟡 **图片**：网络图带缓存 + placeholder + errorWidget；`Image.asset` 指定 `cacheWidth/cacheHeight`。
💭 `Opacity` 动画用 `AnimatedOpacity`/`FadeTransition`；`IntrinsicHeight/Width` 慎用（额外布局 pass）。

---

## 5. 状态管理（Provider / ChangeNotifier 专项）

🟡 **业务逻辑外置**：UI 不发命令、不直接调 API/DB，一律经 `providers` + `modules` + `services`。
🟡 **状态形状**：互斥状态避免「布尔标志汤」（`isLoading`+`hasError`+`hasData` 可同时为真）。
   建议用轻量 `AsyncState<T>` 枚举（`initial/loading/success/error`），或显式 `sealed class`。

```dart
// 🟡 反模式（process_manager_provider.dart 现状）
bool _isLoading = false; String? _errorMessage; List<ProcessInfo> _processes = [];

// 🟡 推荐
sealed class ProcessState {}
class ProcessLoading extends ProcessState {}
class ProcessLoaded extends ProcessState { final List<ProcessInfo> data; }
class ProcessError extends ProcessState { final String message; }
```

🟡 **`notifyListeners()` 最小范围**：仅在状态真的改变后调用，避免每次都全量通知。
🟡 **dispose 清理**：provider 若创建 `Timer`/`StreamController`/`.listen()`，必须 `dispose()` 中释放。
🟡 **挂载检查**：`async` 回调后再 `setState`/`navigator`/`ScaffoldMessenger` 前，确认 widget 仍 `mounted`/``context.mounted``。
💭 局部 UI 状态（勾选/滑块/动画）用 `setState`/`ValueNotifier`，不要过度全局化。

---

## 6. 安全（SEC-001 ~ SEC-010 落地检查）🔴

本项目已有成熟安全基线（见 `../openspec/README.md` 与 `lib/utils/command_executor.dart`），
**每条涉及系统操作的 PR 必须逐条核对**：

| 编号 | 要求 | 机器/人工 |
|------|------|-----------|
| SEC-001 | 进程终止：`Process.run(exe, [args], runInShell:false)`，参数数组化，禁字符串拼接 | 人工 |
| SEC-002 | 启动项/注册表：路径白名单 `_allowedRegistryPathPrefixes` | 人工 |
| SEC-003 | 清理命令：子命令白名单，`runInShell:false` | 人工 |
| SEC-005 | PID 校验 `4 ≤ pid ≤ 65535` 且非系统关键进程（`CommandExecutor.validatePid`） | 人工 |
| SEC-006 | 路径注入：`PathValidator.isPathSafe`（防 `..`/根/白名单） | 人工 |
| SEC-007 | 导出扩展名白名单 `.log/.json/.txt` | 人工 |
| SEC-008 | `LogManager` 单例生命周期由 provider 管理 | 人工 |
| SEC-009 | 错误消息脱敏：`ErrorMessageSanitizer.sanitize(includeDetails:false)`，不向用户暴露原始异常 | 人工 |
| SEC-010 | 命令超时：默认 30s（`CommandExecutor.defaultTimeout`），超时须让调用方感知 | 人工 |

🔴 **命令执行**：一律走 `CommandExecutor.run`，**禁止** `Process.run`/`powershell -Command` 拼接用户输入、
   **禁止** `runInShell:true` 处理不可信输入。
🔴 **密钥**：API key 不硬编码，用 `--dart-define`/`.env`（不入库）；敏感数据用平台安全存储。
🔴 **输入校验**：所有用户输入在落库/发命令前校验（路径、PID、扩展名、深层链接 URL）。
🔴 **不泄露**：日志/UI 不打印 token、密码；异常原始串经 `ErrorMessageSanitizer` 处理（参考 `command_executor.sendToRecycleBin` 的 `dev.log` 用法）。

```dart
// 🔴 GOOD（command_executor.dart 范本）
await Process.run('powershell.exe', ['-NoProfile','-NonInteractive','-Command', ps],
  runInShell: false).timeout(defaultTimeout, onTimeout: () => throw TimeoutException(...));
dev.log('sendToRecycleBin 失败: ${ErrorMessageSanitizer.sanitize(e.toString())}', ...);
```

---

## 7. 错误处理与日志

🔴 **不崩溃**：API/命令错误必须映射为用户友好 UI（loading/success/error 三态），禁止红屏崩溃。
🟡 **日志分级**：用 `dart:developer` `log()` 或 `LogManager`，禁止 `print()`（已被 `avoid_print: error` 拦截）。
🟡 **异常映射**：原始异常（网络/解析）在到达 UI 前转为本地化友好文案；原始串仅入日志（SEC-009）。
🟡 **全局兜底**：`FlutterError.onError` / `PlatformDispatcher.instance.onError` 应接管（建议 Sentry/Crashlytics）。
💭 非致命错误带堆栈上报；错误报告可附带用户标识便于排查。

---

## 8. 测试

当前覆盖极低（136 个 lib 文件仅 2 个测试）。新代码须补齐：

🔴 **单测**：所有业务逻辑（providers/modules/services/utils，尤其校验器与命令封装）必须有单测。
🟴 **覆盖率门禁（建议）**：CI 新增代码行覆盖 ≥ 70%，核心逻辑 ≥ 80%（见 `process.md` 路线图）。
🟡 **隔离**：外部依赖（API/DB/服务）用 `mock`/`fake`；一个测试文件只测一个类；不共享可变状态。
🟡 **状态全覆盖**：loading→success、loading→error、retry、空态、边界值都要有例（参考 `test/path_validator_test.dart`）。
🟡 **widget 测试**：关键交互（进程终止二次确认、表单校验）应覆盖。
💭 集成测试覆盖核心用户流；golden 测试用于设计关键组件。

---

## 9. 可访问性

🟡 **语义**：交互元素有可访问描述；纯装饰用 `ExcludeSemantics`；图片带 `semanticLabel`。
🟡 **对比度**：文字/背景对比 ≥ 4.5:1（设计令牌已保证，但自定义色须自查）。
🟡 **触控目标**：可点区域 ≥ 48×48；颜色不作为唯一状态指示（配图标/文字）。
💭 支持系统字号缩放；焦点顺序符合视觉阅读顺序。

---

## 10. 依赖与包

🟡 **选型**：优先已验证发布者、近 1 年有更新、pub points ≥ 130 的包。
🟡 **约束**：依赖用 `^` 语义版本；定期 `flutter pub outdated`；生产 `pubspec.yaml` 不写 `dependency_overrides`（临时修复须注释 issue 链接）。
💭 控制传递依赖数量（每个依赖是攻击面）；`pubspec.yaml` 保持整洁无未用依赖。

---

## 11. 国际化（l10n）

pubspec 已引入 `flutter_localizations` + `intl`。

🔴 **可见文案**：所有面向用户的字符串经 l10n 访问器，禁止 widget 内硬编码中文字符串
   （如 `process_manager_provider.dart` 中 `'终止进程失败'` 应走 l10n）。
🟡 **格式**：日期/数字/货币用 locale-aware 格式化；不用字符串拼接做本地化文本。
💭 模板含译者上下文注释；占位符带类型；无缺键。

---

## 12. 静态分析（自动门禁）

🔴 **零告警合并**：`flutter analyze` 必须无 error（由 `analysis_options.yaml` 强制）。
🟡 **`// ignore:` 需理由**：每个抑制必须注释说明为何合理（禁止为过 lint 而抑制）。
🟡 **CI 必过**：`build.yml` 中 `flutter analyze` + `flutter test` 失败即阻断合并（后续追加覆盖率门禁）。

---

## 附：本仓库已具备的良好实践（评审时请延续）

- ✅ `CommandExecutor` 命令安全封装（参数数组、`runInShell:false`、超时、`ErrorMessageSanitizer`）。
- ✅ `PathValidator` 路径安全校验（绝对路径/扩展名白名单/父目录遍历拦截）。
- ✅ `process_manager_provider.dart` 普遍使用 `unawaited(logError(...))` 的正确异步处置。
- ✅ 设计令牌单一来源（`sysmaster_theme.dart`）与 10+ `Sys*` 组件库。
- ✅ `../openspec/` 以「原型屏 id ↔ 模块 API ↔ Screen ↔ spec」最小颗粒度对齐需求。

> 评审者请将上述标准与 [`checklist.md`](checklist.md) 对照使用；标准修订须经团队评审并更新版本号。
