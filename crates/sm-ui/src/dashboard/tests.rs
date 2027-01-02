//! 仪表盘单测：缺测不兜底、三态文案、装载回传。

use super::{gb_pair, ghz, mbs, pct, score, Message, State};
use sm_app::{PlatformCall, PlatformCallStatus};
use sm_core::models::SystemMetric;

fn metric(values: bool) -> SystemMetric {
    let v = |x: f64| values.then_some(x);
    SystemMetric {
        cpu_percent: v(12.5),
        cpu_temp: None,
        cpu_freq_ghz: v(3.456),
        cpu_core_usages: Vec::new(),
        ram_used_gb: v(8.0),
        ram_total_gb: v(32.0),
        gpu_percent: None,
        gpu_temp: None,
        vram_used_gb: None,
        vram_total_gb: None,
        disk_used_gb: v(100.0),
        disk_total_gb: v(512.0),
        net_download_mbs: v(1.25),
        net_upload_mbs: v(0.5),
        ping_ms: None,
        health_score: values.then_some(88),
    }
}

#[test]
fn formatters_never_fake_zero_for_missing_values() {
    let na = crate::i18n::t("common.not_available");
    assert_eq!(pct(Some(12.34)), "12.3%");
    assert_eq!(pct(None), na);
    assert_eq!(mbs(Some(2.5)), "2.5 MB/s");
    assert_eq!(mbs(None), na);
    assert_eq!(ghz(Some(3.456)), "3.46 GHz");
    assert_eq!(ghz(None), na);
    assert_eq!(gb_pair(Some(1.0), Some(2.0)), "1.0 / 2.0 GB");
    assert_eq!(gb_pair(Some(1.0), None), na);
    assert_eq!(gb_pair(None, Some(2.0)), na);
    assert_eq!(score(Some(88)), "88/100");
    assert_eq!(score(None), na);
}

#[test]
fn view_renders_metric_grid_and_missing_fields() {
    let _ = State {
        call: PlatformCall::ok(metric(true)),
    }
    .view();
    let _ = State {
        call: PlatformCall::ok(metric(false)),
    }
    .view();
}

#[test]
fn status_text_covers_three_states_and_loaded_updates() {
    let mut st = State {
        call: PlatformCall::failed("后端不可用"),
    };
    let _ = st.view();
    assert!(st.status_text().contains("后端不可用"));

    let mut fallback = PlatformCall::ok(metric(true));
    fallback.status = PlatformCallStatus::Fallback;
    let st2 = State { call: fallback };
    let _ = st2.view();
    assert_eq!(st2.status_text(), crate::i18n::t("common.degraded_short"));

    let mut ok = PlatformCall::ok(metric(true));
    ok.value = None;
    let st3 = State { call: ok };
    let _ = st3.view();
    assert_eq!(st3.status_text(), crate::i18n::t("dash.no_data"));

    let _ = st.update(Message::Loaded(Box::new(PlatformCall::ok(metric(true)))));
    assert!(st.call.value.is_some());
    let _ = st.update(Message::Refresh);
}
