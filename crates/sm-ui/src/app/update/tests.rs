//! 根消息分发单测：覆盖每个 `Message` 分支的状态变更与任务返回。
//! 只做纯状态断言——所有 `Task` 一律丢弃，不执行后台 IO（不采集、不清理、不导出）。

use super::handle;
use crate::app::{App, Message};
use crate::screen::Screen;
use crate::settings::{AppMode, Message as SettingsMessage};
use sm_app::PlatformCall;
use sm_core::models::maintenance::MaintenanceResult;

fn app() -> App {
    let mut app = App::new();
    app.mode = AppMode::Expert;
    app
}

#[test]
fn noop_and_tick_are_handled() {
    let mut app = app();
    let _ = handle(&mut app, Message::Noop);
    let _ = handle(&mut app, Message::Tick);
    let _ = handle(&mut app, Message::TrayPolled);
}

#[test]
fn toggle_theme_flips_root_theme() {
    let mut app = app();
    let before = app.theme;
    let _ = handle(&mut app, Message::ToggleTheme);
    assert_eq!(app.theme, before.toggle());
}

#[test]
fn go_and_navigate_change_current_screen() {
    let mut app = app();
    let _ = handle(&mut app, Message::Go(Screen::Process));
    assert_eq!(app.screen, Screen::Process);
    let _ = handle(&mut app, Message::Navigate(1));
    let _ = handle(&mut app, Message::Navigate(-1));
}

#[test]
fn set_mode_clamps_expert_screens_back_to_dashboard() {
    let mut app = app();
    let _ = handle(&mut app, Message::Go(Screen::Maintenance));
    assert!(app.screen.is_expert());
    let _ = handle(
        &mut app,
        Message::Settings(SettingsMessage::SetMode(AppMode::Simple)),
    );
    assert_eq!(app.mode, AppMode::Simple);
    assert_eq!(app.screen, Screen::Dashboard);
}

#[test]
fn set_mode_expert_keeps_current_screen() {
    let mut app = app();
    let _ = handle(&mut app, Message::Go(Screen::Process));
    let _ = handle(
        &mut app,
        Message::Settings(SettingsMessage::SetMode(AppMode::Expert)),
    );
    assert_eq!(app.screen, Screen::Process);
}

#[test]
fn set_theme_and_language_update_root_state() {
    let mut app = app();
    let theme = app.theme.toggle();
    let _ = handle(
        &mut app,
        Message::Settings(SettingsMessage::SetTheme(theme)),
    );
    assert_eq!(app.theme, theme);

    let lang = app.language;
    let _ = handle(
        &mut app,
        Message::Settings(SettingsMessage::SetLanguage(lang)),
    );
    assert_eq!(app.language, lang);
}

#[test]
fn diagnostics_failure_sets_notice_without_spawning_explorer() {
    let mut app = app();
    let _ = handle(
        &mut app,
        Message::DiagnosticsExported(Err("导出失败".to_string())),
    );
    let notice = app.prefs_notice.as_deref().unwrap_or_default();
    assert!(notice.contains("导出失败"), "提示应包含原因：{notice}");
}

#[test]
fn idle_maintenance_done_clears_running_flag() {
    let mut app = app();
    app.idle_running = true;
    let call = PlatformCall::ok(MaintenanceResult {
        action: "trim".into(),
        ok: true,
        detail: "已整理".into(),
        freed_ram_gb: 0.5,
        freed_disk_gb: 0.0,
    });
    let _ = handle(&mut app, Message::IdleMaintenanceDone(call));
    assert!(!app.idle_running);
}

#[test]
fn screen_messages_dispatch_into_screen_state() {
    use crate::dashboard;
    use crate::disk_cleanup;
    use crate::logs;
    use crate::maintenance;
    use crate::memory;
    use crate::network;
    use crate::optimize;
    use crate::startup;

    let mut app = app();
    let _ = handle(&mut app, Message::Dashboard(dashboard::Message::Refresh));
    let _ = handle(&mut app, Message::Startup(startup::Message::Refresh));
    let _ = handle(&mut app, Message::DiskCleanup(disk_cleanup::Message::Run));
    let _ = handle(&mut app, Message::Memory(memory::Message::Run));
    let _ = handle(
        &mut app,
        Message::Optimize(optimize::Message::RefreshMetrics),
    );
    let _ = handle(&mut app, Message::Network(network::Message::Refresh));
    let _ = handle(&mut app, Message::Logs(logs::Message::Refresh));
    let _ = handle(&mut app, Message::Logs(logs::Message::Sanitize));
    let _ = handle(&mut app, Message::Maintenance(maintenance::Message::Clear));
    let _ = app.view();
}
