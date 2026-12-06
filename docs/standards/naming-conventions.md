# 命名与代码风格规范（Rust / Iced 主线）

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**作者**: Sut
**对应应用版本**: 1.8.225

> **当前主线：纯 Rust（Iced 0.14，Elm 架构）**。本规范取代 v1.8.x（Flutter/Dart）时代的旧版同名文档。旧版中有关 Dart/Flutter 的命名与示例（小驼峰文件名、大驼峰类名、`lib/**` 目录、Provider 等）**已全部作废**，仅作历史留痕，不再具有约束力。
>
> 本规范与根目录 [`CONTRIBUTING.md`](../../CONTRIBUTING.md) 中的「命名规范 / 编码约定」章节同源；贡献者以 `CONTRIBUTING.md` 为准，本文提供细则与示例。提交信息格式、分支管理、PR 流程、版本号策略统一见 `CONTRIBUTING.md`，本文不重复。

## 1. 总体原则

- **单一语言栈**：全仓为 Rust（edition 2021）。桌面 UI 用 Iced（`crates/sm-ui`），系统能力用 `windows-rs`，无 React/TS/Node 前端（不漂移硬约束见 `docs/openspec/AGENTS.md §0`）。
- **由工具强制**：格式与大部分风格由 `cargo fmt` 与 `cargo clippy -D warnings` 在 CI 强制，本规范只规定工具不覆盖的约定与意图。
- **中文注释、英文标识符**：代码标识符一律英文 snake/UpperCamel；关键逻辑以中文注释解释「为什么」。
- **最小可见性**：默认模块私有，仅在跨 crate 或跨模块确实需要时 `pub` / `pub(crate)`。
- **不引入未使用的抽象**：优先具体类型与直白实现，避免过早泛型与 trait 层。

## 2. 命名规范

与 `CONTRIBUTING.md` 一致，并补充示例：

| 类型 | 规范 | 正确示例 | 错误示例 |
|------|------|----------|----------|
| 文件 / 模块 | `snake_case.rs` | `disk_cleanup.rs`、`metrics.rs` | `diskCleanup.rs`、`Metrics.rs` |
| 目录（模块） | `snake_case` | `cleanup/`、`process/` | `Cleanup/`、`processMgr` |
| 结构体 / 枚举 / Trait | `UpperCamelCase` | `SystemSnapshot`、`StartupItem` | `system_snapshot`、`startup_item` |
| 函数 / 方法 / 变量 / 字段 | `snake_case` | `collect_metrics`、`is_enabled` | `collectMetrics`、`IsEnabled` |
| 常量 / 静态量 | `SCREAMING_SNAKE_CASE` | `MAX_RETRY`、`DEFAULT_TIMEOUT_MS` | `maxRetry`、`defaultTimeout` |
| 枚举变体 | `UpperCamelCase` | `CleanupLevel::Light` | `CleanupLevel::light` |
| 宏（macro_rules!） | `snake_case!` | `impl_collect!` | `ImplCollect!` |
| 泛型类型参数 | 单大写字母或 `UpperCamelCase` | `T`、`E`、`Item` | `item`、`TYPE` |
| 布尔字段 / 函数 | `is_` / `has_` / `can_` 前缀 | `is_running`、`has_error` | `running`、`error_flag` |

### 2.1 补充约定

- **错误类型**：现行统一 `Result<T, String>`（`sm-sys` / `sm-elevate`）或 `PlatformCall<T>`（`sm-app` 门面）；**全仓无自定义错误枚举、未引入 `thiserror`**，`MetricsError` / `CleanupError` 仅为历史示例，不得作为现行契约（见 `sm-sys/src/lib.rs` 安全契约）。
- **领域模型**：与 `sm-core::models` 对齐，结构体名用名词（`NetworkConnection`、`LargeFileItem`、`SystemMetric`）。
- **采集函数**：统一返回 `Result<T, E>` 或 `Option<T>`；缺测返回 `None`（缺键 ≠ 零），禁止以 `0` / 占位值兜底（见 §5 与 `sm-sys/src/lib.rs` 安全契约）。
- **命令式函数**：以动词开头（`trim_memory`、`toggle_startup_item`、`list_processes`）。
- **测试函数 / 文件**：见 §7。

## 3. 可见性与模块边界

- 模块内默认私有（`fn foo()` / `struct Foo` 不加 `pub`）。
- 仅当被同 crate 其他模块或上层 crate 需要时才 `pub`。
- **优先 `pub(crate)`** 而非 `pub`：跨模块但不过度暴露到 crate 外的 API 用 `pub(crate)`。
- 跨 crate 公开 API 集中通过 `lib.rs` 的 `pub use` 再导出（如 `sm-core` 的 `pub use models::{...}`），调用方从 crate 根引入，避免深层路径。

## 4. 编码风格

- **格式化**：以 `rustfmt` 默认配置为准（`cargo fmt --all --check` 在 CI 强制）。缩进 4 空格、行宽默认 100、LF 换行。
  - 注：`docs/` 下的 Markdown 文档行宽以 `doc-format.md` 的 ≤80 为准，与 Rust 代码无关。
- **源文件长度**：单文件 **不超过 200 行**，超限按职责拆分（CI `scripts/check_large_files.mjs` 拦截；先例：`sm-sys/src/cleanup.rs` 209 行 → `cleanup/junk.rs` + `trim.rs`）。
- **注释**：关键逻辑、安全敏感分支、`unsafe` 块必须有中文注释说明原因。
- **调试输出**：生产代码禁止遗留 `dbg!` / 临时 `println!`；当前无日志写入方与统一日志设施（见 `error-handling.md`），不得虚构日志调用。
- **所有权与错误处理**：优先 `?` 传播错误；避免在库代码中 `unwrap()` / `expect()`（仅测试与启动期不可恢复配置可用 `expect` 并写明原因）。
- **`unsafe`**：仅在 FFI / windows-rs 必要处使用，必须附 `// SAFETY:` 注释说明不变式（CI clippy 门禁与 `code_review/checklist.md` 核查）。
- **并发**：跨线程共享状态优先 `Arc<Mutex<_>>` / `RwLock`，Iced 侧用 `Task` / `Command` 异步消息，禁止在 UI 线程阻塞。

## 5. 错误处理与安全红线（与 `code_review` 协同）

- **错误建模**：领域错误用 `Result<T, String>`（无自定义错误枚举 / 无 `thiserror`），`sm-app` 门面用 `PlatformCall<T>`；缺测指标用 `Option<T>` 显式表达「无数据」。
- **用户可见错误**：原始错误在到达 UI 前脱敏（不暴露路径 / PID / 原始异常栈），转为中文友好文案。
- **系统操作安全**（详见 `docs/code_review/standard.md` 与 `sm-sys` 安全契约）：
  - 外部命令一律用 `Command::args` **参数数组**调用，**禁止** shell 字符串拼接（防注入）。
  - 含外部输入路径的调用禁止命令行拼接；无法原生化而必须走 PowerShell 时，参数经 base64 通道传入。
  - PID 校验 `4 ≤ pid ≤ 65535` 且非系统关键进程；路径校验防 `..` / 根遍历 / 白名单。
  - 提权代理一次性 token 由 OS CSPRNG 生成（`sm-elevate` 的 `getrandom`），禁止时间戳 + pid 等可预测构造。
  - 环境变量展开仅允许白名单键（`validate::expand_env`）。
- **密钥**：代码与日志不得含密钥 / Token；敏感数据不入库。

## 6. 与既有规范的分工（消除冗余）

| 主题 | 权威文档 |
|------|----------|
| 命名 / 风格（本规范） | `docs/standards/naming-conventions.md` |
| 架构分层 / 目录边界 | `docs/standards/architecture-spec.md` · `docs/standards/directory-structure.md` |
| 提交信息 / 分支 / PR / 版本 | 根 `CONTRIBUTING.md` · `.github/PULL_REQUEST_TEMPLATE.md` |
| 代码审查标准 / 流程 / 清单 | `docs/code_review/standard.md` · `process.md` · `checklist.md` |
| 测试 / 错误处理 / 状态 / UI / i18n | `docs/standards/` 对应文档 |

> 本规范不重复上述文档已覆盖的提交、分支、审查内容；如与 `CONTRIBUTING.md` 冲突，以 `CONTRIBUTING.md` 为准。

## 7. 测试约定

- **单元测试**：与被测代码同文件尾部 `#[cfg(test)] mod tests { ... }`，或同模块私有；纯函数与小结构优先内联。
- **集成测试**：`crates/<crate>/tests/*.rs`，模拟跨模块 / 跨 crate 调用（如 `sm-core/tests/no_frontend_drift.rs` 守卫）。
- **命名**：测试函数 `snake_case`、动词 + 期望，如 `fn trim_memory_releases_reclaimable()`；用 `group`（`#[test]` 集合）组织相关用例。
- **断言**：用 `assert!(...)` / `assert_eq!` / `assert!(result.is_ok())`；覆盖成功 / 错误 / 边界 / 缺测（`None`）路径。
- **运行**：`cargo test --workspace`；`sm-ui` 单独 `cargo test -p sm-ui`（iced 渲染需 GPU，CI 仅编译 + 单测）。

## 8. 术语统一（避免前后矛盾）

| 旧（Flutter 时代，已作废） | 现（Rust 主线） |
|---------------------------|------------------|
| `lib/` 目录、Dart 文件 | `crates/<crate>/src/`、`.rs` 文件 |
| 小驼峰文件名 / 大驼峰类名 | `snake_case` 文件 / `UpperCamelCase` 类型 |
| Provider / ChangeNotifier | Iced `State` + `Task`/`Command` 消息（sm-ui 各屏承载状态，无 `sm-core::AppState` 聚合类型） |
| `flutter analyze` | `cargo clippy -D warnings` + `cargo fmt --check` |
| `_test.dart` | `tests/*.rs` 或 `#[cfg(test)]` |
| 前端 `site/` / React | 无应用前端；`site/` 仅纯 HTML 项目介绍页（过渡宿主内嵌参考，非交付路径） |
| `pubspec.yaml` / `package.json` | `Cargo.toml`（`[workspace.package].version` 为消费者，唯一版本源为根 `VERSION`） |

## 9. 提交信息编码（UTF-8，必读）

提交信息、代码、文档一律 UTF-8（无 BOM）。Windows 终端须 `chcp 65001`。CI / Agent 回显含中文的 `git log` 时，按 `CONTRIBUTING.md` 与 `code_review` 既有约定走「写文件 → 还原 → 读取」通道，避免 GBK 误读乱码。该约定属于提交工序，细则见 `CONTRIBUTING.md` 与 PR 模板。

## 10. 版本历史

| 版本 | 更新日期 | 更新内容 | 作者 |
|------|----------|----------|------|
| 1.8.202 | 2026-11-04 | 由 Flutter/Dart 全面重写为纯 Rust（Iced）命名与风格规范；对齐 `CONTRIBUTING.md`，移除 Dart 示例，补充安全红线 / 测试约定 / 术语统一表 | Sut |
| 1.8.189 | 2026-10-21 | 旧版：Flutter/Dart 命名与风格（已作废） | Sut |
