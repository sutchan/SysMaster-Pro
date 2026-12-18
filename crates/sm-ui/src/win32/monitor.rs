//! crates/sm-ui/src/win32/monitor.rs — 显示器工作区枚举（PR-02）
//!
//! 工作区 `(x, y, width, height)` 为物理像素（多显示器下 x/y 可为负），
//! 与 `sm_core::window_state::WindowStateData` 的边界判定口径一致。

use windows::core::BOOL;
use windows::Win32::Foundation::{LPARAM, POINT, RECT};
use windows::Win32::Graphics::Gdi::{
    EnumDisplayMonitors, GetMonitorInfoW, MonitorFromPoint, HDC, HMONITOR, MONITORINFO,
    MONITOR_DEFAULTTOPRIMARY,
};
use windows::Win32::UI::WindowsAndMessaging::{GetSystemMetrics, SM_CXSCREEN, SM_CYSCREEN};

type WorkArea = (f64, f64, f64, f64);

/// 枚举全部显示器的工作区 `(x, y, width, height)`（取 `rcWork`，排除任务栏）。
pub fn work_areas() -> Vec<WorkArea> {
    unsafe extern "system" fn collect(
        monitor: HMONITOR,
        _hdc: HDC,
        _rect: *mut RECT,
        lparam: LPARAM,
    ) -> BOOL {
        let out = lparam.0 as *mut Vec<WorkArea>;
        let mut info = MONITORINFO {
            cbSize: std::mem::size_of::<MONITORINFO>() as u32,
            ..Default::default()
        };
        if GetMonitorInfoW(monitor, &mut info).as_bool() {
            let r = info.rcWork;
            (*out).push((
                r.left as f64,
                r.top as f64,
                (r.right - r.left) as f64,
                (r.bottom - r.top) as f64,
            ));
        }
        BOOL(1)
    }

    let mut areas: Vec<WorkArea> = Vec::new();
    let data = LPARAM((&mut areas as *mut Vec<WorkArea>) as isize);
    let _ = unsafe { EnumDisplayMonitors(None, None, Some(collect), data) };
    areas
}

/// 主显示器工作区（`MonitorFromPoint((0,0), PRIMARY)`；取不到时回退系统屏幕指标）。
pub fn primary_work_area() -> WorkArea {
    unsafe {
        let mut info = MONITORINFO {
            cbSize: std::mem::size_of::<MONITORINFO>() as u32,
            ..Default::default()
        };
        let monitor = MonitorFromPoint(POINT { x: 0, y: 0 }, MONITOR_DEFAULTTOPRIMARY);
        if GetMonitorInfoW(monitor, &mut info).as_bool() {
            let r = info.rcWork;
            return (
                r.left as f64,
                r.top as f64,
                (r.right - r.left) as f64,
                (r.bottom - r.top) as f64,
            );
        }
        let width = GetSystemMetrics(SM_CXSCREEN) as f64;
        let height = GetSystemMetrics(SM_CYSCREEN) as f64;
        (0.0, 0.0, width, height)
    }
}
