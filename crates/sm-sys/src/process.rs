//! crates/sm-sys/src/process.rs v1.8.182
//!
//! M-07 · 进程枚举与 PID→名称实时复核（对齐 `lib/services/process_service.dart`）。
//!
//! 采集：ToolHelp 快照取 pid/名称，OpenProcess + GetProcessMemoryInfo 取工作集（MB）。
//! 进程级 CPU 暂不逐进程采样（总体 CPU 见 M-06 collect_metrics），缺测为 `None`。
//! 单进程 OpenProcess 失败（如受保护进程）仅使该进程工作集为 `None`，不中断整表。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `CollectList::unavailable`。
//!
//! v1.8.182：本机工具链就绪，首次真正编译并修正 windows-rs 0.62 API（该 native 代码
//! 此前从未编译）：`BOOL` 位于 `windows::core`（非 `Win32::Foundation`）；枚举用
//! `PROCESSENTRY32W`（宽字符，szExeFile 为 [u16;260]）；`Process32FirstW/NextW` 与
//! `GetProcessMemoryInfo` 返回 `Result<()>`（用 `.is_ok()`，非老版 `.as_bool()`）；
//! 并修复 `query_process_name` 误将 `Vec<ProcessInfo>` 当 `(pid,name)` 元组解构的 bug。

use sm_core::list_result::CollectList;
use sm_core::models::{ProcessInfo, ProcessNameQuery, ProcessTerminateResult};

#[cfg(feature = "native")]
use windows::Win32::Foundation::{CloseHandle, HANDLE};
#[cfg(feature = "native")]
use windows::Win32::System::Diagnostics::ToolHelp::{
    CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W, TH32CS_SNAPPROCESS,
};
#[cfg(feature = "native")]
use windows::Win32::System::ProcessStatus::{GetProcessMemoryInfo, PROCESS_MEMORY_COUNTERS};
#[cfg(feature = "native")]
use windows::Win32::System::Threading::{OpenProcess, PROCESS_QUERY_INFORMATION, PROCESS_VM_READ};

/// 系统/受保护进程白名单（结束操作须保护，对齐 Dart `PROTECTED_PROCESS_NAMES`）。
#[cfg(feature = "native")]
const PROTECTED: &[&str] = &[
    "System",
    "Registry",
    "Idle",
    "smss.exe",
    "csrss.exe",
    "wininit.exe",
    "winlogon.exe",
    "services.exe",
    "lsass.exe",
    "svchost.exe",
    "dwm.exe",
    "ctfmon.exe",
    "fontdrvhost.exe",
    "explorer.exe",
    "SystemSettings.exe",
    "systray.exe",
    "audiodg.exe",
    "spoolsv.exe",
    "MsMpEng.exe",
    "sm-app.exe",
    "sysmaster_pro.exe",
    "conhost.exe",
    "taskhostw.exe",
];

/// 枚举进程列表。
pub fn list_processes() -> CollectList<ProcessInfo> {
    #[cfg(feature = "native")]
    {
        match enum_processes_native() {
            Ok(items) => {
                let n = items.len();
                CollectList::ok(items, format!("本机真实进程：共 {n} 条"))
            }
            Err(e) => CollectList::unavailable(format!("进程枚举失败：{e}")),
        }
    }
    #[cfg(not(feature = "native"))]
    {
        CollectList::unavailable("native 进程采集未启用（feature=native 未开启）")
    }
}

/// PID → 进程名实时复核（command 调用，避免列表快照过期）。
pub fn query_process_name(pid: i64) -> ProcessNameQuery {
    let pid = pid.max(0) as u32;
    #[cfg(feature = "native")]
    {
        match enum_processes_native() {
            Ok(items) => match items.into_iter().find(|p| p.pid == pid as i64) {
                Some(p) => ProcessNameQuery {
                    pid: p.pid,
                    name: p.name,
                },
                None => ProcessNameQuery {
                    pid: pid as i64,
                    name: String::new(),
                },
            },
            Err(_) => ProcessNameQuery {
                pid: pid as i64,
                name: String::new(),
            },
        }
    }
    #[cfg(not(feature = "native"))]
    {
        let _ = pid;
        ProcessNameQuery {
            pid: pid as i64,
            name: String::new(),
        }
    }
}

/// 结束指定进程（M-07）。native：先按白名单/系统进程拒绝受保护目标，再 OpenProcess+TerminateProcess；
/// 非 native：返回 `Err`（由 sm-app 门面转 failed）。受保护/非法 PID 以 `Ok{ok:false}` 如实回报，不谎报成功。
pub fn end_process(pid: i64) -> Result<ProcessTerminateResult, String> {
    #[cfg(feature = "native")]
    {
        end_process_native(pid)
    }
    #[cfg(not(feature = "native"))]
    {
        let _ = pid;
        Err("native 结束进程未启用（feature=native 未开启）".into())
    }
}

/// 受保护进程判定：系统进程（pid ≤ 4）或命中 `PROTECTED` 白名单（防御性纵深，防误杀，T-21 红线）。
#[cfg(feature = "native")]
fn is_protected_pid(pid: u32) -> bool {
    if pid <= 4 {
        return true;
    }
    if let Ok(items) = enum_processes_native() {
        if let Some(p) = items.into_iter().find(|p| p.pid == pid as i64) {
            return PROTECTED.iter().any(|n| p.name.eq_ignore_ascii_case(n));
        }
    }
    false
}

#[cfg(feature = "native")]
fn end_process_native(pid: i64) -> Result<ProcessTerminateResult, String> {
    use windows::Win32::System::Threading::{TerminateProcess, PROCESS_TERMINATE};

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

#[cfg(all(test, feature = "native"))]
mod end_process_tests {
    use super::*;

    #[test]
    fn rejects_invalid_and_protected_pid_without_terminating() {
        // 非法/受保护 PID 必须在 OpenProcess 之前即被拒，绝不触达终止调用（安全）。
        let invalid = end_process(0).expect("非法 PID 应返回 Ok{ok:false}");
        assert!(!invalid.ok);
        assert!(invalid.message.contains("非法"));

        let protected = end_process(4).expect("受保护 PID 应返回 Ok{ok:false}");
        assert!(!protected.ok);
        assert!(protected.message.contains("受保护"));
    }
}

#[cfg(feature = "native")]
fn enum_processes_native() -> Result<Vec<ProcessInfo>, String> {
    let snap = unsafe { CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0) }
        .map_err(|e| format!("CreateToolhelp32Snapshot: {e}"))?;
    let snap = ScopeClose(snap);

    let mut pe = PROCESSENTRY32W {
        dwSize: std::mem::size_of::<PROCESSENTRY32W>() as u32,
        ..Default::default()
    };
    if !unsafe { Process32FirstW(snap.0, &mut pe) }.is_ok() {
        return Err("Process32FirstW 失败".into());
    }

    let mut out: Vec<ProcessInfo> = Vec::new();
    loop {
        let end = pe
            .szExeFile
            .iter()
            .position(|&c| c == 0)
            .unwrap_or(pe.szExeFile.len());
        let name = String::from_utf16_lossy(&pe.szExeFile[..end]);
        let pid = pe.th32ProcessID as i64;
        let working_set = working_set_mb(pe.th32ProcessID);
        let is_system = PROTECTED.iter().any(|p| name.eq_ignore_ascii_case(p)) || pid <= 4;
        out.push(ProcessInfo {
            pid,
            name,
            cpu_percent: None,
            working_set_mb: working_set,
            is_system,
        });
        if !unsafe { Process32NextW(snap.0, &mut pe) }.is_ok() {
            break;
        }
    }
    Ok(out)
}

#[cfg(feature = "native")]
fn working_set_mb(pid: u32) -> Option<f64> {
    if pid == 0 || pid == 4 {
        return None;
    }
    let handle =
        unsafe { OpenProcess(PROCESS_QUERY_INFORMATION | PROCESS_VM_READ, false, pid) }.ok()?;
    let handle = ScopeClose(handle);
    let mut counters = PROCESS_MEMORY_COUNTERS {
        cb: std::mem::size_of::<PROCESS_MEMORY_COUNTERS>() as u32,
        ..Default::default()
    };
    if !unsafe { GetProcessMemoryInfo(handle.0, &mut counters, counters.cb) }.is_ok() {
        return None;
    }
    Some(counters.WorkingSetSize as f64 / (1024.0 * 1024.0))
}

/// RAII 句柄关闭（跨早退路径安全，避免句柄泄漏）。
#[cfg(feature = "native")]
struct ScopeClose(HANDLE);

#[cfg(feature = "native")]
impl Drop for ScopeClose {
    fn drop(&mut self) {
        unsafe {
            let _ = CloseHandle(self.0);
        }
    }
}
