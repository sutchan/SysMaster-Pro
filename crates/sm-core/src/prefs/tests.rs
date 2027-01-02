//! crates/sm-core/src/prefs/tests.rs v1.8.220
//!
//! `prefs.rs` 的单元测试（200 行门禁外移，模式同 `ping/tests.rs`）。
//! 覆盖：缺失 / 损坏回退、保存加载往返、默认路径，以及 PR-21 的
//! schema_version 迁移、未来版本 fail-closed、损坏回退备份。

use super::*;
use std::fs;

fn scratch(name: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("sm_core_prefs_{name}"));
    let _ = fs::remove_dir_all(&d);
    d
}

#[test]
fn missing_file_yields_none() {
    let store = PrefsStore::new();
    let dir = scratch("missing");
    let r = store
        .load_from(&dir.join(FILE_NAME))
        .expect("读取失败应 Err");
    assert_eq!(r, None);
}

#[test]
fn corrupt_file_yields_none_not_error() {
    let store = PrefsStore::new();
    let dir = scratch("corrupt");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(FILE_NAME);
    fs::write(&p, "{ not json").unwrap();
    assert_eq!(store.load_from(&p).unwrap(), None);
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn save_load_roundtrip_and_overwrite() {
    let store = PrefsStore::new();
    let dir = scratch("roundtrip");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(FILE_NAME);
    let a = UiPrefs {
        mode: "expert".into(),
        theme: "light".into(),
        language: "zh-CN".into(),
    };
    store.save_to(&p, &a).unwrap();
    assert_eq!(store.load_from(&p).unwrap(), Some(a));
    let b = UiPrefs {
        mode: "simple".into(),
        theme: "dark".into(),
        language: "zh-TW".into(),
    };
    store.save_to(&p, &b).unwrap();
    assert_eq!(store.load_from(&p).unwrap(), Some(b));
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn default_path_ends_with_prefs_file() {
    let store = PrefsStore::new();
    if let Some(p) = store.default_path() {
        assert!(p.ends_with(FILE_NAME));
        assert!(p.parent().is_some_and(|d| d.ends_with("Documents")));
    }
}

#[test]
fn legacy_file_without_schema_version_migrates() {
    // PR-21 迁移单测：v0 历史文件（≤ v1.8.218，无 schema_version）无损加载，
    // 保存后补齐 schema_version 字段，再加载回读一致。
    let store = PrefsStore::new();
    let dir = scratch("legacy");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(FILE_NAME);
    fs::write(
        &p,
        r#"{"mode":"expert","theme":"light","language":"zh-TW"}"#,
    )
    .unwrap();
    let loaded = store
        .load_from(&p)
        .unwrap()
        .expect("历史文件（无 schema_version）应可迁移加载");
    assert_eq!(loaded.mode, "expert");
    assert_eq!(loaded.language, "zh-TW");
    store.save_to(&p, &loaded).unwrap();
    let raw = fs::read_to_string(&p).unwrap();
    assert!(
        raw.contains("schema_version"),
        "保存后应补齐 schema_version：{raw}"
    );
    assert_eq!(store.load_from(&p).unwrap(), Some(loaded));
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn future_schema_version_fails_closed() {
    // PR-21：高于当前 schema 版本的文件不猜测语义；无备份时回退默认偏好。
    let store = PrefsStore::new();
    let dir = scratch("future");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(FILE_NAME);
    fs::write(
        &p,
        r#"{"schema_version":99,"mode":"simple","theme":"dark","language":"en"}"#,
    )
    .unwrap();
    assert_eq!(store.load_from(&p).unwrap(), None);
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn non_integer_schema_version_fails_closed() {
    // 第 88 轮审查补强：schema_version 存在但非无符号整数 ⇒ 损坏，不按 v0 混过。
    let store = PrefsStore::new();
    let dir = scratch("badver");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(FILE_NAME);
    fs::write(
        &p,
        r#"{"schema_version":"x","mode":"simple","theme":"dark","language":"en"}"#,
    )
    .unwrap();
    assert_eq!(store.load_from(&p).unwrap(), None);
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn corrupt_file_falls_back_to_backup() {
    // PR-21 损坏回退：主文件损坏 ⇒ 回退上一份可用备份 `.bak`，不丢用户偏好。
    let store = PrefsStore::new();
    let dir = scratch("bak");
    fs::create_dir_all(&dir).unwrap();
    let p = dir.join(FILE_NAME);
    let bak = crate::fs_atomic::backup_path(&p);
    let good = UiPrefs {
        mode: "expert".into(),
        theme: "light".into(),
        language: "en".into(),
    };
    store.save_to(&bak, &good).unwrap();
    fs::write(&p, "{ not json").unwrap();
    assert_eq!(store.load_from(&p).unwrap(), Some(good));
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn concurrent_saves_never_leave_partial_json() {
    let store = PrefsStore::new();
    let dir = scratch("concurrent");
    fs::create_dir_all(&dir).unwrap();
    let path = dir.join(FILE_NAME);
    // 3 线程 × 4 轮：覆盖同进程并发写与「不得出现半截 JSON」。
    // 争用超时（`fs_lock::WAIT_TIMEOUT` 2s，面向双实例真实争用）在带覆盖率插桩的 CI 上
    // 属允许的失败模式——本用例断言的是「任何一次写入失败都不得留下半截文件」，
    // 而不是「高并发下永不失锁」。
    std::thread::scope(|scope| {
        for i in 0..3 {
            let path = path.clone();
            scope.spawn(move || {
                for round in 0..4 {
                    let prefs = UiPrefs {
                        mode: if (i + round) % 2 == 0 {
                            "expert"
                        } else {
                            "simple"
                        }
                        .into(),
                        theme: if i % 2 == 0 { "light" } else { "dark" }.into(),
                        language: "zh-CN".into(),
                    };
                    if let Err(e) = store.save_to(&path, &prefs) {
                        // 只有「锁等待超时」是可接受的失败；其他错误必须暴露。
                        let text = e.to_string();
                        assert!(
                            text.contains("超时") || text.contains("正被另一实例写入"),
                            "并发保存出现非预期失败：{text}"
                        );
                    }
                    let raw = fs::read_to_string(&path).expect("主文件必须可读");
                    let value: serde_json::Value =
                        serde_json::from_str(&raw).expect("不得有半截 JSON");
                    assert_eq!(value["schema_version"], 1);
                }
            });
        }
    });
    assert!(store.load_from(&path).unwrap().is_some());
    let _ = fs::remove_dir_all(&dir);
}
