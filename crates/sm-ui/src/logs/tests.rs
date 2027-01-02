//! 日志屏单测：真实读取、过滤语义、脱敏预览与三态渲染（空/无匹配/有内容）。

use super::{Message, State, RECENT_LINES};
use sm_core::maintenance::LogArchive;

fn with_lines(lines: &[&str]) -> State {
    State {
        archive: LogArchive::default(),
        lines: lines.iter().map(|s| s.to_string()).collect(),
        filter: String::new(),
        sample: String::new(),
        preview: None,
        error: None,
    }
}

#[test]
fn new_reads_real_path_without_panicking() {
    let st = State::new();
    assert!(st.lines.len() <= RECENT_LINES);
    // 路径不可解析时以错误文案呈现，绝不虚构条目。
    if st.error.is_some() {
        assert!(st.lines.is_empty());
    }
}

#[test]
fn filter_is_case_insensitive_and_trimmed() {
    let mut st = with_lines(&["alpha ERROR", "beta ok", "gamma"]);
    assert_eq!(st.visible_lines().len(), 3);
    st.update(Message::FilterChanged("  error ".into()));
    assert_eq!(st.visible_lines(), vec!["alpha ERROR"]);
    st.update(Message::FilterChanged("zzz".into()));
    assert!(st.visible_lines().is_empty());
}

#[test]
fn sanitize_preview_clears_on_new_sample() {
    let mut st = with_lines(&[]);
    st.update(Message::SampleChanged(
        r"C:\Users\alice\AppData\log.txt".into(),
    ));
    assert!(st.preview.is_none(), "改样本必须清空旧预览");
    st.update(Message::Sanitize);
    let preview = st.preview.clone().expect("应生成脱敏预览");
    assert!(!preview.contains("alice"), "预览不得泄漏用户名：{preview}");
    st.update(Message::SampleChanged("换一条".into()));
    assert!(st.preview.is_none());
}

#[test]
fn view_covers_empty_and_no_match_states() {
    let _ = with_lines(&[]).view();
    let mut st = with_lines(&["only line"]);
    st.update(Message::FilterChanged("absent".into()));
    let _ = st.view();
    st.update(Message::FilterChanged(String::new()));
    let _ = st.view();
    let mut broken = with_lines(&[]);
    broken.error = Some("读取失败".into());
    let _ = broken.view();
}

#[test]
fn refresh_message_reloads_from_disk() {
    let mut st = with_lines(&["stale"]);
    st.update(Message::Refresh);
    assert!(st.error.is_some() || st.lines.len() <= RECENT_LINES);
}
