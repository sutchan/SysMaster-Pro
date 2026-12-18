//! crates/sm-ui/src/window_host/persist.rs v1.8.225 — 窗口状态恢复与防抖落盘（PR-02）
//!
//! - 启动恢复：读 `%USERPROFILE%\Documents\window_state.json`（缺失 / 损坏由
//!   `WindowStateService` 返回 `Ok(None)`）；任一显示器工作区可见即原样恢复，
//!   全部不可见才按主显示器工作区居中回退（多显示器负坐标属合法）；
//! - 防抖落盘：后台线程等待 500ms 无新快照才写盘，通道断开前落盘尾状态。

use std::sync::mpsc::{self, Receiver, RecvTimeoutError};
use std::time::Duration;

use sm_core::window_state::WindowStateData;
use sm_core::window_state_io::WindowStateService;

use super::state::{self, RestoreGuard};

/// 移动 / 缩放后的防抖落盘间隔。
const DEBOUNCE: Duration = Duration::from_millis(500);

/// 装入防抖落盘通道并启动后台线程；锁中毒时如实记录并停用。
pub(super) fn spawn_debouncer() {
    let (tx, rx) = mpsc::channel();
    if !state::install_tx(tx) {
        state::log("窗口状态：落盘通道锁已中毒，状态持久化停用");
        return;
    }
    std::thread::spawn(move || debounce_loop(rx));
}

/// 防抖落盘循环：等待 [`DEBOUNCE`] 无新事件才写盘；通道断开前落盘尾状态。
fn debounce_loop(rx: Receiver<WindowStateData>) {
    let service = WindowStateService::new();
    let Some(path) = service.default_path() else {
        state::log("窗口状态：无法解析 Documents 路径，状态持久化停用");
        return;
    };
    let mut pending = match rx.recv() {
        Ok(v) => v,
        Err(_) => return,
    };
    loop {
        match rx.recv_timeout(DEBOUNCE) {
            Ok(v) => pending = v,
            Err(RecvTimeoutError::Timeout) => {
                if let Err(e) = service.save_to(&path, &pending) {
                    state::log(&format!("窗口状态保存失败：{e}"));
                }
                match rx.recv() {
                    Ok(v) => pending = v,
                    Err(_) => return,
                }
            }
            Err(RecvTimeoutError::Disconnected) => {
                if let Err(e) = service.save_to(&path, &pending) {
                    state::log(&format!("窗口状态保存失败：{e}"));
                }
                return;
            }
        }
    }
}

/// 启动恢复：读存档，任一显示器可见即原样恢复，全部不可见才按主显示器工作区居中。
#[cfg(windows)]
pub(super) fn restore_window(raw_hwnd: u64) {
    let service = WindowStateService::new();
    let Some(path) = service.default_path() else {
        state::log("窗口状态恢复：无法解析 Documents 路径，使用默认尺寸");
        return;
    };
    let loaded = match service.load_from(&path) {
        Ok(v) => v,
        Err(e) => {
            state::log(&format!("窗口状态恢复：读取失败，使用默认尺寸：{e}"));
            return;
        }
    };
    let Some(state) = loaded else {
        return;
    };
    let areas = crate::win32::work_areas();
    let state = if state.is_visible_in_any(&areas) {
        state
    } else {
        state.clamped_to_workarea(crate::win32::primary_work_area())
    };
    // 存档几何即「最大化前的正常态边界」，始终记住，避免启动即最大化时丢失正常态。
    state::remember_normal((state.x, state.y, state.width, state.height));
    let _guard = RestoreGuard::begin();
    if let Err(e) = crate::win32::apply_window_state(raw_hwnd, &state) {
        state::log(&e);
    }
}

/// 非 Windows 目标无 Win32 恢复能力（产品仅 Windows 发行）：如实跳过。
#[cfg(not(windows))]
pub(super) fn restore_window(raw_hwnd: u64) {
    let _ = raw_hwnd;
}
