//! crates/sm-core/src/models/network.rs v1.8.182
//!
//! 网络数据契约（连接表 / 应用流量 / 延迟测速）。从 `models.rs` 拆分（v1.8.182）。

use serde::{Deserialize, Serialize};

/// 活动网络连接（对齐 `lib/models/network.dart` NetworkConnection）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct NetworkConnection {
    /// TCP / UDP。
    pub protocol: String,
    pub local_address: String,
    pub remote_address: String,
    /// ESTABLISHED / LISTENING / TIME_WAIT（已归一化，见 [`crate::net`]）。
    pub state: String,
    pub process_name: String,
    pub pid: i64,
}

/// 单个应用的历史流量与当前速率（对齐 NetworkAppUsage）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct NetworkAppUsage {
    pub app_name: String,
    pub icon: String,
    pub download_mb: f64,
    pub upload_mb: f64,
    pub current_speed_mbs: f64,
}

/// 网络延迟测速结果（M-06/M-10 `probe_network_latency`）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LatencyResult {
    pub target: String,
    pub ping_ms: Option<i64>,
    pub message: String,
}
