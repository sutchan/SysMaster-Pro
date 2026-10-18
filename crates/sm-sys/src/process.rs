//! crates/sm-sys/src/process.rs v1.8.170
//!
//! M-07 · 进程枚举与 PID→名称实时复核（对齐 `lib/services/process_service.dart`）。
//!
//! 采集：ToolHelp 快照取 pid/名称，OpenProcess + GetProcessMemoryInfo 取工作集（MB）。
//! 进程级 CPU 暂不逐进程采样（总体 CPU 见 M-06 collect_metrics），缺测为 `None`。
//! 单进程 OpenProcess 失败（如受保护进程）仅使该进程工作集为 `None`，不中断整表。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `CollectList::unavailable`。
//! 未经本机编译，API 签名以 CI 为准（tasks.md §0.3）。

use sm_core::list_result::CollectList;
use sm_core::models::{ProcessInfo, ProcessNameQuery};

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
            Ok(items) => CollectList::ok(items, format!("本机真实进程：共 {} 条", items.len())),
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
            Ok(items) => items
                .into_iter()
                .find(|(p, _)| *p == pid as i64)
                .map(|(_, n)| ProcessNameQuery {
                    pid: pid as i64,
                    name: n,
                })
                .unwrap_or(ProcessNameQuery {
                    pid: pid as i64,
                    name: String::new(),
                }),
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

#[cfg(feature = "native")]
fn enum_processes_native() -> Result<Vec<ProcessInfo>, String> {
    use windows::Win32::Foundation::{CloseHandle, BOOL, HANDLE};
    use windows::Win32::System::Diagnostics::ToolHelp::{
        CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32,
        TH32CS_SNAPPROCESS,
    };
    use windows::Win32::System::ProcessStatus::{GetProcessMemoryInfo, PROCESS_MEMORY_COUNTERS_EX};
    use windows::Win32::System::Threading::{
        OpenProcess, PROCESS_QUERY_INFORMATION, PROCESS_VM_READ,
    };

    let snap = unsafe { CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0) }
        .map_err(|e| format!("CreateToolhelp32Snapshot: {e}"))?;
    let snap = ScopeClose(snap);

    let mut pe = PROCESSENTRY32::default();
    pe.dwSize = std::mem::size_of::<PROCESSENTRY32>() as u32;
    if !unsafe { Process32FirstW(snap.0, &mut pe) }.as_bool() {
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
        if !unsafe { Process32NextW(snap.0, &mut pe) }.as_bool() {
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
    let handle = unsafe {
        OpenProcess(
            PROCESS_QUERY_INFORMATION | PROCESS_VM_READ,
            BOOL::from(false),
            pid,
        )
    }
    .ok()?;
    let handle = ScopeClose(handle);
    let mut counters = PROCESS_MEMORY_COUNTERS_EX::default();
    counters.dwLength = std::mem::size_of::<PROCESS_MEMORY_COUNTERS_EX>() as u32;
    if !unsafe { GetProcessMemoryInfo(handle.0, &mut counters as *mut _, counters.dwLength) }
        .as_bool()
    {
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
