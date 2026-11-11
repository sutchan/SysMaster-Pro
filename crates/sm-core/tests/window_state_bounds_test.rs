//! 窗口尺寸边界回归（从 `window_state_test.rs` 外移，保持单文件 ≤200 行）。

use sm_core::WindowStateData;

#[test]
fn oversized_window_falls_back_to_workarea_size() {
    let area = (0.0, 0.0, 1920.0, 1080.0);
    let big = WindowStateData::new(10.0, 10.0, 5000.0, 3000.0, false);
    assert!(big.is_outside_workarea(area), "尺寸超工作区应判越界");
    let fixed = big.clamped_to_workarea(area);
    assert!(fixed.width <= 1920.0 && fixed.height <= 1080.0);
}
