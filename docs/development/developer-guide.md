# SysMaster-Pro 开发指南

> **本文档状态**：已于 **v1.8.214 文档同步轮** 重写为 **Rust 现行实现口径**——原 Flutter/Dart 时代的技术栈表（Provider / fl_chart / process_run / system_info2）、`.NET Framework` 要求与重复的环境搭建章节已删除或改为链接。头部「文档版本 / 对应应用版本」按项目约定（`docs/ARCHIVE.md` §5）冻结保留历史原貌，不回刷。
> **当前版本以根 `Cargo.toml` `[workspace.package].version` 为准**（v1.8.214）。架构权威见 [`standards/architecture-spec.md`](../standards/architecture-spec.md)，任务追踪见 [`tasks.md`](../tasks.md)。

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**: Sut
**对应应用版本**: 1.8.205

> **🟢 纯 Rust 主线（已切换）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。

---

## 1. 项目概述

SysMaster-Pro 是 **Windows 10/11 64 位专属**的系统性能优化工具，提供 CPU / 内存 / 磁盘 / 网络 / 进程 / 启动项等资源监控，以及临时文件清理、启动项管理、内存整理与系统优化等操作。当前唯一实现是 **纯 Rust 工作区**（无 Web 前端、无 Flutter/Dart）。

| 分类 | 技术 |
| ---- | ---- |
| 语言 / 工具链 | Rust 2021（MSRV 1.99，工具链 `stable` + clippy + rustfmt） |
| UI | Iced 0.14（`crates/sm-ui`，10 屏：6 基础 + 4 专家） |
| 系统交互 | `windows-rs`（`native` feature 门控） |
| 序列化 | serde + serde_json |
| 宿主 | Tauri 2（`src-tauri/`，独立 workspace，过渡宿主） |

> 依赖矩阵详见 [`architecture/tech-stack.md`](../architecture/tech-stack.md)；分层与依赖方向详见 [`standards/architecture-spec.md`](../standards/architecture-spec.md)。

## 2. 环境准备

**详见 [`technical/开发环境搭建.md`](../technical/开发环境搭建.md)**（不在此重复）。必需项摘要：

- Rust `stable`（`rustup` 安装；`rust-toolchain.toml` 固定组件 clippy / rustfmt）；
- **Visual Studio 2022「使用 C++ 的桌面开发」工作负载 + Windows SDK**（缺 SDK 会在链接阶段报 `kernel32.lib` 缺失——环境问题，非代码问题）；
- Git；Node.js 仅用于运行 `scripts/` 下的纯标准库门禁脚本（**无** `npm install` 步骤）。

## 3. 代码库导航

```
crates/
├── sm-core/    # 底座：数据契约 models/、维护编排 maintenance/、连接解析 net.rs、偏好 prefs.rs、窗口状态
├── sm-sys/     # 系统层：windows-rs 原生采集与写操作（cleanup/ hardware/ metrics/ process/ startup/ + 门面）
├── sm-app/     # 用例门面：PlatformCall<T>（Ok / Fallback / Failed）契约
├── sm-elevate/ # 提权层：白名单 op + 参数校验 + 一次性 token（当前未接线）
└── sm-ui/      # 桌面 UI：app/（根 Model + 导航）、各屏 <screen>.rs、i18n/（三语）、theme.rs
src-tauri/      # Tauri 2 过渡宿主（独立 workspace）
site/           # 纯静态介绍页（无构建链，非应用前端）
scripts/        # CI 门禁脚本（版本一致性、200 行上限）
docs/           # 规范与指南（现行规范见 standards/README.md）
```

## 4. 新增功能的标准流程

1. **对齐范围**：在 `docs/tasks.md` 确认需求与验收口径（不凭记忆开工）。
2. **判定落点层**（依赖方向单向向下，禁止反向）：

   | 变更类型 | 落点 |
   | -------- | ---- |
   | 新的数据契约 / 纯逻辑 | `crates/sm-core/src/`（零 UI、零 windows-rs，可无头单测） |
   | 新的 Win32 采集 / 写操作 | `crates/sm-sys/src/<domain>/` |
   | 对外用例与错误语义 | `crates/sm-app/src/` |
   | 界面与交互 | `crates/sm-ui/src/` |
   | 需管理员权限的动作 | `crates/sm-elevate/src/`（白名单 op + 校验，**接线前须如实标注不可用**） |

3. **新增屏位**（以当前 10 屏为参照）：`screen.rs` 增枚举（按需标记 `is_expert()`）→ `nav.rs` 增侧栏项（专家屏按分档隐藏）→ 根 `App` / `app/navigation.rs` 接入路由与瞬态清理 → `i18n/table.rs` 补齐**三语**词条 → `docs/features/` 增模块文档并更新映射表。
4. **补测试**：同 crate 内 `#[cfg(test)] mod tests` 写单元测试；跨 crate 契约写 `crates/*/tests/` 集成测试；边界与失败路径优先（详见 [`technical/测试策略与方法.md`](../technical/测试策略与方法.md)）。
5. **自检门禁**：`cargo fmt --all --check` → `cargo clippy --workspace --all-targets --locked -- -D warnings` → `cargo test --workspace --locked --exclude sm-ui`（涉及 UI 另跑 `cargo test -p sm-ui --locked`）→ `node scripts/check_version_consistency.mjs` → `node scripts/check_large_files.mjs`。
6. **同步文档与版本**：见 §9。

## 5. 编码约定

| 项 | 约定 |
| -- | ---- |
| 格式 / 静态检查 | `rustfmt` 排版（`cargo fmt`）；`clippy -D warnings` **零告警** |
| 命名 | crate / 模块 `snake_case`；类型 `PascalCase`；常量 `SCREAMING_SNAKE_CASE`；函数与变量 `snake_case` |
| 注释 | **中文**注释；关键逻辑说明「为什么」而非「做了什么」；`unsafe` 块必须附安全说明 |
| 文件体积 | **单文件 ≤200 行**（`scripts/check_large_files.mjs` 门禁）；超限按职责拆分（UI 组件 / 纯函数 / 常量 / 测试各自成文件） |
| 错误处理 | 门面层 `Result<T, String>`（携带可展示文案）；缺测用 `Option::None`；**不 `unwrap` / `expect`**（测试与启动必败路径除外）；失败不静默吞 |
| 三态契约 | 列表类返回 `CollectList`（`Ok` / `Fallback` / `Failed`），如实反映采集完整性 |
| i18n | 文案一律入 `i18n/table.rs`；**三语齐全**；占位符用 `tf()`（单趟插值） |
| 版本头注释 | **仅被改动的文件**更新头注释版本；不批量回刷未改动文件 |

## 6. 原生层（`sm-sys`）开发注意

- **禁止 shell 字符串拼接**：一律 `windows-rs` 传参；唯一外部进程是测速用的 `ping.exe`（`Command::arg` 独立传参）。
- **长度单位**：`RegQueryValueExW` / `RegEnumValueW` 的 `lpcbData` 以**字节**计（u16 缓冲须 ×2），`lpcchValueName` 才是字符数。
- **宽字符串必须 NUL 结尾**（`PCWSTR`），否则 Win32 越界读取。
- **句柄显式释放**：所有提前返回路径（含失败分支）都要 `CloseHandle`。
- **数值边界**：PID 等须校验范围，**不得用 `as` 截断**（`i64 as u32` 会低位回绕命中错误进程）。
- **枚举错误不得当结束**：`ERROR_MORE_DATA` / 访问拒绝须与「枚举完成」区分，否则列表被静默截断却报成功。
- `native` feature 未开启时不编译 Win32 调用，可在无 SDK 环境做 `clippy` / `fmt` 验证。

## 7. UI 层（`sm-ui`）开发注意

- **Elm 架构**：每屏 `State` + `Message` + `update` + `view`；根 Model 在 `app.rs`（消息枚举拆到 `app/message.rs`，导航策略在 `app/navigation.rs`）。
- **瞬态管理**：二次确认、已翻译提示、测速 / 维护结果等瞬态须在**切屏与切换语言时失效**（各屏实现 `clear_transient()`，由 `navigation` 统一调用），否则会出现陈旧快照与语言混杂。
- **可达性**：专家屏在简单版下不可达——校验必须落在**屏位的唯一写入点**，不要只放在模式切换分支。
- **主题**：颜色 / 间距取自 `theme.rs` 令牌，**不硬编码**色值。
- **性能**：当前采集与测速在 `update` 中**同步执行**，长耗时操作会冻结界面——新增耗时能力时应优先考虑 `Task` 异步化，并加请求序号防旧结果覆盖新状态。

## 8. 测试要求

新增 / 修改功能时，最低要求：①核心纯逻辑有单元测试；②边界与失败路径有断言；③不引入 `unwrap`  panic 路径。完整策略、示例与 CI 门禁见 [`technical/测试策略与方法.md`](../technical/测试策略与方法.md) 与 [`standards/testing-standard.md`](../standards/testing-standard.md)。

## 9. 提交与版本同步

1. 提交前跑完 §4.5 的全部门禁；
2. **版本展示位同步**（10 处，权威源为根 `Cargo.toml`）：以 `node scripts/check_version_consistency.mjs` 为准，详见 `CONTRIBUTING.md` §11；
3. 更新 `CHANGELOG.md` 对应版本小节（新增小节或补齐既有小节，格式遵循语义化版本）；
4. 受影响文档同步（含 `docs/` 现行规范）；历史归档文档**只标注不重写**；
5. 提交信息遵循项目规范（类型前缀 + 简明主题 + 必要的影响说明）；
6. PR 描述含**变更总结 + 动机 + 测试说明**；本机因缺 Windows SDK 无法编译时，**如实标注「待 CI 验证」**，不把计划验证当作已验证。

## 10. 常见扩展场景速查

| 场景 | 主要涉及位置 |
| ---- | ------------ |
| 新增系统指标 | `sm-core/src/models/metric.rs`（契约）+ `sm-sys/src/metrics.rs`（采集）+ 对应屏 `view` |
| 新增屏位 | `sm-ui/src/screen.rs`、`nav.rs`、`app.rs`/`app/navigation.rs`、`i18n/table.rs`、`docs/features/` |
| 新增自启项来源 | `sm-sys/src/startup/`（枚举 + 写回）+ `sm-ui/src/startup.rs` |
| 新增白名单提权 op | `sm-elevate/src/ops.rs`（枚举与解析）、`validate.rs`（参数校验）、`token.rs`（握手） |
| 新增 i18n 词条 | `sm-ui/src/i18n/table.rs`（**三语齐全**） |
| 调整门禁阈值 | `scripts/check_*.mjs` + `.github/workflows/build.yml` 同步 |
