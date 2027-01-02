//! scan 遍历/条目转换单测（不依赖整盘扫描；仅临时目录内的确定性行为）。

use super::*;
use std::sync::atomic::AtomicBool;

#[test]
fn categorize_maps_known_groups_and_falls_back() {
    for (name, want) in [
        ("a.MP4", "视频媒体"),
        ("b.mkv", "视频媒体"),
        ("c.iso", "安装包"),
        ("d.vhdx", "虚拟机镜像"),
        ("e.7z", "压缩归档"),
        ("f.sqlite", "数据库缓存"),
        ("g.txt", "其他大文件"),
        ("noext", "其他大文件"),
    ] {
        assert_eq!(categorize(std::path::Path::new(name)), want, "{name}");
    }
}

#[test]
fn to_iso8601_formats_epoch_and_rejects_pre_epoch() {
    assert_eq!(
        to_iso8601(UNIX_EPOCH).as_deref(),
        Some("1970-01-01T00:00:00+00:00")
    );
    let before = UNIX_EPOCH - std::time::Duration::from_secs(1);
    assert!(to_iso8601(before).is_none());
}

#[test]
fn to_item_fills_name_path_size_and_mtime() {
    let dir = tempfile::tempdir().unwrap();
    let p = dir.path().join("movie.mp4");
    std::fs::write(&p, vec![0u8; 16]).unwrap();
    let meta = std::fs::metadata(&p).unwrap();
    let item = to_item(&p, 2 * 1024 * 1024 * 1024, &meta);
    assert_eq!(item.name, "movie.mp4");
    assert!(item.path.ends_with("movie.mp4"));
    assert!((item.size_gb - 2.0).abs() < 1e-9);
    assert_eq!(item.category, "视频媒体");
    assert!(!item.last_modified.is_empty());
    assert!(!item.is_selected);
}

#[test]
fn should_stop_honours_cancel_budget_and_item_cap() {
    let start = Instant::now();
    assert!(should_stop(&start, &[], &AtomicBool::new(true)));
    assert!(!should_stop(&start, &[], &AtomicBool::new(false)));
    let found = vec![dummy_item(); MAX_ITEMS];
    assert!(should_stop(&start, &found, &AtomicBool::new(false)));
    let old = Instant::now() - (BUDGET + std::time::Duration::from_secs(1));
    assert!(should_stop(&old, &[], &AtomicBool::new(false)));
}

fn dummy_item() -> LargeFileItem {
    LargeFileItem {
        name: String::new(),
        path: String::new(),
        size_gb: 0.0,
        category: String::new(),
        last_modified: String::new(),
        is_selected: false,
    }
}

#[test]
fn scan_counts_small_files_without_emitting_items() {
    let dir = tempfile::tempdir().unwrap();
    std::fs::write(dir.path().join("small.bin"), vec![0u8; 8]).unwrap();
    std::fs::create_dir_all(dir.path().join("sub")).unwrap();
    std::fs::write(dir.path().join("sub").join("small2.bin"), vec![0u8; 4]).unwrap();
    let mut found = Vec::new();
    let mut scanned = 0;
    scan_dir(
        dir.path().to_path_buf(),
        &Instant::now(),
        &mut found,
        &mut scanned,
        None,
        &AtomicBool::new(false),
    );
    assert!(found.is_empty(), "未达 1GiB 阈值不应产出条目");
    assert_eq!(scanned, 2);
}

#[test]
fn scan_reports_progress_every_thousand_files() {
    let dir = tempfile::tempdir().unwrap();
    for i in 0..1000 {
        std::fs::write(dir.path().join(format!("f{i:04}")), b"x").unwrap();
    }
    let mut found = Vec::new();
    let mut scanned = 0;
    let hits = std::sync::atomic::AtomicUsize::new(0);
    let cb = |_: usize| {
        hits.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
    };
    scan_dir(
        dir.path().to_path_buf(),
        &Instant::now(),
        &mut found,
        &mut scanned,
        Some(&cb),
        &AtomicBool::new(false),
    );
    assert_eq!(scanned, 1000);
    assert_eq!(hits.load(std::sync::atomic::Ordering::Relaxed), 1);
}

#[test]
fn cancellation_stops_before_scanning() {
    let dir = tempfile::tempdir().unwrap();
    std::fs::write(dir.path().join("large.bin"), vec![0u8; 8]).unwrap();
    let mut found = Vec::new();
    let mut scanned = 0;
    scan_dir(
        dir.path().to_path_buf(),
        &Instant::now(),
        &mut found,
        &mut scanned,
        None,
        &AtomicBool::new(true),
    );
    assert!(found.is_empty());
    assert_eq!(scanned, 0);
}
