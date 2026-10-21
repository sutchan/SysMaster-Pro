//! crates/sm-core/src/models/process.rs v1.8.182
//!
//! 进程数据契约。从 `models.rs` 拆分（v1.8.182）。

use serde::{Deserialize, Serialize};

/// 进程条目（对齐 `lib/models/process.dart` ProcessInfo）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ProcessInfo {
    pub pid: i64,
    pub name: String,
    /// 实时 CPU 占用百分比（M-07 采两轮差值，未测得为 `None`）。
    #[serde(default)]
    pub cpu_percent: Option<f64>,
    /// 工作集（MB），未测得为 `None`（缺键 ≠ 零）。
    #[serde(default)]
    pub working_set_mb: Option<f64>,
    /// 是否系统/受保护进程（结束操作需白名单保护）。
    #[serde(default)]
    pub is_system: bool,
}

/// PID → 进程名实时复核结果（M-07 `query_process_name`）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ProcessNameQuery {
    pub pid: i64,
    pub name: String,
}

/// 结束进程结果（M-07 `end_process`）。受保护/非法 PID 以 `ok:false` 如实回报，不谎报成功。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ProcessTerminateResult {
    pub pid: i64,
    pub ok: bool,
    pub message: String,
}
