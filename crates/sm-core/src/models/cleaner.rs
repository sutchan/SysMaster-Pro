//! crates/sm-core/src/models/cleaner.rs v1.8.182
//!
//! 清理域数据契约（大文件 / 垃圾清理结果）。从 `models.rs` 拆分（v1.8.182）。

use serde::{Deserialize, Serialize};

/// 垃圾清理结果（M-09 `clean_junk`，回收站软删）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct CleanResult {
    pub file_count: i64,
    pub cleaned_bytes: u64,
    /// 实际清理的分类标签清单（白名单：系统 Temp / 浏览器缓存 / WinUpdate 下载）。
    pub categories: Vec<String>,
    pub message: String,
}

/// 大文件（>1GB）条目（对齐 `lib/models/cleaner.dart` LargeFileItem）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LargeFileItem {
    pub name: String,
    pub path: String,
    #[serde(rename = "sizeGB")]
    pub size_gb: f64,
    /// 分类标签：视频媒体 / 安装包 / 虚拟机镜像 / 数据库缓存 等。
    pub category: String,
    /// ISO-8601 时间串（Dart `DateTime` 的序列化形态）。
    pub last_modified: String,
    pub is_selected: bool,
}
