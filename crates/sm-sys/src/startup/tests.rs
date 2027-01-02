//! 自启项编排单测：id 校验边界（越权写一律拒绝）、宽字符转换，以及只读四源枚举。
//! ⚠️ 只调用**会被校验拦下**的非法 id；合法 id 的写回不在单测里执行（会改动真实自启项）。

use super::{list_startup_items, toggle_startup_item, utf16_to_string, wide};

#[test]
fn wide_appends_null_terminator() {
    let w = wide("AB");
    assert_eq!(w, vec![0x41, 0x42, 0x00]);
}

#[test]
fn utf16_to_string_strips_trailing_nul() {
    let buf: Vec<u16> = "C:\\demo\\app.exe\0".encode_utf16().collect();
    let len_bytes = (buf.len() * 2) as u32;
    assert_eq!(utf16_to_string(&buf, len_bytes), "C:\\demo\\app.exe");
}

#[test]
fn utf16_to_string_clamps_overlong_length() {
    let buf: Vec<u16> = "ab\0".encode_utf16().collect();
    // 长度远超缓冲：按缓冲长度截断，不越界读。
    assert_eq!(utf16_to_string(&buf, 4096), "ab");
}

#[test]
fn reject_ids_without_hive_prefix_or_with_illegal_chars() {
    for id in [
        "reg:NoBackslash",
        "reg:\\value",
        "reg:HKCU\\",
        "reg:HKCU\\..\\evil",
        "reg:HKCU\\bad\\name",
        "reg:HKCU\\bad/name",
        "reg:HKCU\\bad:name",
    ] {
        let r = toggle_startup_item(id, false);
        assert!(!r.ok, "应拒绝：{id}");
        assert!(!r.message.is_empty(), "必须给出原因：{id}");
    }
}

#[test]
fn reject_service_and_folder_ids_with_traversal() {
    for id in [
        "svc:..\\evil",
        "svc:bad/name",
        "svc:bad:name",
        "lnk:..\\evil",
        "lnk:bad/name",
        "lnk:no-scope",
        "lnk::name",
        "lnk:user:",
    ] {
        let r = toggle_startup_item(id, true);
        assert!(!r.ok, "应拒绝：{id}");
    }
}

#[test]
fn reject_task_and_unknown_ids() {
    for id in ["task:..\\..\\evil", "notatype:x"] {
        let r = toggle_startup_item(id, false);
        assert!(!r.ok, "应拒绝：{id}");
    }
}

#[test]
fn list_startup_items_reports_real_counts() {
    let first = list_startup_items();
    assert!(first.ok, "四源枚举应成功：{}", first.message);
    assert!(first.message.starts_with("本机自启项：共 "));
    assert!(first.message.contains("计划任务"));
    // 二次枚举结果应稳定（只读，不应自我改写）。
    let second = list_startup_items();
    assert_eq!(first.items.len(), second.items.len(), "枚举条数应稳定");
}
