# 模块详细设计规范（纯 Rust 工作区）

**文档版本**: 1.8.202
**更新日期**: 2026-11-04
**作者**: Sut
**对应应用版本**: 1.8.202

> **当前主线：纯 Rust（`crates/` 工作区）**。本文取代 v1.8.x（Flutter/Dart）时代的模块设计记录。旧版中 `lib/modules/*.dart` 路径与 Dart 类（如 `MemoryCleanupService`）已作废，仅供历史回溯；**模块设计原则（单一职责、不可变模型、明确依赖、测试契约）仍然有效**，实现锚点迁移到 `crates/` 真实模块。

## 1. 模块设计原则（不变）

- **单一职责**：每个模块只负责一个功能域
- **高内聚低耦合**：模块内部紧密相关，依赖方向清晰（见 `architecture-spec.md` §3）
- **可测试性**：模块便于 `#[cfg(test)]` 单测与 `tests/` 集成测试
- **可扩展性**：接口稳定，新增功能不破坏既有契约
- **缺测诚实**：指标缺测返回 `None`，不伪造占位值（见 `sm-sys/src/lib.rs` 安全契约）

## 2. 模块 → Rust 实现映射

> 下列为当前 Rust 主线真实归属；新增模块按此范式在对应 crate 下建 `<domain>.rs` 或 `<domain>/` 子目录。

| 功能模块 | Rust 实现锚点 | 归属 crate | 核心 API |
|----------|--------------|-----------|----------|
| 系统概览 / 指标 | `sm-sys/src/metrics.rs` | sm-sys | `collect_metrics()` → `Option<SystemMetric>` |
| 内存清理 | `sm-sys/src/cleanup.rs`（拆 `cleanup/junk.rs` + `trim.rs`） | sm-sys | `trim_memory()` |
| C 盘 / 系统清理 | `sm-sys/src/cleanup.rs` | sm-sys | `clean_junk()`（软删除入回收站） |
| 启动项管理 | `sm-sys/src/startup.rs` | sm-sys | `list_startup_items()` / `toggle_startup_item()`（三态 + 写回） |
| 进程管理（规划 P2） | `sm-sys/src/process.rs` | sm-sys | `list_processes()` / `end_process()`（PID 校验） |
| 网络连接 / 网络监控（规划 P2） | `sm-sys/src/connections.rs` + `connections_native.rs` | sm-sys | `list_connections()` / `parse_connections_output()` |
| 大文件 / 磁盘分析 | `sm-sys/src/large_file.rs` | sm-sys | `list_large_files()` |
| 硬件 / 系统信息 | `sm-sys/src/hardware/` | sm-sys | `collect_hardware()` |
| 日志查看（规划 P2） | `sm-core/src/maintenance.rs`（`LogManager` / `LogArchive`） | sm-core | 日志归档与读取 |
| 定时维护（规划 P2） | `sm-core/src/maintenance.rs`（`MaintenanceExecutor` / `IdleTrigger`） | sm-core | 维护编排 |
| 系统优化 | `sm-ui/src/optimize.rs`（指标快照 + 快捷动作入口） | sm-ui | 聚合展示 + 触发清理/整理 |
| 提权代理 | `sm-elevate/src/token.rs` | sm-elevate | 一次性 token（CSPRNG）+ 参数校验 + 白名单 op |
| 业务编排 / IPC 门面 | `sm-app/src/`（`collection`） | sm-app | 用例组装、提权通道 |
| 数据契约 / 状态 | `sm-core/src/models/` + `window_state.rs` | sm-core | `SystemMetric` / `StartupItem` / `AppState` |

## 3. 模块设计契约

### 3.1 数据模型
- 领域模型定义在 `sm-core/src/models/`，`serde` 序列化；不可变 `struct`。
- 缺测字段用 `Option<T>`；整体缺测返回 `Option<T>` 或 `Result<T, Unavailable>`（非 `0` 占位）。

### 3.2 依赖声明
- crate 间依赖在 `Cargo.toml` 显式声明；下层不反向依赖上层。
- 跨 crate 公开 API 经 crate `lib.rs` 的 `pub use` 再导出。

### 3.3 错误处理与测试
- 模块返回 `Result<T,E>`（`thiserror` 派生）；安全敏感入口先做 PID / 路径 / 枚举校验。
- 每个核心模块必须有 `#[cfg(test)]` 单测；覆盖成功 / 错误 / 边界 / 缺测（`None`）路径。
- 模拟 / 隔离：原生 API 用 `#[cfg(feature = "native")]` 或 `Option` 返回隔离，便于无 SDK 环境测试。

### 3.4 模块示例（内存清理，Rust）
```rust
// sm-sys/src/cleanup/trim.rs
/// 释放可回收内存；失败/不可用返回 Err，绝不伪造成功。
pub fn trim_memory() -> Result<ReclaimResult, CleanupError> {
    // windows-rs / PowerShell 离散参数调用（禁 shell 拼接）
    // ...
}
```

## 4. 模块开发规范

- 每个模块含中文文档注释，说明职责与安全约束
- 提供完整、稳定的 API；破坏性变更须经评审并升版本
- 核心功能覆盖率 ≥ 80%，含异常与缺测路径
- 单文件 > 200 行按职责拆分为子模块 / 子目录

## 5. 演进规划

- 短期：完善 P2 四屏（进程 / 网络连接 / 日志 / 定时维护）的 Rust 模块落地
- 中期：补全核心模块单测至覆盖率门禁（M2/M3）
- 长期：视产品需求评估跨平台 / 插件机制（当前仍仅 Windows）

## 6. 版本历史

| 版本 | 更新日期 | 更新内容 | 作者 |
|------|----------|----------|------|
| 1.8.202 | 2026-11-04 | 由 Flutter/Dart 模块设计重写为纯 Rust 映射（crates 真实锚点 + 设计契约） | Sut |
| 1.8.189 | 2026-10-21 | 旧版：Flutter 模块设计（已作废，仅留设计原则） | Sut |
