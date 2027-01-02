//! crates/sm-ui/src/window_host/state.rs v1.8.225 — 窗口观测 / 快照 / 防抖通道状态（PR-02）
//!
//! 持有进程级窗口运行态（原始句柄、恢复标志、最近正常态几何、防抖发送端），
//! 提供纯快照判定 [`snapshot`]（可脱离 Win32 单测）与同步落盘 [`save_now`]。

use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::mpsc::Sender;
use std::sync::Mutex;

use sm_core::window_state::WindowStateData;
use sm_core::window_state_io::WindowStateService;

use super::WindowMetrics;

/// 主窗口原始句柄（Windows 上为 HWND；0 表示尚未取得）。
pub(super) static RAW_HWND: AtomicU64 = AtomicU64::new(0);
/// 恢复窗口状态期间为 true：抑制恢复自身触发的 Moved / Resized 回写。
static RESTORING: AtomicBool = AtomicBool::new(false);
/// 最近一次正常态几何 `(x, y, width, height)`，供最大化时写入正常态边界。
static LAST_NORMAL: Mutex<Option<(f64, f64, f64, f64)>> = Mutex::new(None);
/// 防抖落盘通道发送端（`None` 表示未装配）。
static TX: Mutex<Option<Sender<WindowStateData>>> = Mutex::new(None);

/// 维护日志（best-effort，与空闲调度写同一份日志文件；失败不阻断主流程）。
pub(super) fn log(line: &str) {
    if let Some(path) = sm_core::maintenance::log::default_path() {
        let _ = sm_core::maintenance::log::append(&path, line);
    }
}

/// 装入防抖通道发送端；锁中毒时返回 false（调用方如实记录并停用持久化）。
pub(super) fn install_tx(tx: Sender<WindowStateData>) -> bool {
    match TX.lock() {
        Ok(mut guard) => {
            *guard = Some(tx);
            true
        }
        Err(_) => false,
    }
}

/// 记录最近一次正常态几何。
pub(super) fn remember_normal(geom: (f64, f64, f64, f64)) {
    if let Ok(mut guard) = LAST_NORMAL.lock() {
        *guard = Some(geom);
    }
}

fn last_normal() -> Option<(f64, f64, f64, f64)> {
    LAST_NORMAL.lock().ok().and_then(|g| *g)
}

/// 恢复期守卫：进入作用域置位、离开自动清除抑制标志（异常路径也不遗漏）。
pub(super) struct RestoreGuard;

impl RestoreGuard {
    pub(super) fn begin() -> Self {
        RESTORING.store(true, Ordering::SeqCst);
        Self
    }
}

impl Drop for RestoreGuard {
    fn drop(&mut self) {
        RESTORING.store(false, Ordering::SeqCst);
    }
}

/// 由观测值 + 最近正常态几何 + 恢复标志构造窗口状态快照（纯函数，便于单测）。
///
/// 恢复期 / 不可见（隐藏到托盘）/ 最小化 ⇒ `None`（保留上次有效状态）；
/// 最大化 ⇒ 写入最大化前的正常态几何并标记 `is_maximized = true`；
/// 正常态 ⇒ 原样写入。
pub(crate) fn snapshot(
    metrics: &WindowMetrics,
    last_normal: Option<(f64, f64, f64, f64)>,
    restoring: bool,
) -> Option<WindowStateData> {
    if restoring || !metrics.is_visible || metrics.is_minimized {
        return None;
    }
    if metrics.is_maximized {
        let geom = last_normal.unwrap_or((metrics.x, metrics.y, metrics.width, metrics.height));
        return Some(WindowStateData::maximized_over(geom));
    }
    Some(WindowStateData::new(
        metrics.x,
        metrics.y,
        metrics.width,
        metrics.height,
        false,
    ))
}

/// 采集当前窗口快照；正常态同时更新最近正常态几何。
pub(super) fn snapshot_now(raw_hwnd: u64) -> Option<WindowStateData> {
    #[cfg(windows)]
    {
        let metrics = crate::win32::window_metrics(raw_hwnd)?;
        let restoring = RESTORING.load(Ordering::SeqCst);
        let state = snapshot(&metrics, last_normal(), restoring)?;
        if !metrics.is_maximized {
            remember_normal((metrics.x, metrics.y, metrics.width, metrics.height));
        }
        Some(state)
    }
    #[cfg(not(windows))]
    {
        let _ = raw_hwnd;
        None
    }
}

/// 移动 / 缩放事件：恢复期忽略；按观测快照投入防抖通道（隐藏 / 最小化自动跳过）。
pub(super) fn on_geometry_changed() {
    if RESTORING.load(Ordering::SeqCst) {
        return;
    }
    let raw_hwnd = RAW_HWND.load(Ordering::SeqCst);
    if raw_hwnd == 0 {
        return;
    }
    let Some(state) = snapshot_now(raw_hwnd) else {
        return;
    };
    if let Ok(guard) = TX.lock() {
        if let Some(tx) = guard.as_ref() {
            let _ = tx.send(state);
        }
    }
}

/// 同步落盘当前窗口状态（关闭隐藏 / 退出前调用）；无句柄或不可采集时跳过。
pub fn save_now() {
    let raw_hwnd = RAW_HWND.load(Ordering::SeqCst);
    if raw_hwnd == 0 {
        return;
    }
    let Some(state) = snapshot_now(raw_hwnd) else {
        return;
    };
    let service = WindowStateService::new();
    let Some(path) = service.default_path() else {
        log("窗口状态：无法解析 Documents 路径，状态未保存");
        return;
    };
    if let Err(e) = service.save_to(&path, &state) {
        log(&format!("窗口状态保存失败：{e}"));
    }
}

#[cfg(test)]
mod tests;
