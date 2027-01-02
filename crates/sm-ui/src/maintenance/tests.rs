//! 维护屏单测：结果三态渲染、瞬态清理、后台结果回传与日志口径。

use super::{Message, State};
use sm_app::PlatformCall;
use sm_core::models::MaintenanceResult;

fn result(action: &str, ok: bool, detail: &str) -> MaintenanceResult {
    MaintenanceResult {
        action: action.to_string(),
        ok,
        detail: detail.to_string(),
        freed_ram_gb: 0.5,
        freed_disk_gb: 1.25,
    }
}

#[test]
fn new_state_is_idle_and_clear_resets() {
    let mut st = State::new();
    assert!(st.result.is_none());
    let _ = st.view();
    st.apply_result(PlatformCall::ok(result("clean_junk", true, "已清理 3 项")));
    assert!(st.result.is_some());
    let _ = st.update(Message::Clear);
    assert!(st.result.is_none(), "Clear 必须清空结果");
}

#[test]
fn view_renders_failed_partial_and_no_data() {
    let mut st = State::new();
    st.apply_result(PlatformCall::failed("采集失败"));
    let _ = st.view();

    st.apply_result(PlatformCall::ok(result(
        "trim_memory",
        false,
        "部分进程拒绝",
    )));
    let _ = st.view();

    st.apply_result(PlatformCall::ok(result("clean_junk", true, "全部成功")));
    let _ = st.view();

    // ok 状态但无数据：必须显示「无数据」而不是编造结果。
    st.result = Some(PlatformCall {
        status: sm_app::PlatformCallStatus::Ok,
        value: None,
        message: String::new(),
        degraded_fields: Vec::new(),
    });
    let _ = st.view();
}

#[test]
fn done_message_stores_boxed_call_and_logs() {
    let mut st = State::new();
    let _ = st.update(Message::Done(Box::new(PlatformCall::ok(result(
        "clean_junk",
        true,
        "done",
    )))));
    assert!(st.result.as_ref().is_some_and(|c| c.value.is_some()));
    st.clear_transient();
    assert!(st.result.is_none());
}

#[test]
fn run_messages_return_tasks_without_blocking() {
    let mut st = State::new();
    let _ = st.update(Message::RunCleanJunk);
    let _ = st.update(Message::RunTrimMemory);
    let _ = st.update(Message::Clear);
    assert!(st.result.is_none());
}
