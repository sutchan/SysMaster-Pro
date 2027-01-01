//! crates/sm-sys/src/lib.rs v1.8.172
//!
//! SysMaster-Pro **系统交互层**：windows-rs 原生采集与写操作（`native` feature 门控）。
//! （指标 / 进程 / 连接 / 硬件 / ping / 内存整理 / 自启项 / 大文件 / 回收站清理 /
//! 维护探针等域；公开 API 经 `lib.rs` 的 `pub use` 再导出（13 个门面入口）。
//!
//! 安全契约（迁移不得回退，见 spec §8 与 tasks §0.2 原则 5）：
//! - 回收站软删等含外部输入路径的调用**禁止字符串拼接命令行**，消除 PowerShell 注入面。
//! - 若某路径无法原生化而必须走 PowerShell，参数须经 base64 通道传入（对齐 Dart 侧
//!   `junkCleanScript(payloadB64)` 修复）。
//! - 指标缺测必须返回 `None`（缺键 ≠ 零），禁止以 0 或占位值兜底。
//!
//! 阶段归属：骨架由 M-01 建立；解析层（connections）由第 12 轮落地；
//! 原生实采（M-06~M-14）由第 13 轮经 `native` feature 接入 windows-rs。

/// crate 名占位常量（M-01 骨架锚点）。
pub const CRATE_NAME: &str = "sm-sys";

pub mod cleanup;
pub mod connections;
pub mod connections_native;
pub mod hardware;
pub mod large_file;
pub mod maintenance_probe;
pub mod metrics;
pub mod process;
pub mod service;
pub mod startup;

pub use cleanup::{clean_junk, trim_memory};
pub use connections::parse_connections_output;
pub use connections_native::list_connections;
pub use hardware::collect_hardware;
pub use large_file::list_large_files;
pub use metrics::{collect_metrics, probe_network_latency};
pub use process::{end_process, list_processes, query_process_name};
pub use service::set_start as set_service_start;
pub use startup::{list_startup_items, toggle_startup_item};
