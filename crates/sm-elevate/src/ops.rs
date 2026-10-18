//! crates/sm-elevate/src/ops.rs v1.8.179
//!
//! 五类白名单提权操作（对齐 Dart `elevated_channel.dart` + Windows C++ elevated_helper）。
//! 从原 `lib.rs` 拆分（v1.8.179，单一职责：op 枚举与解析）。

use serde::{Deserialize, Serialize};

/// 五类白名单提权操作（对齐 Dart `elevated_channel.dart` + Windows C++ elevated_helper）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum WhitelistedOp {
    /// 垃圾清理（回收站软删）。
    CleanJunk,
    /// 内存整理（EmptyWorkingSet）。
    TrimMemory,
    /// 禁用/启用启动项。
    DisableStartupItem,
    /// 删除白名单内文件。
    DeleteFile,
    /// 设置服务启动类型（0=禁用 / 1=自动）。
    SetServiceStart,
}

impl WhitelistedOp {
    pub fn as_str(&self) -> &'static str {
        match self {
            WhitelistedOp::CleanJunk => "clean_junk",
            WhitelistedOp::TrimMemory => "trim_memory",
            WhitelistedOp::DisableStartupItem => "disable_startup_item",
            WhitelistedOp::DeleteFile => "delete_file",
            WhitelistedOp::SetServiceStart => "set_service_start",
        }
    }

    pub fn parse(s: &str) -> Option<Self> {
        match s {
            "clean_junk" => Some(WhitelistedOp::CleanJunk),
            "trim_memory" => Some(WhitelistedOp::TrimMemory),
            "disable_startup_item" => Some(WhitelistedOp::DisableStartupItem),
            "delete_file" => Some(WhitelistedOp::DeleteFile),
            "set_service_start" => Some(WhitelistedOp::SetServiceStart),
            _ => None,
        }
    }
}
