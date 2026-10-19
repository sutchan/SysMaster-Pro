//! crates/sm-core/src/models/maintenance.rs v1.8.182
//!
//! 维护动作结果数据契约。从 `models.rs` 拆分（v1.8.182）。

use serde::{Deserialize, Serialize};

/// 内存整理结果（M-09 `trim_memory`，对齐 `MaintenanceResult` 内存分支口径）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct TrimResult {
    pub trimmed_count: i64,
    pub failed_count: i64,
    /// 释放的工作集（MB），成功进程回收前后差值之和。
    pub freed_mb: f64,
    pub message: String,
}

/// 维护动作结果（M-14 `run_maintenance`，对齐 Dart `MaintenanceResult` 纯逻辑口径）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct MaintenanceResult {
    pub action: String,
    pub ok: bool,
    pub detail: String,
    /// 累计释放量（内存 GB / 磁盘 GB 分别计数，与 Dart 同口径）。
    #[serde(rename = "freedRamGB")]
    pub freed_ram_gb: f64,
    #[serde(rename = "freedDiskGB")]
    pub freed_disk_gb: f64,
}
