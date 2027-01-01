//! PR-14：10 屏视图构造与导航消息回归（真实 GPU 渲染冒烟由 CI 脚本负责）。

use super::{App, Message};
use crate::screen::Screen;
use crate::settings::AppMode;

const SCREENS: [Screen; 10] = [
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
fn every_screen_builds_view_and_accepts_navigation_message() {
    let mut app = App::new();
    app.mode = AppMode::Expert;
    for screen in SCREENS {
        let _ = app.update(Message::Go(screen));
        assert_eq!(app.screen, screen, "navigation failed for {screen:?}");
        assert!(!screen.title().is_empty());
        assert!(!screen.id().is_empty());
        // 验证视图树可完整构造；真实光栅化与窗口生存期另由启动冒烟覆盖。
        let _ = app.view();
    }
}

#[test]
fn simple_mode_clamps_every_expert_screen_to_dashboard() {
    let mut app = App::new();
    app.mode = AppMode::Simple;
    for screen in SCREENS.into_iter().filter(|s| s.is_expert()) {
        let _ = app.update(Message::Go(screen));
        assert_eq!(app.screen, Screen::Dashboard);
    }
}
