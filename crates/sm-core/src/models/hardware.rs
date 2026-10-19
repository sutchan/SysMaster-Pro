//! crates/sm-core/src/models/hardware.rs v1.8.182
//!
//! 硬件透视 + S.M.A.R.T. 数据契约。从 `models.rs` 拆分（v1.8.182）。

use serde::{Deserialize, Serialize};

/// 硬件透视 + S.M.A.R.T.（对齐 `lib/models/hardware.dart`）。
///
/// S.M.A.R.T. 温度/健康当前无可靠跨厂商原生来源，恒为 `None`（未接入），
/// 由 [`crate::models::HardwareInfo::smart`] 承载，缺测不得伪装。
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct HardwareInfo {
    pub cpu_name: String,
    pub cpu_physical_cores: u32,
    pub cpu_logical_cores: u32,
    #[serde(rename = "ramTotalGB")]
    pub ram_total_gb: f64,
    pub gpu_name: String,
    pub motherboard: String,
    pub disks: Vec<DiskInfo>,
    pub smart: Option<SmartInfo>,
}

/// 单块磁盘的容量与（若可测）S.M.A.R.T. 概要。
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct DiskInfo {
    pub model: String,
    pub mount: String,
    #[serde(rename = "totalGB")]
    pub total_gb: f64,
    #[serde(rename = "usedGB")]
    pub used_gb: f64,
    pub health: Option<DiskHealth>,
}

/// 磁盘健康（S.M.A.R.T. 派生，未接入为 `None`）。
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct DiskHealth {
    pub life_left_percent: Option<f64>,
    pub temperature_c: Option<f64>,
    pub status: String,
}

/// 整机 S.M.A.R.T. 汇总（NVMe/SSD 寿命与健康），未接入为 `None`。
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SmartInfo {
    pub nvme_health_percent: Option<f64>,
    pub temperature_c: Option<f64>,
    pub status: String,
}
