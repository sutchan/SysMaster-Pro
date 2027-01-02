//! crates/sm-sys/src/process.rs v1.8.193
//!
//! M-07 · 进程枚举与 PID→名称实时复核（对齐 `lib/services/process_service.dart`）。
//!
//! 编排根：公开 API（枚举 / 名称复核 / 结束进程）+ 受保护进程判定；native 采集细节拆至
//! `process/enumerate.rs`（ToolHelp 快照 + 工作集 + RAII 句柄），结束逻辑拆至
//! `process/terminate.rs`（v1.8.188 按 200 行门禁拆分，公开 API 与行为不变）。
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
mod enumerate;
#[cfg(feature = "native")]
mod terminate;

#[cfg(feature = "native")]
use enumerate::enum_processes_native;
#[cfg(feature = "native")]
use terminate::end_process_native;

/// 系统/受保护进程白名单（结束操作须保护，对齐 Dart `PROTECTED_PROCESS_NAMES`）。
#[cfg(feature = "native")]
pub(super) const PROTECTED: &[&str] = &[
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
    "sm-ui.exe",
    "sysmaster-tauri.exe",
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
    // `i64 as u32` 是低位截断：2^32+N 会静默命中 PID N，令复核与终止都
    // 作用于错误进程。越界一律返回空名（下游按 fail-closed 拒绝）。
    if pid <= 0 || pid > u32::MAX as i64 {
        return ProcessNameQuery {
            pid,
            name: String::new(),
        };
    }
    #[cfg(feature = "native")]
    {
        match enum_processes_native() {
            Ok(items) => match items.into_iter().find(|p| p.pid == pid) {
                Some(p) => ProcessNameQuery {
                    pid: p.pid,
                    name: p.name,
                },
                None => ProcessNameQuery {
                    pid,
                    name: String::new(),
                },
            },
            Err(_) => ProcessNameQuery {
                pid,
                name: String::new(),
            },
        }
    }
    #[cfg(not(feature = "native"))]
    {
        ProcessNameQuery {
            pid,
            name: String::new(),
        }
    }
}

/// 结束指定进程（M-07）。native：先按白名单/系统进程拒绝受保护目标，再 OpenProcess+TerminateProcess；
/// 非 native：返回 `Err`（由 sm-app 门面转 failed）。受保护/非法 PID 以 `Ok{ok:false}` 如实回报，不谎报成功。
pub fn end_process(
    pid: i64,
    expected_name: Option<String>,
) -> Result<ProcessTerminateResult, String> {
    // 拒绝越界 PID：`i64 as u32` 低位截断会让 2^32+N 命中 PID N，
    // 身份复核、受保护判定与实际终止将一致地作用于错误进程。
    if pid <= 0 || pid > u32::MAX as i64 {
        return Ok(ProcessTerminateResult {
            pid,
            ok: false,
            message: format!("非法 PID：{pid}"),
        });
    }
    #[cfg(feature = "native")]
    {
        end_process_native(pid, expected_name.as_deref())
    }
    #[cfg(not(feature = "native"))]
    {
        let _ = (pid, expected_name);
        Err("native 结束进程未启用（feature=native 未开启）".into())
    }
}

/// 受保护进程判定：系统进程（pid ≤ 4）或命中 `PROTECTED` 白名单（防御性纵深，防误杀，T-21 红线）。
/// 枚举失败必须 fail-closed：无法确认目标身份时不得执行终止。
#[cfg(feature = "native")]
fn is_protected_pid(pid: u32) -> Result<bool, String> {
    if pid <= 4 {
        return Ok(true);
    }
    let items = enum_processes_native().map_err(|e| format!("无法确认进程保护状态：{e}"))?;
    Ok(items
        .into_iter()
        .find(|p| p.pid == pid as i64)
        .is_some_and(|p| PROTECTED.iter().any(|n| p.name.eq_ignore_ascii_case(n))))
}

#[cfg(all(test, feature = "native"))]
mod tests;
