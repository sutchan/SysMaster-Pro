//! crates/sm-sys/src/process/terminate.rs v1.8.188
//!
//! 结束进程 native 细节（v1.8.188 从 `process.rs` 按 200 行门禁拆出，行为不变）：
//! 受保护/非法目标在触达终止调用前即拒绝，再 OpenProcess + TerminateProcess。
//! 仅在 `feature = "native"` 下编译（由父模块 `#[cfg]` 门控）。

use windows::Win32::Foundation::CloseHandle;
use windows::Win32::System::Threading::{OpenProcess, TerminateProcess, PROCESS_TERMINATE};

use sm_core::models::ProcessTerminateResult;

use super::is_protected_pid;

/// native 结束进程：非法/受保护 PID 以 `Ok{ok:false}` 如实回报，绝不触达终止调用。
pub(super) fn end_process_native(pid: i64) -> Result<ProcessTerminateResult, String> {
    if pid <= 0 {
        return Ok(ProcessTerminateResult {
            pid,
            ok: false,
            message: format!("非法 PID：{pid}"),
        });
    }
    // 受保护进程在触达终止调用前即拒绝（绝不 OpenProcess/TerminateProcess）。
    if is_protected_pid(pid as u32) {
        return Ok(ProcessTerminateResult {
            pid,
            ok: false,
            message: format!("PID {pid} 为受保护进程，已拒绝终止"),
        });
    }
    let handle = unsafe { OpenProcess(PROCESS_TERMINATE, false, pid as u32) }
        .map_err(|e| format!("OpenProcess 失败（PID {pid}，可能权限不足）：{e}"))?;
    let r = unsafe { TerminateProcess(handle, 1) };
    unsafe {
        let _ = CloseHandle(handle);
    }
    match r {
        Ok(()) => Ok(ProcessTerminateResult {
            pid,
            ok: true,
            message: format!("已结束 PID {pid}"),
        }),
        Err(e) => Ok(ProcessTerminateResult {
            pid,
            ok: false,
            message: format!("终止 PID {pid} 失败：{e}"),
        }),
    }
}

#[cfg(test)]
mod end_process_tests {
    #[test]
    fn rejects_invalid_and_protected_pid_without_terminating() {
        // 非法/受保护 PID 必须在 OpenProcess 之前即被拒，绝不触达终止调用（安全）。
        let invalid = super::super::end_process(0).expect("非法 PID 应返回 Ok{ok:false}");
        assert!(!invalid.ok);
        assert!(invalid.message.contains("非法"));

        let protected = super::super::end_process(4).expect("受保护 PID 应返回 Ok{ok:false}");
        assert!(!protected.ok);
        assert!(protected.message.contains("受保护"));
    }
}
