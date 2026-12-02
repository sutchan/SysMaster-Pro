//! crates/sm-core/src/window_state_io/tests.rs v1.8.220
//!
//! `window_state_io.rs` 的单元测试（200 行门禁外移，模式同 `prefs/tests.rs`）。
//! 覆盖：缺失 / 损坏、目录 I/O 错误上抛、往返覆盖，以及 PR-21 的
//! schema_version 注入、历史文件迁移、未来版本 fail-closed、损坏回退备份。

use super::*;
use crate::window_state::WindowStateData;
use std::fs;

fn scratch(name: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("sm_ws_io_{name}"));
    let _ = fs::remove_dir_all(&d);
    d
}

#[cfg(windows)]
#[test]
fn default_path_is_window_state_json_under_documents() {
    let svc = WindowStateService::new();
    let p = svc.default_path().expect("USERPROFILE 应存在");
    assert!(p.ends_with(WindowStateService::FILE_NAME));
    assert!(p.parent().is_some_and(|d| d.ends_with("Documents")));
}

#[test]
fn load_missing_or_corrupt_returns_none() {
    let svc = WindowStateService::new();
    // 不存在 ⇒ Ok(None)（首次启动）。
    assert_eq!(
        svc.load_from(&scratch("missing").join("window_state.json"))
            .unwrap(),
        None
    );
    // 内容损坏 ⇒ Ok(None)（脏数据走默认，不静默吞成 Err）。
    let dir = scratch("corrupt");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(WindowStateService::FILE_NAME);
    fs::write(&p, "{ not json").unwrap();
    assert_eq!(svc.load_from(&p).unwrap(), None);
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn load_from_directory_is_err_not_swallowed() {
    let svc = WindowStateService::new();
    let dir = scratch("isdir");
    fs::create_dir_all(&dir).unwrap();
    // 读目录得到非 NotFound 的 I/O 错误 ⇒ 如实 Err 上抛（对齐「不静默吞」）。
    assert!(svc.load_from(&dir).is_err());
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn save_then_load_roundtrip_and_overwrite() {
    let svc = WindowStateService::new();
    let dir = scratch("roundtrip");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(WindowStateService::FILE_NAME);
    let s1 = WindowStateData::new(10.0, 20.0, 800.0, 600.0, false);
    svc.save_to(&p, &s1).unwrap();
    assert_eq!(svc.load_from(&p).unwrap(), Some(s1));
    // 覆盖保存：Windows 上 rename 前需删旧文件，该常态路径必须可用。
    let s2 = WindowStateData::new(30.0, 40.0, 1024.0, 768.0, true);
    svc.save_to(&p, &s2).unwrap();
    assert_eq!(svc.load_from(&p).unwrap(), Some(s2));
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn save_carries_schema_version_and_legacy_file_loads() {
    // PR-21：保存带 schema_version；历史文件（无该字段）兼容加载。
    let svc = WindowStateService::new();
    let dir = scratch("schema");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(WindowStateService::FILE_NAME);
    let s = WindowStateData::new(10.0, 20.0, 800.0, 600.0, false);
    svc.save_to(&p, &s).unwrap();
    let raw = fs::read_to_string(&p).unwrap();
    assert!(
        raw.contains("schema_version"),
        "保存后应带 schema_version：{raw}"
    );
    // 历史文件只缺 `schema_version`，其余字段与 `s` 一致 —— 这样才能同时验证
    // 「无版本字段可加载」与「加载后数值不变」，避免用另一组坐标导致断言无意义地失败。
    fs::write(
        &p,
        r#"{"x":10,"y":20,"width":800,"height":600,"isMaximized":false}"#,
    )
    .unwrap();
    assert_eq!(svc.load_from(&p).unwrap(), Some(s));
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn future_schema_version_fails_closed() {
    // PR-21：高于当前 schema 版本的文件不猜测语义；无备份时走默认尺寸。
    let svc = WindowStateService::new();
    let dir = scratch("future");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(WindowStateService::FILE_NAME);
    fs::write(
        &p,
        r#"{"schema_version":99,"x":1,"y":2,"width":800,"height":600,"isMaximized":false}"#,
    )
    .unwrap();
    assert_eq!(svc.load_from(&p).unwrap(), None);
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn non_integer_schema_version_fails_closed() {
    // 第 88 轮审查补强：schema_version 存在但非无符号整数 ⇒ 损坏，不按 v0 混过。
    let svc = WindowStateService::new();
    let dir = scratch("badver");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(WindowStateService::FILE_NAME);
    fs::write(
        &p,
        r#"{"schema_version":"x","x":1,"y":2,"width":800,"height":600,"isMaximized":false}"#,
    )
    .unwrap();
    assert_eq!(svc.load_from(&p).unwrap(), None);
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn corrupt_file_falls_back_to_backup() {
    // PR-21 损坏回退：主文件损坏 ⇒ 回退上一份可用备份 `.bak`。
    let svc = WindowStateService::new();
    let dir = scratch("bak");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(WindowStateService::FILE_NAME);
    let bak = crate::fs_atomic::backup_path(&p);
    let good = WindowStateData::new(30.0, 40.0, 1024.0, 768.0, false);
    svc.save_to(&bak, &good).unwrap();
    fs::write(&p, "{ not json").unwrap();
    assert_eq!(svc.load_from(&p).unwrap(), Some(good));
    let _ = fs::remove_dir_all(&dir);
}
