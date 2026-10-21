//! crates/sm-sys/src/process/enumerate.rs v1.8.188
//!
//! 进程枚举 native 细节（v1.8.188 从 `process.rs` 按 200 行门禁拆出，公开 API 与行为不变）：
//! ToolHelp 快照遍历 + OpenProcess/GetProcessMemoryInfo 工作集 + RAII 句柄守卫。
//! 仅在 `feature = "native"` 下编译（由父模块 `#[cfg]` 门控）。

use windows::Win32::Foundation::{CloseHandle, HANDLE};
use windows::Win32::System::Diagnostics::ToolHelp::{
    CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W, TH32CS_SNAPPROCESS,
};
use windows::Win32::System::ProcessStatus::{GetProcessMemoryInfo, PROCESS_MEMORY_COUNTERS};
use windows::Win32::System::Threading::{OpenProcess, PROCESS_QUERY_INFORMATION, PROCESS_VM_READ};

use sm_core::models::ProcessInfo;

use super::PROTECTED;

/// ToolHelp 快照枚举全部进程（pid/名称/工作集/是否系统进程）。
pub(super) fn enum_processes_native() -> Result<Vec<ProcessInfo>, String> {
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

/// 单进程工作集（MB）；Idle/System 与 OpenProcess 失败均为 `None`（不中断整表）。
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
struct ScopeClose(HANDLE);

impl Drop for ScopeClose {
    fn drop(&mut self) {
        unsafe {
            let _ = CloseHandle(self.0);
        }
    }
}
