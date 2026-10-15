# 代码审查速查清单（Reviewer Checklist）

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；行为契约（openspec spec + 验证清单）不变，v2.0 切换后本规范按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

> 配合 [`standard.md`](standard.md) 使用。逐项核对，意见用 🔴🟡💭 定级。
> 打印版：评审前过一遍，重点关注 🔴 行。

## 🔴 必须修（Blocker）
- [ ] **安全**：命令走 `CommandExecutor.run`，参数数组化、`runInShell:false`（SEC-001/003）
- [ ] **安全**：PID 经 `validatePid`（4–65535 且非系统进程，SEC-005）；路径经 `PathValidator.isPathSafe`（SEC-006）
- [ ] **安全**：导出扩展名白名单 `.log/.json/.txt`（SEC-007）；密钥不硬编码、不入库
- [ ] **安全**：错误消息经 `ErrorMessageSanitizer.sanitize`，不向用户暴露原始异常（SEC-009）
- [ ] **安全**：命令默认 30s 超时且超时让调用方感知（SEC-010）
- [ ] **崩溃**：API/命令错误有 loading/success/error 三态 UI，无红屏
- [ ] **依赖方向**：上层未反向 import 下层；`services`/`models` 不依赖 `screens`/`providers`
- [ ] **令牌**：颜色来自 `colorScheme`/`ExtraTokens`，无 `Colors.*`/hex；间距用 `SysMasterTokens`
- [ ] **组件**：复用 `Sys*` 组件，无裸 `ElevatedButton`/`Card`/`AlertDialog`
- [ ] **裸 catch**：`catch` 带 `on` 子句；不捕获 `Error` 子类
- [ ] **丢弃 Future**：`unawaited(...)` 显式标注
- [ ] **analyze**：`flutter analyze` 零 error（`analysis_options.yaml` 生效）
- [ ] **测试**：业务逻辑（providers/modules/services/utils）有单测

## 🟡 应当修（Suggestion）
- [ ] **DI**：状态管理器不内部 `new` 服务，改构造函数注入
- [ ] **状态形状**：互斥状态不用「布尔标志汤」，用 `AsyncState`/`sealed`
- [ ] **build 纯净**：无 IO/重算/`.listen()`/`async` 于 `build()`
- [ ] **拆分**：单 widget `build()` ≤ 80–100 行；`_build*()` 抽成独立 widget
- [ ] **重建范围**：`setState`/`Consumer` 最小作用域；大列表用 `ListView.builder`
- [ ] **暗色**：`darkTheme` 下可读，无浅色背景假设
- [ ] **dispose**：`Timer`/`StreamController`/`.listen()` 已释放
- [ ] **挂载**：async 后 `setState`/导航/`ScaffoldMessenger` 前校验 `mounted`/`context.mounted`
- [ ] **l10n**：用户可见文案走国际化，无 widget 内硬编码中文
- [ ] **日志**：用 `log()`/`LogManager`，无 `print`
- [ ] **输入校验**：所有用户输入（路径/PID/URL/扩展名）发送前校验
- [ ] **依赖**：`^` 语义版本；无 `dependency_overrides`；`flutter pub outdated` 无高危
- [ ] **覆盖**：新增代码覆盖达标（M2 ≥70%，核心 ≥80%）
- [ ] **`// ignore:`**：每个抑制有理由注释
- [ ] **Rust（v2.0，涉 `crates/**` 时）**：`cargo clippy -D warnings` 警告清零；`unsafe` 块均有 `// SAFETY:` 注释与理由
- [ ] **Tauri（v2.0，涉 `#[tauri::command]` 时）**：参数已校验（路径/PID/枚举白名单）；PowerShell 字符串拼接已被原生调用替代

## 💭 可选（Nit）
- [ ] `final`/`const` 使用、`late` 节制、Dart 3 现代写法（switch/if-case/records）
- [ ] 命名一致（PascalCase 类 / camelCase 变量 / `_` 私有）；文件 ≤ 200 行
- [ ] 语义/可访问性：`semanticLabel`、对比度 ≥4.5:1、触控 ≥48×48
- [ ] 注释清晰、无冗余；单文件职责单一

## 评审收尾
- [ ] 给每条意见标 🔴🟡💭；点名表扬良好实践
- [ ] 安全/架构变更已请指定评审者 Approval
- [ ] 结论明确：Approve / Request changes
