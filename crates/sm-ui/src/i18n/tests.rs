//! i18n 单测（从 `mod.rs` 外移，保持单文件 ≤200 行）。

use super::table::STRINGS;
use super::*;

#[test]
fn tf_does_not_rescan_inserted_values() {
    // 用户输入含后续占位符字面量时，旧的多趟 replace 会把插入值里的
    // {impact} 二次替换成「高」，造成文案被外部数据篡改。
    let out = tf(
        "startup.meta",
        &[
            ("type", "Registry"),
            ("publisher", "{impact}"),
            ("impact", "高"),
            ("delay", "+0.0s"),
        ],
    );
    assert!(out.contains("{impact}"), "插入值被二次替换：{out}");
    assert!(out.contains("影响高"), "模板自身占位符应被替换：{out}");
}

#[test]
fn keys_are_unique() {
    let mut keys: Vec<&str> = STRINGS.iter().map(|(k, _)| *k).collect();
    keys.sort_unstable();
    let n = keys.len();
    keys.dedup();
    assert_eq!(keys.len(), n, "存在重复 key");
}

#[test]
fn every_entry_has_three_langs() {
    for (k, v) in STRINGS {
        for (i, s) in v.iter().enumerate() {
            assert!(!s.is_empty(), "key {k} 第 {i} 语言为空");
        }
    }
}

#[test]
fn lang_key_roundtrip_and_fallback() {
    for l in Lang::ALL {
        assert_eq!(Lang::from_key(l.key()), Some(l));
    }
    assert_eq!(Lang::from_key("xx-YY"), None);
}

#[test]
fn t_falls_back_to_key_when_missing() {
    assert_eq!(t("no.such.key"), "no.such.key");
    // 已知键：默认语言（简体中文）应返回非 key 文本。
    assert_eq!(t("common.refresh"), "刷新");
}

#[test]
fn tf_replaces_named_placeholders() {
    let s = tf("startup.toggled_on", &[("name", "X")]);
    assert!(s.contains("X") && s.contains("已启用"));
    // 占位符未提供时保留原样（不 panic）。
    assert!(tf("startup.toggled_on", &[]).contains("{name}"));
}

#[test]
fn backend_labels_map_known_values_only() {
    assert_eq!(startup_type_label("registry"), "注册表");
    assert_eq!(impact_label("高"), "高");
    assert_eq!(impact_label("未知等级"), "未知等级");
}
