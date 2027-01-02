//! 系统优化屏单测：状态更新 / 视图构造 / 三态文案（不触发真实采集与清理）。

use super::{pct, score, status_text, Message, State};
use sm_app::{PlatformCall, PlatformCallStatus};
use sm_core::models::cleaner::CleanResult;
use sm_core::models::maintenance::TrimResult;
use sm_core::models::SystemMetric;

fn metric() -> SystemMetric {
    SystemMetric {
        cpu_percent: Some(12.5),
        cpu_core_usages: vec![10.0, 15.0],
        ram_used_gb: Some(4.0),
        ram_total_gb: Some(16.0),
        disk_used_gb: Some(100.0),
        disk_total_gb: Some(500.0),
        health_score: Some(88),
        ..Default::default()
    }
}

fn clean() -> CleanResult {
    CleanResult {
        file_count: 3,
        cleaned_bytes: 2 * 1024 * 1024,
        categories: vec!["%TEMP%".into()],
        message: "已软删至回收站".into(),
    }
}

fn trim() -> TrimResult {
    TrimResult {
        trimmed_count: 5,
        failed_count: 1,
        freed_mb: 12.5,
        message: "已整理".into(),
    }
}

#[test]
fn neutral_state_renders_and_starts_without_values() {
    let state = State::new();
    let _ = state.view();
}

#[test]
fn action_messages_return_tasks_without_touching_state() {
    let mut state = State::new();
    let _ = state.update(Message::RefreshMetrics);
    let _ = state.update(Message::RunClean);
    let _ = state.update(Message::RunTrim);
    let _ = state.view();
}

#[test]
fn loaded_messages_fill_each_block() {
    let mut state = State::new();
    let _ = state.update(Message::MetricsLoaded(Box::new(PlatformCall::ok(metric()))));
    let _ = state.update(Message::CleanLoaded(Box::new(PlatformCall::ok(clean()))));
    let _ = state.update(Message::TrimLoaded(Box::new(PlatformCall::ok(trim()))));
    // 三个 block 走 Some 分支；视图可完整构造即为通过。
    let _ = state.view();
}

#[test]
fn failed_messages_fall_back_to_status_text() {
    let mut state = State::new();
    let _ = state.update(Message::MetricsLoaded(Box::new(PlatformCall::failed(
        "采集失败",
    ))));
    let _ = state.update(Message::CleanLoaded(Box::new(PlatformCall::failed(
        "清理失败",
    ))));
    let _ = state.update(Message::TrimLoaded(Box::new(PlatformCall::failed(
        "整理失败",
    ))));
    let _ = state.view();
}

#[test]
fn pct_and_score_format_or_mark_unavailable() {
    assert_eq!(pct(Some(42.25)), "42.2%");
    assert_eq!(pct(None), crate::i18n::t("common.not_available"));
    assert_eq!(score(Some(77)), "77/100");
    assert_eq!(score(None), crate::i18n::t("common.not_available"));
}

#[test]
fn status_text_covers_all_three_states() {
    assert_eq!(
        status_text(&PlatformCall::<CleanResult>::failed("原因")),
        crate::i18n::tf("common.failed", &[("msg", "原因")])
    );
    let degraded = PlatformCall::fallback(clean(), vec!["clean".to_string()]);
    assert_eq!(
        status_text(&degraded),
        crate::i18n::t("common.degraded_short")
    );
    let ok: PlatformCall<CleanResult> = PlatformCall::ok(clean());
    assert_eq!(status_text(&ok), crate::i18n::t("opt.idle"));
    assert_eq!(ok.status, PlatformCallStatus::Ok);
}
