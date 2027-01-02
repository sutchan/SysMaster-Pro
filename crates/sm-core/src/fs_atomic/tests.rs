//! 原子写单测：schema 判定、伴生路径命名、首建与替换（含 .bak 语义）。

use super::{backup_path, schema_version, sibling_path, write_replacing};
use serde_json::json;
use std::fs;
use std::path::{Path, PathBuf};

fn dir(tag: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("sm-core-fsatom-{}-{tag}", std::process::id()));
    let _ = fs::remove_dir_all(&d);
    d
}

#[test]
fn schema_version_distinguishes_missing_valid_and_corrupt() {
    assert_eq!(schema_version(&json!({})), Some(0), "缺失按 v0 兼容");
    assert_eq!(schema_version(&json!({"schema_version": 7})), Some(7));
    assert_eq!(schema_version(&json!({"schema_version": "1"})), None);
    assert_eq!(schema_version(&json!({"schema_version": -1})), None);
    assert_eq!(schema_version(&json!({"schema_version": 1.5})), None);
}

#[test]
fn sibling_paths_keep_full_file_name() {
    let p = Path::new("C:\\cfg\\a.json");
    assert_eq!(sibling_path(p, ".tmp"), Path::new("C:\\cfg\\a.json.tmp"));
    assert_eq!(backup_path(p), Path::new("C:\\cfg\\a.json.bak"));
    // 不同扩展名不得折叠成同一个临时文件。
    assert_ne!(
        sibling_path(Path::new("C:\\cfg\\a.json"), ".tmp"),
        sibling_path(Path::new("C:\\cfg\\a.toml"), ".tmp")
    );
    // 驱动根路径没有文件名：以 config 兜底，绝不 panic。
    let root = sibling_path(Path::new("C:\\"), ".bak");
    assert_eq!(root.file_name().unwrap(), "config.bak");
}

#[test]
fn first_write_creates_file_without_backup() {
    let d = dir("create");
    let target = d.join("prefs.json");
    write_replacing(&target, "{\"a\":1}").expect("首次写入应成功");
    assert_eq!(fs::read_to_string(&target).unwrap(), "{\"a\":1}");
    assert!(!backup_path(&target).exists(), "首次创建不应产生 .bak");
    assert!(!sibling_path(&target, ".tmp").exists(), "临时文件必须清理");
    let _ = fs::remove_dir_all(&d);
}

#[test]
fn replace_keeps_previous_revision_as_backup() {
    let d = dir("replace");
    let target = d.join("prefs.json");
    write_replacing(&target, "v1").unwrap();
    write_replacing(&target, "v2").expect("替换应成功");
    assert_eq!(fs::read_to_string(&target).unwrap(), "v2");
    assert_eq!(fs::read_to_string(backup_path(&target)).unwrap(), "v1");
    write_replacing(&target, "v3").unwrap();
    assert_eq!(fs::read_to_string(&target).unwrap(), "v3");
    assert_eq!(fs::read_to_string(backup_path(&target)).unwrap(), "v2");
    let _ = fs::remove_dir_all(&d);
}

#[test]
fn nested_directory_is_created_on_demand() {
    let d = dir("nested");
    let target = d.join("a").join("b").join("window_state.json");
    write_replacing(&target, "ok").expect("应自动建目录");
    assert_eq!(fs::read_to_string(&target).unwrap(), "ok");
    let _ = fs::remove_dir_all(&d);
}
