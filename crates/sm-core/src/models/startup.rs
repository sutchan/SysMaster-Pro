//! crates/sm-core/src/models/startup.rs v1.8.182
//!
//! 开机自启项数据契约。从 `models.rs` 拆分（v1.8.182）。

use serde::{Deserialize, Serialize};

/// 开机自启项（对齐 `lib/models/startup_item.dart`）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct StartupItem {
    pub id: String,
    pub name: String,
    pub publisher: String,
    pub path: String,
    /// 来源类型：注册表启动项 / Windows 服务 / 计划任务。
    #[serde(rename = "type")]
    pub item_type: String,
    /// 开机耗时影响等级：高 / 中 / 低。
    pub impact: String,
    pub boot_delay_seconds: f64,
    pub is_enabled: bool,
}

/// 启动项开关结果（M-08 `toggle_startup_item`）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct StartupToggleResult {
    pub id: String,
    pub enabled: bool,
    pub ok: bool,
    pub message: String,
}
