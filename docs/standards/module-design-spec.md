# 模块详细设计规范（纯 Rust 工作区）

**文档版本**: 1.8.222
**更新日期**: 2026-11-09
**作者**: Sut
**对应应用版本**: 1.8.222

> **当前主线：纯 Rust（`crates/` 工作区）**。本文取代 v1.8.x（Flutter/Dart）时代的模块设计记录。旧版中 `lib/modules/*.dart` 路径与 Dart 类（如 `MemoryCleanupService`）已作废，仅供历史回溯；**模块设计原则（单一职责、不可变模型、明确依赖、测试契约）仍然有效**，实现锚点迁移到 `crates/` 真实模块。

## 1. 模块设计原则（不变）

- **单一职责**：每个模块只负责一个功能域
- **高内聚低耦合**：模块内部紧密相关，依赖方向清晰（见 `architecture-spec.md` §3）
- **可测试性**：模块便于 `#[cfg(test)]` 单测与 `tests/` 集成测试
- **可扩展性**：接口稳定，新增功能不破坏既有契约
- **缺测诚实**：指标缺测返回 `None`，不伪造占位值（见 `sm-sys/src/lib.rs` 安全契约）

## 2. 模块 → Rust 实现映射

> 下列为当前 Rust 主线真实归属；新增模块按此范式在对应 crate 下建 `<domain>.rs` 或 `<domain>/` 子目录。

| 功能模块 | Rust 实现锚点 | 归属 crate | 核心 API（真实签名，以源码 doc-comment 为契约） |
|----------|--------------|-----------|----------|
| 系统概览 / 指标 | `sm-sys/src/metrics.rs` | sm-sys | `collect_metrics() -> Result<SystemMetric, String>`（native 未开启或采集失败返回 `Err`，非 `None`） |
| 内存清理 | `sm-sys/src/cleanup/trim.rs` | sm-sys | `trim_memory() -> Result<TrimResult, String>`（枚举失败 fail-closed 返回 `Err`） |
| C 盘 / 系统清理 | `sm-sys/src/cleanup/junk.rs` | sm-sys | `clean_junk() -> Result<CleanResult, String>`（软删除入回收站） |
| 启动项管理 | `sm-sys/src/startup/`（7 文件：registry / registry_write / reg_io / run_hive / folder / scheduled / service） | sm-sys | `list_startup_items() -> CollectList<StartupItem>` / `toggle_startup_item(id, enabled) -> StartupToggleResult`（三态 + 写回；id 拒绝路径穿越片段） |
| 进程管理（已落地，专家版） | `sm-sys/src/process.rs` | sm-sys | `list_processes() -> CollectList<ProcessInfo>` / `query_process_name(pid)` / `end_process(...)`（PID + `expected_name` 身份复核） |
| 网络连接 / 网络监控（已落地，专家版） | `sm-sys/src/connections.rs` + `connections_native.rs` + `metrics/ping.rs` | sm-sys | `list_connections() -> CollectList<NetworkConnection>` / `parse_connections_output()` / `probe_network_latency(target) -> LatencyResult`（内部 `validate_ping_target` 目标语义校验，fail-closed，拒绝 shell 元字符/路径分隔符） |
| 大文件 / 磁盘分析 | `sm-sys/src/large_file.rs` | sm-sys | `list_large_files(progress: Option<&dyn Fn(usize)>) -> CollectList<LargeFileItem>`（progress 为进度回调） |
| 硬件 / 系统信息 | `sm-sys/src/hardware/` | sm-sys | `collect_hardware() -> Result<HardwareInfo, String>` |
| 日志查看（已落地，部分接入；日志文件读取未接） | `sm-core/src/maintenance/`（`LogManager` / `LogArchive`） | sm-core | 日志归档与读取 |
| 定时维护（已落地，部分接入；空闲触发调度未接） | `sm-core/src/maintenance/`（`MaintenanceExecutor` / `IdleTrigger`） | sm-core | `MaintenanceResult run_maintenance(...)`（`RunningGuard` 防 panic 锁死） |
| 系统优化 | `sm-ui/src/optimize.rs`（指标快照 + 快捷动作入口） | sm-ui | 聚合展示 + 触发清理/整理 |
| 提权代理 | `sm-elevate/src/`（token / ops / validate） | sm-elevate | 一次性 token（CSPRNG）+ 参数校验 + 5 类白名单 op；主程序侧 `asInvoker` 最小权限 |
| 数据契约 / 状态 | `sm-core/src/models/` + `window_state.rs` | sm-core | `SystemMetric` / `StartupItem` / `PrefsStore`(`UiPrefs`) |

### 2.1 业务编排门面 API（`sm-app/src/collection.rs`，共 13 个 pub fn）

> 宿主（`sm-ui`）统一经 `sm_app::collection::*` 调用，返回值均为 `PlatformCall<T>`；状态枚举为 `Ok` / `Fallback` / `Failed`，构造器为 `ok()` / `fallback()` / `failed()` / `neutral()`（见 `sm-app/src/ipc.rs`；`neutral()` 表示未执行的中性态，不是第四种状态）。下表为真实签名快照（以源码为准）：

| 门面函数 | 返回 `PlatformCall<T>` 的载荷 |
|----------|------------------------------|
| `collect_metrics()` | `SystemMetric` |
| `list_processes()` | `CollectList<ProcessInfo>` |
| `query_process_name(pid: i64)` | `ProcessNameQuery` |
| `end_process(...)` | 终止结果（含二次确认载荷） |
| `list_connections()` | `CollectList<NetworkConnection>` |
| `list_startup_items()` | `CollectList<StartupItem>` |
| `toggle_startup_item(id: String, enabled: bool)` | `StartupToggleResult` |
| `clean_junk()` | `CleanResult` |
| `trim_memory()` | `TrimResult` |
| `list_large_files(...)` | `CollectList<LargeFileItem>` |
| `probe_network_latency(target: String)` | `LatencyResult` |
| `collect_hardware()` | `HardwareInfo` |
| `run_maintenance(action: String)` | `MaintenanceResult` |

## 3. 模块设计契约

### 3.1 数据模型
- 领域模型定义在 `sm-core/src/models/`，`serde` 序列化；不可变 `struct`。
- 缺测字段用 `Option<T>`；整体采集失败返回 `Result<T, String>` 的 `Err`（非 `0` 占位、非 `None`）；`sm-app` 门面再包一层 `PlatformCall<T>`（`Failed` / `Fallback`）。全仓无自定义错误枚举。

### 3.2 依赖声明
- crate 间依赖在 `Cargo.toml` 显式声明；下层不反向依赖上层。
- 跨 crate 公开 API 经 crate `lib.rs` 的 `pub use` 再导出。

### 3.3 错误处理与测试
- 模块返回 `Result<T, String>`（当前主线错误载荷为 `String`；如引入 `thiserror` 须先在根 `CONTRIBUTING.md` 修订错误处理规范）；安全敏感入口先做 PID / 路径 / 枚举校验。
- 每个核心模块必须有 `#[cfg(test)]` 单测；覆盖成功 / 错误 / 边界 / 缺测（`None`）路径。
- 模拟 / 隔离：原生 API 用 `#[cfg(feature = "native")]` 或 `Option` 返回隔离，便于无 SDK 环境测试。

### 3.4 模块示例（内存清理，真实签名）
```rust
// sm-sys/src/cleanup/trim.rs
/// 释放可回收内存；失败/不可用返回 Err，绝不伪造成功
/// （进程枚举失败 fail-closed 返回 Err；成功返回 TrimResult{trimmed_count, failed_count, freed_mb, message}）。
pub fn trim_memory_native() -> Result<TrimResult, String> {
    // windows-rs / PowerShell 离散参数调用（禁 shell 拼接）
    // ...
}
```
> 注：示例中的 `ReclaimResult` / `CleanupError` 为早期虚构类型名，实际契约是 `TrimResult` + `Result<_, String>`；错误处理规范见 `error-handling.md`（当前主线用 `String` 错误载荷，未引入 `thiserror`）。

## 4. 模块开发规范

- 每个模块含中文文档注释，说明职责与安全约束
- 提供完整、稳定的 API；破坏性变更须经评审并升版本
- 覆盖率目标态：核心功能 ≥ 80%（**当前无覆盖率门禁**，落地任务见 `tasks.md` PR-13），且须覆盖异常与缺测路径
- 单文件 > 200 行按职责拆分为子模块 / 子目录

## 5. 演进规划

- 短期：补齐 P2 四屏的未接入能力（日志文件读取 / 空闲触发调度）与屏级单测 / GUI 冒烟；`sm-ui` 的 CI 独立编译门禁已落地（见 `docs/tasks.md` §B PR-12）
- 中期：补全核心模块单测至覆盖率门禁（M2/M3）
- 长期：视产品需求评估跨平台 / 插件机制（当前仍仅 Windows）

## 6. 版本历史

| 版本 | 更新日期 | 更新内容 | 作者 |
|------|----------|----------|------|
| 1.8.202 | 2026-11-04 | 由 Flutter/Dart 模块设计重写为纯 Rust 映射（crates 真实锚点 + 设计契约） | Sut |
| 1.8.189 | 2026-10-21 | 旧版：Flutter 模块设计（已作废，仅留设计原则） | Sut |
