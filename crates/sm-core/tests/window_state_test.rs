//! crates/sm-core/tests/window_state_test.rs v1.8.169
//!
//! M-05 · 窗口状态持久化契约测试：格式兼容、宽容解析、边界保护、
//! 读写失败如实上抛（不静默吞）、多显示器判定、最大化正常态保留。
//!
//! ⚠️ v1.8.169 新增 C-1/C-2 回归断言（详见 `docs/code_review/code-review-2026-10-17-round11.md`）：
//! 旧版仅测 `from_json` 能读出 `isMaximized: true`，**从未验证宿主是否真的写入 true**
//! ⇒ 死字段全绿通过。本版补 `maximized_over` 往返与多显示器可见性断言。

use sm_core::{WindowStateData, WindowStateService};
use std::path::Path;

#[test]
fn json_roundtrip_matches_dart_format() {
    // 与 Dart toJson 字段名一致：x/y/width/height/isMaximized
    let s = WindowStateData::new(10.0, 20.0, 800.0, 600.0, false);
    let v = s.to_json();
    assert_eq!(v["x"], 10.0);
    assert_eq!(v["y"], 20.0);
    assert_eq!(v["width"], 800.0);
    assert_eq!(v["height"], 600.0);
    assert_eq!(v["isMaximized"], false);
    let back = WindowStateData::from_json(&v).expect("可反序列化");
    assert_eq!(back, s);
}

#[test]
fn dirty_data_clamps_to_min_size() {
    // 尺寸过小视为脏数据，钳制到 640×400（对齐 Dart 行为）
    let v = serde_json::json!({ "x": 0.0, "y": 0.0, "width": 100.0, "height": 50.0, "isMaximized": true });
    let s = WindowStateData::from_json(&v).expect("可解析");
    assert_eq!(s.width, WindowStateData::MIN_WIDTH);
    assert_eq!(s.height, WindowStateData::MIN_HEIGHT);
    assert!(s.is_maximized);
}

#[test]
fn invalid_fields_reject_parse() {
    // 字段缺失或非有限数字 ⇒ None（宽容忍忍但不造数）
    assert!(WindowStateData::from_json(&serde_json::json!({ "x": 1.0 })).is_none());
    assert!(WindowStateData::from_json(&serde_json::json!(
        { "x": "bad", "y": 1.0, "width": 800.0, "height": 600.0 }
    ))
    .is_none());
    assert!(WindowStateData::from_json(&serde_json::Value::Null).is_none());
}

#[test]
fn outside_workarea_falls_back_to_centered_default() {
    let area = (0.0, 0.0, 1920.0, 1080.0);
    let off = WindowStateData::new(5000.0, 5000.0, 800.0, 600.0, false);
    assert!(off.is_outside_workarea(area));
    let fixed = off.clamped_to_workarea(area);
    assert!(!fixed.is_outside_workarea(area));
    // 居中：x/y 应落在工作区内
    assert!(fixed.x >= 0.0 && fixed.x + fixed.width <= 1920.0);
    assert!(fixed.y >= 0.0 && fixed.y + fixed.height <= 1080.0);
}

#[test]
fn inside_workarea_kept_unchanged() {
    let area = (0.0, 0.0, 1920.0, 1080.0);
    let ok = WindowStateData::new(100.0, 100.0, 800.0, 600.0, false);
    assert!(!ok.is_outside_workarea(area));
    assert_eq!(ok.clamped_to_workarea(area), ok);
}

#[test]
fn oversized_window_falls_back_to_workarea_size() {
    let area = (0.0, 0.0, 1920.0, 1080.0);
    let big = WindowStateData::new(10.0, 10.0, 5000.0, 3000.0, false);
    assert!(big.is_outside_workarea(area), "尺寸超工作区应判越界");
    let fixed = big.clamped_to_workarea(area);
    assert!(fixed.width <= 1920.0 && fixed.height <= 1080.0);
}

#[test]
fn load_missing_file_returns_none_not_error() {
    let svc = WindowStateService::new();
    let path = std::env::temp_dir().join("sm_missing_window_state.json");
    let _ = std::fs::remove_file(&path);
    let r = svc.load_from(&path).expect("不存在应 Ok(None)");
    assert!(r.is_none());
}

#[test]
fn load_corrupt_json_returns_none() {
    let svc = WindowStateService::new();
    let path = std::env::temp_dir().join("sm_corrupt_window_state.json");
    std::fs::write(&path, "not-a-json{{{").expect("写入");
    let r = svc.load_from(&path).expect("损坏应 Ok(None) 而非 Err");
    assert!(r.is_none());
    let _ = std::fs::remove_file(&path);
}

#[test]
fn save_then_load_roundtrip() {
    let dir = tempfile::tempdir().expect("临时目录");
    let path = dir.path().join("window_state.json");
    let svc = WindowStateService::new();
    let state = WindowStateData::new(-10.0, 0.0, 1024.0, 768.0, true);
    svc.save_to(&path, &state).expect("保存成功");
    let loaded = svc.load_from(&path).expect("加载成功").expect("应有状态");
    assert_eq!(loaded, state);
    assert!(Path::new(&path).exists());
}

#[test]
fn save_creates_parent_directory() {
    let dir = tempfile::tempdir().expect("临时目录");
    let path = dir.path().join("nested").join("window_state.json");
    let svc = WindowStateService::new();
    svc.save_to(&path, &WindowStateData::new(0.0, 0.0, 800.0, 600.0, false))
        .expect("应自动创建父目录");
}

// ============================================================================
// v1.8.169 · C-1 回归：最大化标记必须能真正写入并读回
// ============================================================================

#[test]
fn maximized_over_keeps_normal_geometry_and_sets_flag() {
    // C-1：旧实现宿主从不写 true ⇒ 该字段恒 false，restore 的 maximize 分支是死代码。
    // 本断言锁定「最大化时存正常态几何 + 标记 true」这一语义。
    let s = WindowStateData::maximized_over((100.0, 80.0, 1280.0, 800.0));
    assert!(s.is_maximized, "最大化标记必须为 true");
    assert_eq!((s.x, s.y), (100.0, 80.0));
    assert_eq!((s.width, s.height), (1280.0, 800.0));
}

#[test]
fn maximized_flag_survives_file_roundtrip() {
    // C-1 的另一半：写入文件后再读回，标记不得丢失。
    // （旧实现下这里必然失败，因为没有任何路径能产出 true。）
    let dir = tempfile::tempdir().expect("临时目录");
    let path = dir.path().join("window_state.json");
    let svc = WindowStateService::new();
    let state = WindowStateData::maximized_over((50.0, 60.0, 1000.0, 700.0));
    svc.save_to(&path, &state).expect("保存");
    let back = svc.load_from(&path).expect("加载").expect("有状态");
    assert!(back.is_maximized, "往返后最大化标记必须仍为 true");
    assert_eq!(back, state);
}

// ============================================================================
// v1.8.169 · C-2 回归：多显示器可见性判定
// ============================================================================

#[test]
fn secondary_monitor_position_is_visible_in_any() {
    // C-2：副屏在主屏左侧时 x 为负。旧实现只拿 current_monitor（主屏）判定，
    // 负坐标恒被判越界 ⇒ 每次启动都被拉回主屏。
    let primary = (0.0, 0.0, 1920.0, 1080.0);
    let secondary = (-1920.0, 0.0, 1920.0, 1080.0);
    let on_secondary = WindowStateData::new(-1500.0, 100.0, 1280.0, 800.0, false);

    // 主屏判定：不可见（这是旧实现误判的根因）
    assert!(on_secondary.is_outside_workarea(primary));
    // 全量判定：副屏可见 ⇒ 应原样保留
    let areas = vec![primary, secondary];
    assert!(
        on_secondary.is_visible_in_any(&areas),
        "位于副屏的窗口必须被判定为可见"
    );
}

#[test]
fn empty_monitor_list_is_not_visible() {
    // 空列表不得「静默保留越界位置」——必须返回 false 让调用方回退居中。
    let s = WindowStateData::new(5000.0, 5000.0, 800.0, 600.0, false);
    assert!(!s.is_visible_in_any(&[]));
}

#[test]
fn truly_offscreen_position_invisible_everywhere() {
    // 全显示器都不可见时才回退：仍应判 false。
    let areas = vec![(0.0, 0.0, 1920.0, 1080.0), (-1920.0, 0.0, 1920.0, 1080.0)];
    let s = WindowStateData::new(9000.0, 9000.0, 800.0, 600.0, false);
    assert!(!s.is_visible_in_any(&areas));
}

// ============================================================================
// v1.8.169 · C-3 回归：重复保存（覆盖式改名在 Windows 上会失败）
// ============================================================================

#[test]
fn repeated_save_overwrites_existing_file() {
    // C-3：Windows 覆盖式改名失败 ⇒ 第二次 save 会 Err。
    // 防抖落盘是常态路径（每次移动窗口都写），必须能重复保存。
    let dir = tempfile::tempdir().expect("临时目录");
    let path = dir.path().join("window_state.json");
    let svc = WindowStateService::new();

    svc.save_to(&path, &WindowStateData::new(1.0, 2.0, 800.0, 600.0, false))
        .expect("首次保存");
    let second = WindowStateData::new(3.0, 4.0, 1024.0, 768.0, false);
    svc.save_to(&path, &second)
        .expect("覆盖保存（Windows 上需先删旧文件）");

    let back = svc.load_from(&path).expect("加载").expect("有状态");
    assert_eq!(back, second, "第二次保存的内容必须生效");
    // 临时文件不得残留
    assert!(
        !path.with_extension("json.tmp").exists(),
        "原子写临时文件不应残留"
    );
}
