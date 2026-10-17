//! crates/sm-sys/src/maintenance_probe.rs v1.8.171
//!
//! M-14 接线：把本 crate 的原生清理 / 整理实现适配为 sm-core `MaintenanceProbe`，
//! 供 `MaintenanceExecutor` 以注入方式调用（执行器本身不触平台，便于单测）。
//!
//! 红线：失败如实转为「计数 0 + 失败信息」，由执行器判定 `ok=false`，绝不伪造释放量。

use sm_core::maintenance::MaintenanceProbe;
use sm_core::models::{CleanResult, TrimResult};

/// 原生维护探针：委托本 crate 的 `clean_junk` / `trim_memory`（native 门控）。
pub struct NativeMaintenanceProbe;

impl MaintenanceProbe for NativeMaintenanceProbe {
    fn trim_memory(&mut self) -> TrimResult {
        match crate::trim_memory() {
            Ok(t) => t,
            Err(e) => TrimResult {
                trimmed_count: 0,
                failed_count: 0,
                freed_mb: 0.0,
                message: e,
            },
        }
    }

    fn clean_junk(&mut self) -> CleanResult {
        match crate::clean_junk() {
            Ok(c) => c,
            Err(e) => CleanResult {
                file_count: 0,
                cleaned_bytes: 0,
                categories: vec![],
                message: e,
            },
        }
    }
}
