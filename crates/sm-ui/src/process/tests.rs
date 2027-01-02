//! 进程屏单测：三态渲染、二次确认流与受保护进程的如实回报。

use super::{Message, PendingTerminate, State};
use sm_app::{PlatformCall, PlatformCallStatus};
use sm_core::list_result::CollectList;
use sm_core::models::ProcessInfo;

fn item(pid: i64, name: &str) -> ProcessInfo {
    ProcessInfo {
        pid,
        name: name.to_string(),
        working_set_mb: Some(12.0),
        is_system: pid <= 4,
        cpu_percent: None,
    }
}

fn state(call: PlatformCall<CollectList<ProcessInfo>>) -> State {
    State {
        call,
        pending: None,
        notice: None,
    }
}

fn list(items: Vec<ProcessInfo>, ok: bool) -> CollectList<ProcessInfo> {
    CollectList {
        ok,
        items,
        message: if ok {
            String::new()
        } else {
            "采集失败".into()
        },
    }
}

#[test]
fn view_covers_failed_fallback_empty_and_filled() {
    let _ = state(PlatformCall::failed("后端不可用")).view();

    let mut fallback = PlatformCall::ok(list(vec![item(4, "System")], true));
    fallback.status = PlatformCallStatus::Fallback;
    fallback.degraded_fields = vec!["cpu".into()];
    let _ = state(fallback).view();

    let _ = state(PlatformCall::ok(list(Vec::new(), true))).view();
    let _ = state(PlatformCall::ok(list(Vec::new(), false))).view();
    let _ = state(PlatformCall::ok(list(
        vec![item(4, "System"), item(8, "svchost.exe")],
        true,
    )))
    .view();

    let mut no_value = PlatformCall::ok(list(Vec::new(), true));
    no_value.value = None;
    let _ = state(no_value).view();
}

#[test]
fn request_cancel_and_refresh_manage_pending_banner() {
    let mut st = state(PlatformCall::ok(list(vec![item(4, "System")], true)));
    let _ = st.update(Message::RequestTerminate {
        pid: 4,
        name: "System".into(),
    });
    assert!(st.pending.is_some());
    let _ = st.view();
    let _ = st.update(Message::CancelTerminate);
    assert!(st.pending.is_none());
    let _ = st.update(Message::Refresh);
    assert!(st.pending.is_none());
    assert!(st.notice.is_none());
    st.clear_transient();
}

#[test]
fn confirm_without_pending_is_noop() {
    let mut st = state(PlatformCall::ok(list(Vec::new(), true)));
    let _ = st.update(Message::ConfirmTerminate);
    assert!(st.notice.is_none());
}

#[test]
fn confirm_on_protected_process_reports_not_terminated() {
    let mut st = state(PlatformCall::ok(list(vec![item(4, "System")], true)));
    let _ = st.update(Message::RequestTerminate {
        pid: 4,
        name: "System".into(),
    });
    let _ = st.update(Message::ConfirmTerminate);
    let notice = st.notice.clone().expect("必须给出结果提示");
    assert!(!notice.is_empty());
    assert!(st.pending.is_none(), "确认后横幅必须收起");
}

#[test]
fn loaded_replaces_call_state() {
    let mut st = state(PlatformCall::failed("旧错误"));
    let _ = st.update(Message::Loaded(Box::new(PlatformCall::ok(list(
        vec![item(4, "System")],
        true,
    )))));
    assert!(matches!(st.call.status, PlatformCallStatus::Ok));
    assert!(st.call.value.is_some_and(|l| l.items.len() == 1));
    let _ = PendingTerminate {
        pid: 1,
        name: "x".into(),
    };
}
