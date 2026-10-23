//! crates/sm-sys/src/cleanup.rs v1.8.197
//!
//! M-09 · 垃圾清理（回收站软删）+ 内存整理（EmptyWorkingSet）。
//!
//! 安全契约（对齐 Dart v1.8.164 修复）：仅白名单目录（系统/用户 Temp）走回收站软删，
//! **不触碰用户文档**；任何外部路径均经结构化 API（SHFileOperationW + FOF_ALLOWUNDO），
//! **禁止字符串拼接命令行**，消除命令注入面。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `Err`/`CollectList::unavailable`。
//! 未经本机编译，API 签名以 CI 为准（tasks.md §0.3）。

pub mod junk;
pub mod trim;

use sm_core::models::{CleanResult, TrimResult};

/// 垃圾清理（回收站软删），返回真实清理计数与体积。
pub fn clean_junk() -> Result<CleanResult, String> {
    #[cfg(feature = "native")]
    {
        junk::clean_junk_native()
    }
    #[cfg(not(feature = "native"))]
    {
        Err("native 清理未启用（feature=native 未开启）".into())
    }
}

/// 内存整理：对前列进程回收工作集（EmptyWorkingSet）。
pub fn trim_memory() -> Result<TrimResult, String> {
    #[cfg(feature = "native")]
    {
        trim::trim_memory_native()
    }
    #[cfg(not(feature = "native"))]
    {
        Err("native 内存整理未启用（feature=native 未开启）".into())
    }
}
