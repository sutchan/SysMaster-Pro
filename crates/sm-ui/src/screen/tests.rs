//! crates/sm-ui/src/screen/tests.rs — 屏位 id 与反解的互逆性（`--screen=<id>` 深链的契约）。

use super::Screen;

const ALL: [Screen; 10] = [
    Screen::Dashboard,
    Screen::Startup,
    Screen::Settings,
    Screen::DiskCleanup,
    Screen::Memory,
    Screen::Optimize,
    Screen::Process,
    Screen::Network,
    Screen::Logs,
    Screen::Maintenance,
];

#[test]
fn id_and_from_id_are_inverse() {
    for screen in ALL {
        assert_eq!(
            Screen::from_id(screen.id()),
            Some(screen),
            "退化：{screen:?} 的 id `{}` 反解不回来",
            screen.id()
        );
    }
}

#[test]
fn all_ids_are_unique_and_kebab_free() {
    let mut seen: Vec<&str> = Vec::new();
    for screen in ALL {
        let id = screen.id();
        assert!(!seen.contains(&id), "id 重复：{id}");
        // 与 `screen:<id>` / `nav:<id>` / i18n key 同形，不许出现连字符等其他分隔符。
        assert!(
            id.chars().all(|c| c.is_ascii_lowercase() || c == '_'),
            "id `{id}` 只允许小写与下划线（UI 自动化按同形规则定位）"
        );
        seen.push(id);
    }
}

#[test]
fn unknown_or_padded_ids_follow_documented_rules() {
    // 未知 id 必须 None（调用方 fail-closed），不许静默回退到概览。
    assert_eq!(Screen::from_id("bogus"), None);
    assert_eq!(
        Screen::from_id("disk-cleanup"),
        None,
        "旧连字符 id 不算合法"
    );
    assert_eq!(Screen::from_id(""), None);
    // 首尾空白容忍（`--screen= logs ` 这类手输不算错误）。
    assert_eq!(Screen::from_id(" logs "), Some(Screen::Logs));
}

#[test]
fn expert_screens_are_exactly_the_four_expert_ones() {
    let expert: Vec<&str> = ALL
        .iter()
        .filter(|s| s.is_expert())
        .map(|s| s.id())
        .collect();
    assert_eq!(expert, vec!["process", "network", "logs", "maintenance"]);
}
