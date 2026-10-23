//! crates/sm-sys/src/cleanup/trim.rs v1.8.197
//!
//! 内存整理原生实现：对前列进程回收工作集（EmptyWorkingSet），保护系统进程。

#[cfg(feature = "native")]
use sm_core::models::TrimResult;

#[cfg(feature = "native")]
pub fn trim_memory_native() -> Result<TrimResult, String> {
    use crate::process::list_processes;
    use windows::Win32::Foundation::CloseHandle;
    use windows::Win32::System::ProcessStatus::EmptyWorkingSet;
    use windows::Win32::System::Threading::{
        OpenProcess, PROCESS_QUERY_INFORMATION, PROCESS_SET_QUOTA,
    };

    let procs = list_processes().items;
    let mut trimmed = 0i64;
    let mut failed = 0i64;
    let mut freed = 0.0;
    for p in procs {
        if p.is_system || p.pid <= 4 {
            continue; // 保护系统进程，绝不回收其工作集
        }
        let handle = match unsafe {
            OpenProcess(
                PROCESS_QUERY_INFORMATION | PROCESS_SET_QUOTA,
                false,
                p.pid as u32,
            )
        } {
            Ok(h) => h,
            Err(_) => {
                failed += 1;
                continue;
            }
        };
        let before = p.working_set_mb.unwrap_or(0.0);
        let ok = unsafe { EmptyWorkingSet(handle) }.is_ok();
        unsafe {
            let _ = CloseHandle(handle);
        };
        if ok {
            trimmed += 1;
            freed += before;
        } else {
            failed += 1;
        }
    }
    Ok(TrimResult {
        trimmed_count: trimmed,
        failed_count: failed,
        freed_mb: freed,
        message: format!("已整理 {trimmed} 个进程工作集（失败 {failed}）"),
    })
}
