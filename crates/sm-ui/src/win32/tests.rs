//! win32 封装单测：单实例锁、标题查找、无效句柄的早退、尺寸钳制、显示器工作区。

use super::*;
use windows::Win32::UI::WindowsAndMessaging::GetForegroundWindow;

fn raw(hwnd: HWND) -> u64 {
    hwnd.0 as usize as u64
}

#[test]
fn single_instance_lock_is_exclusive_and_released_on_drop() {
    let name = format!("Local\\SysMasterTest-{}", std::process::id());
    let first = SingleInstanceLock::acquire(&name).expect("首次应成功");
    assert!(first.is_some(), "首次实例必须拿到锁");
    let second = SingleInstanceLock::acquire(&name).expect("重复获取不应报错");
    assert!(second.is_none(), "同名锁已被占用时必须返回 None");
    drop(first);
    let third = SingleInstanceLock::acquire(&name).expect("释放后应可再取");
    assert!(third.is_some(), "锁释放后应能重新获取");
}

#[test]
fn focus_window_by_title_returns_false_for_absent_title() {
    assert!(!focus_window_by_title("SysMaster-不存在的窗口标题-98765"));
    assert!(!focus_window_by_title(""));
}

#[test]
fn window_metrics_rejects_invalid_handle_and_reads_real_handle() {
    assert!(window_metrics(0).is_none(), "无效句柄必须返回 None");
    let fg = unsafe { GetForegroundWindow() };
    if fg.is_invalid() {
        return;
    }
    let m = window_metrics(raw(fg)).expect("前台窗口应可观测几何");
    assert!(m.width >= 0.0 && m.height >= 0.0);
}

#[test]
fn apply_window_state_rejects_invalid_handle() {
    let state = WindowStateData {
        x: 10.0,
        y: 20.0,
        width: 800.0,
        height: 600.0,
        is_maximized: false,
    };
    let err = apply_window_state(0, &state).unwrap_err();
    assert!(err.contains("窗口句柄无效"));
}

#[test]
fn dim_clamps_to_at_least_one_and_i32_max() {
    assert_eq!(dim(0.0), 1);
    assert_eq!(dim(-50.0), 1);
    assert_eq!(dim(0.4), 1);
    assert_eq!(dim(1234.6), 1235);
    assert_eq!(dim(f64::MAX), i32::MAX);
}

#[test]
fn work_areas_are_enumerated_with_plausible_geometry() {
    let areas = work_areas();
    assert!(!areas.is_empty(), "至少应有一个显示器工作区");
    assert!(areas.iter().any(|a| a.2 > 0.0 && a.3 > 0.0));
    let primary = primary_work_area();
    assert!(primary.2 > 0.0 && primary.3 > 0.0, "主显示器尺寸应为正");
}
