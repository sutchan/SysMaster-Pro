//! 日志脱敏与归档索引单测（从 `log.rs` 外移，保持单文件 ≤200 行）。

use super::*;

#[test]
fn total_size_saturates_instead_of_overflowing() {
    let a = LogArchive::from_entries(vec![
        ArchivedLog {
            name: "a".into(),
            created_at: "d".into(),
            size_bytes: u64::MAX,
        },
        ArchivedLog {
            name: "b".into(),
            created_at: "d".into(),
            size_bytes: 1,
        },
    ]);
    assert_eq!(a.total_size_bytes(), u64::MAX);
}

#[test]
fn redaction_consumes_padding_and_preserves_case() {
    let token = "QWxhZGRpbjpvcGVuIHNlc2FtZTEyMw==";
    let out = LogManager::sanitize_line(&format!("auth={token}"));
    assert!(!out.contains("=="), "base64 padding 不应残留：{out}");
    let lower = r"c:\users\alice\x.log";
    let out = LogManager::sanitize_line(lower);
    assert!(
        out.starts_with(r"c:\users\"),
        "脱敏不应改写非敏感文本大小写：{out}"
    );
}

#[test]
fn redacts_windows_user_directory() {
    let out = LogManager::sanitize_line(r"path=C:\Users\Alice\AppData\x.log");
    assert!(out.contains(r"C:\Users\***"));
    assert!(!out.contains("Alice"));
    assert!(LogManager::contains_sensitive(
        r"path=C:\Users\Alice\AppData\x.log"
    ));
}

#[test]
fn redacts_forward_slash_user_dir() {
    let out = LogManager::sanitize_line("home=/Users/bob/data");
    assert!(out.contains("/Users/***"));
    assert!(!out.contains("bob"));
}

#[test]
fn redacts_long_base64_like_token() {
    let token = "QWxhZGRpbjpvcGVuIHNlc2FtZTEyMw=="; // ≥24 base64 字符
    let out = LogManager::sanitize_line(&format!("auth={token}"));
    assert!(out.contains("<REDACTED>"));
    assert!(!out.contains(token));
}

#[test]
fn short_tokens_and_plain_text_untouched() {
    let line = "pid=1234 cpu=12% ok=true";
    assert!(!LogManager::contains_sensitive(line));
    assert_eq!(LogManager::sanitize_line(line), line);
}

#[test]
fn archive_is_read_only_index_and_totals() {
    let a = LogArchive::from_entries(vec![
        ArchivedLog {
            name: "2026-10.log".into(),
            created_at: "2026-10-17".into(),
            size_bytes: 100,
        },
        ArchivedLog {
            name: "2026-09.log".into(),
            created_at: "2026-09-30".into(),
            size_bytes: 250,
        },
    ]);
    assert_eq!(a.len(), 2);
    assert!(!a.is_empty());
    assert_eq!(a.total_size_bytes(), 350);
    assert_eq!(a.entries()[0].name, "2026-10.log");
    assert!(LogArchive::default().is_empty());
}
