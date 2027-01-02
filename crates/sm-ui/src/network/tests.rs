//! 网络屏单测：目标校验、测速三态、连接列表三态（不发起真实测速与枚举）。

use super::{Message, State};
use sm_app::PlatformCall;
use sm_core::list_result::CollectList;
use sm_core::models::{LatencyResult, NetworkConnection};

fn conn() -> NetworkConnection {
    NetworkConnection {
        protocol: "TCP".into(),
        local_address: "127.0.0.1:8080".into(),
        remote_address: "1.1.1.1:443".into(),
        state: "ESTABLISHED".into(),
        process_name: "demo.exe".into(),
        pid: 4321,
    }
}

fn latency(ping: Option<i64>) -> LatencyResult {
    LatencyResult {
        target: "example.com".into(),
        ping_ms: ping,
        message: "测速完成".into(),
    }
}

#[test]
fn fresh_state_renders() {
    let state = State::new();
    let _ = state.view();
    assert!(state.target.is_empty());
    assert!(state.latency.is_none());
}

#[test]
fn empty_target_fails_locally_without_probe() {
    let mut state = State::new();
    let _ = state.update(Message::TargetChanged("   ".into()));
    let _ = state.update(Message::ProbeLatency);
    let _ = state.view();
    let probe = state.latency.as_ref().expect("空目标应写入失败原因");
    assert_eq!(probe.status, sm_app::PlatformCallStatus::Failed);
}

#[test]
fn target_change_clears_stale_latency() {
    let mut state = State::new();
    let _ = state.update(Message::ProbeLoaded(PlatformCall::ok(latency(Some(12)))));
    assert!(state.latency.is_some());
    let _ = state.update(Message::TargetChanged("1.1.1.1".into()));
    assert!(state.latency.is_none(), "目标变更后旧测速必须失效");
}

#[test]
fn latency_view_covers_measured_unmeasured_failed_and_empty() {
    let mut state = State::new();
    let _ = state.update(Message::ProbeLoaded(PlatformCall::ok(latency(Some(12)))));
    let _ = state.view();
    let _ = state.update(Message::ProbeLoaded(PlatformCall::ok(latency(None))));
    let _ = state.view();
    let _ = state.update(Message::ProbeLoaded(PlatformCall::failed("目标非法")));
    let _ = state.view();
    let _ = state.update(Message::ProbeLoaded(PlatformCall::neutral()));
    let _ = state.view();
}

#[test]
fn connection_list_covers_ok_empty_partial_failed_and_none() {
    let mut state = State::new();
    let _ = state.update(Message::Loaded(PlatformCall::ok(CollectList::ok(
        vec![conn()],
        "本机真实数据",
    ))));
    let _ = state.view();
    let _ = state.update(Message::Loaded(PlatformCall::ok(CollectList::ok(
        vec![],
        "本机无连接",
    ))));
    let _ = state.view();
    let _ = state.update(Message::Loaded(PlatformCall::ok(CollectList::partial(
        vec![],
        "枚举部分失败",
    ))));
    let _ = state.view();
    let _ = state.update(Message::Loaded(PlatformCall::failed("枚举失败")));
    let _ = state.view();
    state.clear_transient();
    let _ = state.view();
    let _ = state.update(Message::Refresh);
    let _ = state.view();
}
