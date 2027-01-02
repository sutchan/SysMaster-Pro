//! crates/sm-ui/src/win32.rs v1.8.225 — Windows 宿主能力的原生封装（PR-02）
//!
//! 仅包含 Iced 层无法直接表达的系统语义：
//! - 命名互斥锁单实例（`Local\...` 会话内唯一）；
//! - 按窗口标题定位既有主窗口并唤回前台（二次启动）；
//! - 窗口几何 / 最大化 / 最小化 / 可见性观测（物理像素，与 `WindowStateData` 口径一致）；
//! - 窗口状态恢复（Maximized 走 `SW_SHOWMAXIMIZED`；越界回退由 `window_host` 判定）。
//!
//! 显示器工作区枚举见 `win32/monitor.rs`，句柄与字符串转换见 `win32/util.rs`
//! （按 200 行门禁拆分）。本模块不做业务决策：容错与日志由调用方处理，
//! 失败通过 `Option` / `Result` 上抛。

mod monitor;
mod util;

pub use monitor::{primary_work_area, work_areas};

use sm_core::WindowStateData;
use windows::core::PCWSTR;
use windows::Win32::Foundation::{CloseHandle, GetLastError, ERROR_ALREADY_EXISTS, HANDLE, HWND};
use windows::Win32::System::Threading::{AttachThreadInput, CreateMutexW, GetCurrentThreadId};
use windows::Win32::UI::WindowsAndMessaging::{
    BringWindowToTop, FindWindowW, GetForegroundWindow, GetWindowRect, GetWindowThreadProcessId,
    IsIconic, IsWindowVisible, IsZoomed, SetForegroundWindow, SetWindowPos, ShowWindow,
    SWP_NOACTIVATE, SWP_NOZORDER, SW_RESTORE, SW_SHOW, SW_SHOWMAXIMIZED,
};

use crate::window_host::WindowMetrics;
use util::{clamp_i32, hwnd_from_raw, wide_string};

/// 单实例命名互斥锁：持有期间进程不退出则句柄不关闭（`Drop` 关闭句柄）。
pub struct SingleInstanceLock(HANDLE);

impl SingleInstanceLock {
    /// 尝试获取命名互斥锁：
    /// - `Ok(Some(lock))`：当前进程是首个实例；
    /// - `Ok(None)`：已有实例持有同名锁；
    /// - `Err(msg)`：`CreateMutexW` 调用失败（由调用方如实记录）。
    pub fn acquire(name: &str) -> Result<Option<Self>, String> {
        let wide = wide_string(name);
        let handle = unsafe { CreateMutexW(None, false, PCWSTR::from_raw(wide.as_ptr())) }
            .map_err(|e| format!("CreateMutexW({name}) 失败：{e}"))?;
        // 必须在 CreateMutexW 返回后立刻检测，避免其他调用覆盖 last error。
        let already = unsafe { GetLastError() } == ERROR_ALREADY_EXISTS;
        if already {
            let _ = unsafe { CloseHandle(handle) };
            Ok(None)
        } else {
            Ok(Some(Self(handle)))
        }
    }
}

impl Drop for SingleInstanceLock {
    fn drop(&mut self) {
        let _ = unsafe { CloseHandle(self.0) };
    }
}

/// 按窗口标题查找顶层窗口；找到则显示 / 还原并尝试激活到前台。
pub fn focus_window_by_title(title: &str) -> bool {
    // 空标题会命中系统里任何一个无标题窗口（FindWindowW 的匹配语义），必须提前拒绝。
    if title.trim().is_empty() {
        return false;
    }
    let wide = wide_string(title);
    let Ok(hwnd) = (unsafe { FindWindowW(PCWSTR::null(), PCWSTR::from_raw(wide.as_ptr())) }) else {
        return false;
    };
    if hwnd.is_invalid() {
        return false;
    }
    focus_hwnd(hwnd);
    true
}

/// 显示并激活窗口（跨进程唤回）：最小化时还原，隐藏时按当前状态显示，再置前台。
fn focus_hwnd(hwnd: HWND) {
    unsafe {
        let cmd = if IsIconic(hwnd).as_bool() {
            SW_RESTORE
        } else {
            SW_SHOW
        };
        let _ = ShowWindow(hwnd, cmd);

        // Windows 前台锁：连接目标窗口 / 当前前台窗口的输入线程，提高 SetForegroundWindow 成功率。
        let current = GetCurrentThreadId();
        let target_tid = GetWindowThreadProcessId(hwnd, None);
        let foreground = GetForegroundWindow();
        let foreground_tid = if foreground.is_invalid() {
            0
        } else {
            GetWindowThreadProcessId(foreground, None)
        };
        let attached_fg = foreground_tid != 0
            && foreground_tid != current
            && AttachThreadInput(current, foreground_tid, true).as_bool();
        let attached_target = target_tid != 0
            && target_tid != current
            && AttachThreadInput(current, target_tid, true).as_bool();
        let _ = BringWindowToTop(hwnd);
        let _ = SetForegroundWindow(hwnd);
        if attached_target {
            let _ = AttachThreadInput(current, target_tid, false);
        }
        if attached_fg {
            let _ = AttachThreadInput(current, foreground_tid, false);
        }
    }
}

/// 观测窗口当前几何与状态（物理像素；句柄无效或 `GetWindowRect` 失败返回 `None`）。
pub fn window_metrics(raw_hwnd: u64) -> Option<WindowMetrics> {
    let hwnd = hwnd_from_raw(raw_hwnd);
    if hwnd.is_invalid() {
        return None;
    }
    let mut rect = windows::Win32::Foundation::RECT::default();
    unsafe { GetWindowRect(hwnd, &mut rect).ok()? };
    Some(WindowMetrics {
        x: rect.left as f64,
        y: rect.top as f64,
        width: (rect.right - rect.left) as f64,
        height: (rect.bottom - rect.top) as f64,
        is_minimized: unsafe { IsIconic(hwnd).as_bool() },
        is_maximized: unsafe { IsZoomed(hwnd).as_bool() },
        is_visible: unsafe { IsWindowVisible(hwnd).as_bool() },
    })
}

/// 应用窗口状态：先以正常态几何定位，再按 `is_maximized` 显示 / 最大化。
pub fn apply_window_state(raw_hwnd: u64, state: &WindowStateData) -> Result<(), String> {
    let hwnd = hwnd_from_raw(raw_hwnd);
    if hwnd.is_invalid() {
        return Err("恢复窗口状态失败：窗口句柄无效".to_string());
    }
    let x = clamp_i32(state.x);
    let y = clamp_i32(state.y);
    let width = dim(state.width);
    let height = dim(state.height);
    unsafe {
        SetWindowPos(
            hwnd,
            None,
            x,
            y,
            width,
            height,
            SWP_NOZORDER | SWP_NOACTIVATE,
        )
        .map_err(|e| format!("恢复窗口位置 / 尺寸失败：{e}"))?;
        let cmd = if state.is_maximized {
            SW_SHOWMAXIMIZED
        } else {
            SW_SHOW
        };
        let _ = ShowWindow(hwnd, cmd);
    }
    Ok(())
}

/// 像素尺寸 → 至少 1 且不超过 `i32::MAX`。
fn dim(value: f64) -> i32 {
    value.round().clamp(1.0, i32::MAX as f64) as i32
}

#[cfg(test)]
mod tests;
