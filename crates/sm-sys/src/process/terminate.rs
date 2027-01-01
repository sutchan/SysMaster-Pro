//! crates/sm-sys/src/process/terminate.rs v1.8.219
//!
//! 结束进程 native 细节（v1.8.188 从 `process.rs` 按 200 行门禁拆出，行为不变）：
//! 受保护/非法目标在触达终止调用前即拒绝，再 OpenProcess + TerminateProcess。
//! 仅在 `feature = "native"` 下编译（由父模块 `#[cfg]` 门控）。
//!
//! ⚠️ v1.8.192（第 34 轮审查·安全）：新增**进程身份复核**以消弭 PID 复用竞态
//! （TOCTOU）。前端在点击「结束」时先把枚举到的进程名作为 `expected_name` 传来；
//! 宿主在 `OpenProcess` 成功后、调用 `TerminateProcess` 前，重新查询该 PID 当前
//! 运行的进程名并与 `expected_name` 比对。若 PID 在「枚举→点击→终止」之间被 Windows
//! 回收复用为另一个进程（live name 不符），即拒绝终止（fail-closed），避免误杀无关进程。
//! 这是 2026-10-10 所记载、Flutter 版经 `queryProcessName()` 实时复核修复的同类缺陷，
//! Rust 重写初版（M-07）仅按 PID 终止、未携带该复核，本轮补齐。

use windows::Win32::Foundation::CloseHandle;
use windows::Win32::System::Threading::{OpenProcess, TerminateProcess, PROCESS_TERMINATE};

use sm_core::models::ProcessTerminateResult;

use super::is_protected_pid;

/// 身份复核失败原因（PR-24，v1.8.219）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum IdentityCheck {
    /// 取不到当前进程名（空名）⇒ 无法复核，fail-closed 拒绝终止。
    Unknown,
    /// 当前进程名与预期不符（疑似 PID 复用 / 枚举→点击竞态）⇒ 拒绝终止。
    Reused,
}

/// 进程身份复核判定（PR-24 提取为纯函数，便于无 Win32 环境下单测）。
///
/// - `live` 为空（进程名取不到）⇒ [`IdentityCheck::Unknown`]，**fail-closed** 拒绝终止；
/// - 与 `expected` 不符（大小写不敏感）⇒ [`IdentityCheck::Reused`]，拒绝终止；
/// - 一致 ⇒ 通过。
pub(super) fn verify_identity(expected: &str, live: &str) -> Result<(), IdentityCheck> {
    if live.is_empty() {
        return Err(IdentityCheck::Unknown);
    }
    if !live.eq_ignore_ascii_case(expected) {
        return Err(IdentityCheck::Reused);
    }
    Ok(())
}

/// native 结束进程：非法/受保护 PID 以 `Ok{ok:false}` 如实回报，绝不触达终止调用。
///
/// `expected_name`：前端传来的预期进程名（枚举时采集）。若非 `None`，在 `OpenProcess`
/// 成功后、调用 `TerminateProcess` 前重新查询该 PID 当前运行的进程名并比对；不一致即
/// 判定 PID 复用（TOCTOU），拒绝终止（fail-closed），避免误杀无关进程。
pub(super) fn end_process_native(
    pid: i64,
    expected_name: Option<&str>,
) -> Result<ProcessTerminateResult, String> {
    // 对齐 architecture-spec.md：PID 取值域 4..=65535（0~3 为 Idle/System 保留）。
    if !(4..=65535).contains(&pid) {
        return Ok(ProcessTerminateResult {
            pid,
            ok: false,
            message: format!("非法 PID：{pid}（允许范围 4~65535）"),
        });
    }
    // 受保护进程在触达终止调用前即拒绝；身份枚举失败同样 fail-closed。
    match is_protected_pid(pid as u32) {
        Ok(true) => {
            return Ok(ProcessTerminateResult {
                pid,
                ok: false,
                message: format!("PID {pid} 为受保护进程，已拒绝终止"),
            });
        }
        Ok(false) => {}
        Err(e) => return Err(e),
    }
    // 底层也强制身份凭证，避免其他 crate 绕过门面直接调用时 fail-open。
    let Some(exp) = expected_name.filter(|n| !n.trim().is_empty()) else {
        return Ok(ProcessTerminateResult {
            pid,
            ok: false,
            message: "缺少预期进程名，已拒绝终止".into(),
        });
    };
    let handle = unsafe { OpenProcess(PROCESS_TERMINATE, false, pid as u32) }
        .map_err(|e| format!("OpenProcess 失败（PID {pid}，可能权限不足）：{e}"))?;
    // 进程身份复核（消弭 PID 复用竞态）：OpenProcess 成功后、TerminateProcess 前，
    // 重新查询该 PID 当前进程名，与前端预期名比对。不一致 ⇒ PID 已被复用，拒绝终止。
    {
        let live = super::super::query_process_name(pid).name;
        // 复核失败（空名）时必须 fail-closed：旧实现跳过复核直接终止，
        // PID 复用或进程枚举失败时会误杀无关进程。
        match verify_identity(exp, &live) {
            Ok(()) => {}
            Err(IdentityCheck::Unknown) => {
                unsafe {
                    let _ = CloseHandle(handle);
                }
                return Ok(ProcessTerminateResult {
                    pid,
                    ok: false,
                    message: format!("无法复核 PID {pid} 当前进程名，已拒绝终止以避免误杀"),
                });
            }
            Err(IdentityCheck::Reused) => {
                unsafe {
                    let _ = CloseHandle(handle);
                }
                return Ok(ProcessTerminateResult {
                    pid,
                    ok: false,
                    message: format!(
                        "PID {pid} 当前进程为「{live}」，与预期「{exp}」不符（疑似 PID 复用），已拒绝终止以避免误杀"
                    ),
                });
            }
        }
    }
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
    use super::{verify_identity, IdentityCheck};

    #[test]
    fn rejects_invalid_and_protected_pid_without_terminating() {
        // 非法/受保护 PID 必须在 OpenProcess 之前即被拒，绝不触达终止调用（安全）。
        let invalid = super::super::end_process(0, None).expect("非法 PID 应返回 Ok{ok:false}");
        assert!(!invalid.ok);
        assert!(invalid.message.contains("非法"));

        let protected = super::super::end_process(4, None).expect("受保护 PID 应返回 Ok{ok:false}");
        assert!(!protected.ok);
        assert!(protected.message.contains("受保护"));
    }

    #[test]
    fn empty_live_name_fails_closed() {
        // PR-24：进程名取不到 / 为空时必须拒绝终止（fail-closed），绝不放行。
        assert_eq!(
            verify_identity("explorer.exe", ""),
            Err(IdentityCheck::Unknown)
        );
    }

    #[test]
    fn pid_reuse_mismatch_rejects_termination() {
        // PR-24：PID 复用竞态——当前进程名与枚举时预期不符 ⇒ 拒绝终止（防误杀）。
        assert_eq!(
            verify_identity("explorer.exe", "notepad.exe"),
            Err(IdentityCheck::Reused)
        );
        // 大小写不敏感比对（Windows 进程名大小写不敏感）。
        assert!(verify_identity("explorer.exe", "EXPLORER.EXE").is_ok());
        assert!(verify_identity("explorer.exe", "explorer.exe").is_ok());
    }
}
