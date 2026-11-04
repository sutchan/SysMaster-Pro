//! crates/sm-sys/src/cleanup/trim.rs v1.8.201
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

    let procs = list_processes();
    // ⚠️ v1.8.201 修复（S-6）：枚举自身失败时 `items` 为空，旧实现会返回
    // `Ok(TrimResult{0,0,0,"ok"})`，把「枚举失败」伪装成「整理 0 个且成功」（fail-open）。
    // 现如实向上返回 Err，由调用方（MaintenanceExecutor / UI）据实呈现失败。
    if !procs.ok {
        return Err("进程枚举失败，内存整理未执行".into());
    }
    let mut trimmed = 0i64;
    let mut failed = 0i64;
    let mut freed = 0.0;
    for p in procs.items {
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
