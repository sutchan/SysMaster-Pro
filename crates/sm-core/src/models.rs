//! crates/sm-core/src/models.rs v1.8.182
//!
//! M-06~M-14 数据契约：对齐 Dart 侧 `lib/models/*`，逐字段同名、可空语义一致。
//! IPC 序列化字段名与 Dart `toJson` / TS interface 一致（camelCase，GB/MB/GHz 保留大写）。
//!
//! 模块拆分（v1.8.182）：原单文件（331 行）按域拆分为子模块，公共类型经本文件
//! `pub use` 再导出，`sm_core::models::*` 对外路径保持不变（零破坏）：
//! - [`metric`]：系统指标快照（SystemMetric）
//! - [`network`]：连接表 / 应用流量 / 延迟（NetworkConnection / NetworkAppUsage / LatencyResult）
//! - [`process`]：进程（ProcessInfo / ProcessNameQuery）
//! - [`hardware`]：硬件透视 + S.M.A.R.T.（HardwareInfo / DiskInfo / DiskHealth / SmartInfo）
//! - [`startup`]：开机自启项（StartupItem / StartupToggleResult）
//! - [`maintenance`]：维护动作结果（TrimResult / MaintenanceResult）
//! - [`cleaner`]：清理域（LargeFileItem / CleanResult）
//!
//! 红线（rust-migration-plan §5 / §8）：
//! - `SystemMetric` 可空字段 `None` = 本次未测得，**绝不默认 0**（缺键 ≠ 零）；
//! - 采集类列表的三态「如实」语义见 [`crate::list_result::CollectList`]。

pub mod metric;
pub mod network;
pub mod process;
pub mod hardware;
pub mod startup;
pub mod maintenance;
pub mod cleaner;

// 再导出各域公共类型，保持 `sm_core::models::*` 历史路径不变（对外零破坏）。
pub use metric::*;
pub use network::*;
pub use process::*;
pub use hardware::*;
pub use startup::*;
pub use maintenance::*;
pub use cleaner::*;
