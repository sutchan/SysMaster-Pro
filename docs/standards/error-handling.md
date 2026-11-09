# 错误处理与日志规范（Rust 主线）

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**: Sut
**对应应用版本**: 1.8.205

> **当前主线：纯 Rust（`crates/` 工作区）**。本文取代 v1.8.x（Flutter/Dart）时代的错误处理规范。旧版中 `throw`/`CustomError`/`LogManager`(Dart) 等表述已作废；行为契约（5 级日志、敏感信息保护、不吞异常、缺测返回 `None`）不变，已落到 `sm-sys`/`sm-elevate` 真实模块。

## 1. 概述

本规范定义 SysMaster-Pro 的错误建模、日志与用户反馈约定，确保错误被正确捕获、映射与记录，便于排查且不泄露敏感信息。

## 2. 错误建模

### 2.1 优先 `Result<T, E>`
- 可预期错误返回 `Result<T, E>` 并用 `?` 传播；`E` 用 `thiserror` 派生 `Display` / `Error`，错误枚举以 `Error` 结尾（`MetricsError`、`CleanupError`）。**规划中**：当前系统层门面暂以 `Result<T, String>` 携带错误文案（见 `sm-sys/src/lib.rs` 安全契约），后续统一为错误枚举。
- **禁止**在库代码关键路径 `unwrap()` / `expect()` 未处理错误；启动期不可恢复配置可用 `expect("原因")`。

### 2.2 缺测用 `Option<T>`
- 指标缺测返回 `None`（缺键 ≠ 零），禁止以 `0` / 占位值兜底（见 `sm-sys/src/lib.rs` 安全契约）。UI 显式标注「无数据」。

### 2.3 错误级别（5 级，与日志一致）
| 级别 | 说明 | 示例 |
|------|------|------|
| DEBUG | 调试信息，仅开发 | 变量值、函数入口 |
| INFO | 正常操作 | 应用启动、采集周期 |
| WARNING | 潜在问题 | 配置缺失、非致命失败 |
| ERROR | 可恢复错误 | 采集失败、清理失败 |
| CRITICAL | 严重错误 | 提权失败、关键能力不可用 |

## 3. 错误处理规范

### 3.1 按变体处理
```rust
match collect_metrics() {
    Ok(m) => ui.show(m),
    Err(MetricsError::Unavailable) => ui.show_unavailable(), // native 未开启
    Err(e) => ui.show_error(sanitize(&e)),                  // 脱敏后展示
}
```

### 3.2 自定义错误枚举（示例）
```rust
#[derive(thiserror::Error, Debug)]
pub enum CleanupError {
    #[error("路径不安全: {0}")]
    UnsafePath(String),
    #[error("回收站操作失败")]
    RecycleFailed(#[from] std::io::Error),
}
```

### 3.3 恢复策略
| 错误类型 | 恢复策略 |
|----------|----------|
| 采集超时 | 返回 `None` / `Unavailable`，UI 标注，下一周期重试 |
| 权限不足 | 提示用户以管理员身份运行 / 走 `sm-elevate` 提权 |
| 文件不存在 | 返回 `None` 或友好提示，不崩溃 |
| 参数非法 | 校验失败直接返回 `Err`，不执行系统操作 |

## 4. 日志规范

### 4.1 原则
- **分级记录**：按重要性选择级别
- **结构化**：统一格式 `[时间戳][级别][模块][消息]`
- **敏感信息保护**：不记录密码、Token、原始异常栈细节（SEC-009）
- **统一设施**：生产代码禁止 `dbg!` / 临时 `println!`；经项目统一日志设施（或 `tracing`）输出

### 4.2 日志输出目标
| 目标 | 说明 | 配置 |
|------|------|------|
| 文件 | 持久化（生产） | 日志目录 + 轮换 |
| 控制台 | 实时查看（开发） | stderr/stdout |
| 远程 | 集中管理（后续） | 待定 |

### 4.3 轮换
- 按大小（>10MB）或时间（每日）轮换；保留最近 7 天。

## 5. 用户反馈规范

### 5.1 错误提示
- **友好性**：用户易懂的中文
- **明确性**：说明问题与建议（如「需要管理员权限才能执行此操作」）
- **脱敏**：不暴露路径 / PID / 原始异常；原始信息仅入日志
- **三态 UI**：加载 / 成功 / 错误，禁止红屏 / panic

### 5.2 成功提示
- 仅陈述真实发生的动作（**反模式：虚假成功**——未接入的功能不得宣称「已成功」）

## 6. 安全红线（与 `code_review/standard.md` 协同）

- 系统命令 `Command::args` 参数数组化，禁 shell 拼接（SEC-001/003）
- PID 校验 `4 ≤ pid ≤ 65535` 且非系统进程（SEC-005）；路径防 `..`/根遍历（SEC-006）
- 提权 token 由 CSPRNG 生成（SEC-012）；env 展开仅白名单（SEC-013）
- 代码与日志不含密钥 / Token

## 7. 不要吞掉错误
```rust
// 错误：吞掉
if let Err(_) = operation() {}
// 正确：记录并传播/处理
match operation() {
    Ok(v) => v,
    Err(e) => { log_error("操作失败", &e); return Err(e.into()); }
}
```

## 8. 版本历史

| 版本 | 更新日期 | 更新内容 | 作者 |
|------|----------|----------|------|
| 1.8.202 | 2026-11-04 | 由 Flutter/Dart 错误规范重写为纯 Rust（Result/thiserror/Option/5 级日志/脱敏） | Sut |
| 1.8.189 | 2026-10-21 | 旧版：Flutter 错误处理规范（已作废） | Sut |
