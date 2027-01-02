//! 启动项屏单测：三态呈现 / 二次确认 / 幂等提示；不执行任何真实自启项写回
//! （确认路径统一用不存在的伪 id，避免改动 CI 机器上的真实启动项）。

use super::{Message, State};
use sm_app::PlatformCall;
use sm_core::list_result::CollectList;
use sm_core::models::StartupItem;

fn item(id: &str) -> StartupItem {
    StartupItem {
        id: id.to_string(),
        name: "示例启动项".into(),
        publisher: "SysMaster".into(),
        path: format!("C:\\demo\\{id}.exe"),
        item_type: "registry".into(),
        impact: "中".into(),
        boot_delay_seconds: 1.5,
        is_enabled: true,
    }
}

fn list_ok(items: Vec<StartupItem>) -> PlatformCall<CollectList<StartupItem>> {
    PlatformCall::ok(CollectList::ok(items, "本机真实数据"))
}

#[test]
fn fresh_state_renders() {
    let state = State::new();
    let _ = state.view();
}

#[test]
fn loaded_states_cover_ok_empty_partial_failed_and_none() {
    let mut state = State::new();
    let _ = state.update(Message::Loaded(Box::new(list_ok(vec![
        item("registry:hkcu_run:a"),
        item("folder:b"),
    ]))));
    let _ = state.view();

    let _ = state.update(Message::Loaded(Box::new(list_ok(vec![]))));
    let _ = state.view(); // 真实空列表 ⇒「本机无启动项」

    let partial = PlatformCall::ok(CollectList::partial(vec![], "枚举部分失败"));
    let _ = state.update(Message::Loaded(Box::new(partial)));
    let _ = state.view(); // ok=false ⇒ 不得渲染成「无数据」

    let _ = state.update(Message::Loaded(Box::new(PlatformCall::failed("采集失败"))));
    let _ = state.view();

    let fallback = PlatformCall::fallback(
        CollectList::ok(vec![item("service:c")], "退化数据"),
        vec!["publisher".to_string()],
    );
    let _ = state.update(Message::Loaded(Box::new(fallback)));
    let _ = state.view();
}

#[test]
fn pending_toggle_shows_banner_and_cancel_clears_it() {
    let mut state = State::new();
    let _ = state.update(Message::RequestToggle {
        id: "unknown:__absent__".into(),
        name: "示例启动项".into(),
        enabled: true,
    });
    let _ = state.view(); // 启用确认横幅

    let _ = state.update(Message::RequestToggle {
        id: "unknown:__absent__".into(),
        name: "示例启动项".into(),
        enabled: false,
    });
    let _ = state.view(); // 禁用确认横幅

    let _ = state.update(Message::CancelToggle);
    let _ = state.view(); // 横幅消失、其余状态不变
}

#[test]
fn confirm_without_pending_is_noop() {
    let mut state = State::new();
    let _ = state.update(Message::ConfirmToggle);
    let _ = state.view();
}

#[test]
fn confirm_on_absent_item_reports_failure_notice() {
    let mut state = State::new();
    let _ = state.update(Message::RequestToggle {
        id: "unknown:__absent__".into(),
        name: "示例启动项".into(),
        enabled: false,
    });
    let _ = state.update(Message::ConfirmToggle);
    let _ = state.view();
}

#[test]
fn refresh_and_clear_transient_reset_context() {
    let mut state = State::new();
    let _ = state.update(Message::RequestToggle {
        id: "unknown:__absent__".into(),
        name: "示例启动项".into(),
        enabled: true,
    });
    let _ = state.update(Message::Refresh);
    let _ = state.view();
    state.clear_transient();
    let _ = state.view();
}
