//! 窗口运行态单测：快照判定（纯函数）、正常态记忆、恢复期守卫与落盘跳过路径。

use super::{
    install_tx, last_normal, on_geometry_changed, remember_normal, save_now, snapshot,
    RestoreGuard, RAW_HWND, RESTORING,
};
use crate::window_host::WindowMetrics;
use std::sync::atomic::Ordering;

fn metrics(x: f64, y: f64, w: f64, h: f64) -> WindowMetrics {
    WindowMetrics {
        x,
        y,
        width: w,
        height: h,
        is_minimized: false,
        is_maximized: false,
        is_visible: true,
    }
}

#[test]
fn restoring_hidden_and_minimized_yield_no_snapshot() {
    let m = metrics(10.0, 20.0, 800.0, 600.0);
    assert!(snapshot(&m, None, true).is_none(), "恢复期不得回写");

    let hidden = WindowMetrics {
        is_visible: false,
        ..m
    };
    assert!(
        snapshot(&hidden, None, false).is_none(),
        "隐藏到托盘不得回写"
    );

    let minimized = WindowMetrics {
        is_minimized: true,
        ..m
    };
    assert!(
        snapshot(&minimized, None, false).is_none(),
        "最小化不得回写"
    );
}

#[test]
fn normal_snapshot_carries_observed_geometry() {
    let m = metrics(10.0, 20.0, 800.0, 600.0);
    let s = snapshot(&m, None, false).expect("正常态应产出快照");
    assert_eq!((s.x, s.y, s.width, s.height), (10.0, 20.0, 800.0, 600.0));
    assert!(!s.is_maximized);
}

#[test]
fn maximized_snapshot_prefers_last_normal_geometry() {
    let m = WindowMetrics {
        is_maximized: true,
        ..metrics(-8.0, -8.0, 1936.0, 1056.0)
    };
    let s = snapshot(&m, Some((100.0, 50.0, 1280.0, 800.0)), false).expect("最大化应有快照");
    assert!(s.is_maximized);
    assert_eq!((s.x, s.y, s.width, s.height), (100.0, 50.0, 1280.0, 800.0));

    // 未记录过正常态时退回观测值，不编造坐标。
    let fallback = snapshot(&m, None, false).expect("最大化应有快照");
    assert_eq!(
        (fallback.x, fallback.y, fallback.width, fallback.height),
        (-8.0, -8.0, 1936.0, 1056.0)
    );
}

#[test]
fn remember_normal_stores_latest_geometry() {
    remember_normal((1.0, 2.0, 300.0, 200.0));
    assert_eq!(last_normal(), Some((1.0, 2.0, 300.0, 200.0)));
    remember_normal((3.0, 4.0, 500.0, 400.0));
    assert_eq!(last_normal(), Some((3.0, 4.0, 500.0, 400.0)));
}

#[test]
fn restore_guard_clears_flag_on_drop() {
    RESTORING.store(false, Ordering::SeqCst);
    {
        let _guard = RestoreGuard::begin();
        assert!(RESTORING.load(Ordering::SeqCst), "恢复期应置位");
    }
    assert!(!RESTORING.load(Ordering::SeqCst), "离开作用域必须清除");
}

#[test]
fn install_tx_accepts_channel() {
    let (tx, _rx) = std::sync::mpsc::channel();
    assert!(install_tx(tx), "首次装配应成功");
}

#[test]
fn no_handle_means_no_geometry_writeback_and_no_save() {
    RAW_HWND.store(0, Ordering::SeqCst);
    on_geometry_changed(); // 无句柄 ⇒ 直接返回
    save_now(); // 无句柄 ⇒ 不落盘
    assert_eq!(RAW_HWND.load(Ordering::SeqCst), 0);
}
