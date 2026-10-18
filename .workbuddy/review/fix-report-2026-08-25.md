# SysMaster-Pro 审查问题修复报告（2026-08-25 晚）

> 配套审查报告：`code-review-2026-08-25.md`
> 范围：可安全落地的 P0 崩溃 + SEC-009 泄露 + 落地页 EO 部署问题。
> 沙箱无法编译/联网，所有 Dart 改动需用户在本地 `flutter analyze && flutter test` 最终验证。

## 一、已修复（按优先级）

### 🔴 P0 — 进程管理页崩溃
- **根因**：`lib/main.dart` 仅注册 4 个 Provider，漏 `ProcessManagerProvider`；`process_manager_screen.dart` 用 `Provider.of<ProcessManagerProvider>` 无作用域 → 打开即 `ProviderNotFoundException`。
- **修复**：`main.dart` 补 `import 'providers/process_manager_provider.dart'` + `ChangeNotifierProvider(create: (_) => ProcessManagerProvider())`。

### 🟡 SEC-009 根因 — 日志层统一脱敏（一次性消除全部日志泄露）
- **根因**：`lib/modules/log_manager.dart` 旧 `_log` 仅做 `password/secret/api_key/token` 关键词替换，**栈帧完全不脱敏**，`stackTrace.toString()` 原样写盘（含 `C:\Users\<用户名>`）。
- **修复**：
  - `log_manager.dart` `_log` 对 `message` 与 `stackTrace` 统一 `ErrorMessageSanitizer.sanitize(includeDetails:true)`。
  - `error_message_sanitizer.dart` 路径正则放宽至覆盖两段路径（`C:\Users\name` 等）。
- **效果**：所有 `logError('…$e')` / `logError('…$file.path')` / 栈帧泄露，在写入日志前被统一脱敏，**无需逐个改调用点**。

### 🟡 SEC-009 UI 层 — 清理直显原始异常
- 屏幕：`disk_management_screen` / `network_monitor_screen` / `memory_optimizer_screen` / `system_optimization_screen` / `c_drive_cleaner_screen` 的 `_error = e.toString()` 与 `SysToast.show(e.toString())` → 安全文案「操作失败，详情见日志」。
- 服务结果文案：`system_optimizer.dart`(418/470/498/534/571)、`system_cleaner_optimizer.dart`(48/198) 的 `OptimizationResult.message` → 安全文案。
- `settings_provider.dart`：`updateSettings`/`resetSettings` 的 `rethrow` → `throw Exception('设置保存/重置失败')`（不再向调用方暴露原始异常）。
- `command_executor.dart`：错误分支 `stderr: e.toString()` → 通用串 `'command execution failed'`。
- `system_cleaner_optimizer.dart` / `c_drive_cleaner_service.dart`：清理 `errors` 列表去掉 `${file.path}` 与 `$e`（避免回显含用户名路径）。

### 🟡 落地页 EO 部署
- 版本漂移：`landing/index.html`(第22/76行) + `landing/app.js`(第13行) `1.8.27` → `1.8.32`（对齐 `pubspec.yaml`）。
- 新增 `landing/_headers`：CSP / X-Content-Type-Options / Referrer-Policy / X-Frame-Options + 缓存策略。
- 新增 `landing/DEPLOY.md`：EO 控制台配置（框架=纯静态、构建命令留空、输出目录=`landing`）+ 上线后需补项。

## 二、校验
- 重跑 grep：lib 内无残留 `e.toString()` UI 展示点（`command_executor.dart` 的 `TimeoutException rethrow` 属有意保留，不含敏感信息）。
- `ErrorMessageSanitizer` 正则语法已复核（Dart raw string 正确）。

## 三、未改（高风险，需本地编译测试，已与用户说明）
以下属重构类，改动面大、需 `flutter analyze+test` 验证，本轮未动：
1. `wmic` 仍 30+ 处 → 统一 PowerShell/CIM（Win11 24H2 已移除 wmic）。
2. `performance_optimization_service.dart` 空操作"优化"方法 + `_getNetworkSpeed` 硬编码 `0/0` + 魔法阈值常量化。
3. `AsyncState` 全量统一（perf_monitor/perf_optimizer 仍用自定义 bool 状态、无错误态）。
4. `ProcessManagerProvider` 注入具体类（无 Port）；Module 层直接 `LogManager()` 单例未注入。

## 四、⚠️ 紧急提醒
本仓库存在"未提交改动被外部修改器回退"现象（本轮 `system_optimizer.dart:498` 即被回退一次、已重改）。**请立即 `git add` / `commit` 本轮所有改动**，否则可能被再次覆盖。
