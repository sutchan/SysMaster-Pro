//! crates/sm-ui/src/window_host/tests.rs v1.8.225 — `window_host::snapshot` 纯逻辑单测（PR-02）
//!
//! 仅覆盖不依赖 Win32 的判定分支：恢复期 / 不可见 / 最小化跳过，正常态原样写入，
//! 最大化时保留正常态几何并置标记（无正常态记录时以当前几何兜底）。

use sm_core::window_state::WindowStateData;

use super::state::snapshot;
use super::WindowMetrics;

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
fn normal_state_records_current_geometry() {
    let m = metrics(120.0, 80.0, 1280.0, 800.0);
    let state = snapshot(&m, None, false).expect("正常态应生成快照");
    assert_eq!(
        state,
        WindowStateData::new(120.0, 80.0, 1280.0, 800.0, false)
    );
}

#[test]
fn restoring_hidden_or_minimized_are_skipped() {
    let normal = metrics(0.0, 0.0, 1000.0, 600.0);
    assert!(snapshot(&normal, None, true).is_none(), "恢复期应抑制回写");

    let mut hidden = normal;
    hidden.is_visible = false;
    assert!(snapshot(&hidden, None, false).is_none(), "隐藏期应跳过");

    let mut minimized = normal;
    minimized.is_minimized = true;
    assert!(snapshot(&minimized, None, false).is_none(), "最小化应跳过");
}

#[test]
fn maximized_uses_last_normal_geometry() {
    let mut maxed = metrics(0.0, 0.0, 1920.0, 1080.0);
    maxed.is_maximized = true;
    let normal = Some((100.0, 50.0, 1280.0, 800.0));
    let state = snapshot(&maxed, normal, false).expect("最大化应生成快照");
    assert!(state.is_maximized);
    assert_eq!(
        (state.x, state.y, state.width, state.height),
        (100.0, 50.0, 1280.0, 800.0),
        "最大化时应写入最大化前的正常态边界"
    );
}

#[test]
fn maximized_without_history_falls_back_to_current() {
    let mut maxed = metrics(-1920.0, 0.0, 1920.0, 1040.0);
    maxed.is_maximized = true;
    let state = snapshot(&maxed, None, false).expect("最大化应生成快照");
    assert!(state.is_maximized);
    assert_eq!(
        (state.x, state.y, state.width, state.height),
        (-1920.0, 0.0, 1920.0, 1040.0)
    );
}

// ── 宿主入口（不建窗、不触碰托盘硬件） ──

#[test]
fn window_title_carries_prefix_and_crate_version() {
    let t = super::window_title();
    assert!(t.starts_with("SysMaster-Pro v"), "实际：{t}");
    assert!(t.ends_with(env!("CARGO_PKG_VERSION")));
}

#[test]
fn tray_poll_without_actions_is_noop() {
    // 托盘队列是全局的，且其他用例可能并发入队：只验证轮询不 panic 并消费掉动作。
    let _ = super::on_tray_poll();
    let _ = crate::tray::take_actions();
}

#[test]
fn attach_main_window_without_state_file_is_safe() {
    super::attach_main_window(0);
    super::refresh_tray_labels();
}
