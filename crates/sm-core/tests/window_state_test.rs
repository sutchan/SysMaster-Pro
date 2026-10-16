//! crates/sm-core/tests/window_state_test.rs v1.8.167
//!
//! M-05 · 窗口状态持久化契约测试：格式兼容、宽容解析、边界保护、
//! 读写失败如实上抛（不静默吞）。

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
    )).is_none());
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
