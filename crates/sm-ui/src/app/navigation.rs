//! 屏位导航与瞬态失效策略（从 `app.rs` 拆分，保持单文件 ≤200 行）。
//!
//! 专家专属屏在简单版下不可达：把校验下沉到屏位的唯一写入点，避免未来
//! 任何非侧栏导航入口（如键盘快捷键）绕过约束。切屏 / 切换语言时清理各屏
//! 缓存的瞬态，防止陈旧二次确认与旧语言提示跨屏残留。
//!
//! PR-30：`cycle()` 供键盘导航使用，屏位顺序与侧栏视觉顺序一致；
//! `cycle_target()` 为纯函数，单测无需构造 `App`（不触碰用户目录）。

use super::App;
use crate::screen::Screen;
use crate::settings::AppMode;

/// 简单版可见屏位（侧栏顺序）。
const SIMPLE_SCREENS: [Screen; 6] = [
    Screen::Dashboard,
    Screen::Startup,
    Screen::Memory,
    Screen::DiskCleanup,
    Screen::Optimize,
    Screen::Settings,
];

/// 专家版可见屏位（在简单版顺序之后追加专家屏）。
const EXPERT_SCREENS: [Screen; 10] = [
    Screen::Dashboard,
    Screen::Startup,
    Screen::Memory,
    Screen::DiskCleanup,
    Screen::Optimize,
    Screen::Settings,
    Screen::Process,
    Screen::Network,
    Screen::Logs,
    Screen::Maintenance,
];

/// 导航到目标屏位；简单版下专家屏钳制回概览。
pub(super) fn navigate(app: &mut App, target: Screen) {
    let next = if app.mode == AppMode::Simple && target.is_expert() {
        Screen::Dashboard
    } else {
        target
    };
    if next != app.screen {
        clear_transient(app);
    }
    app.screen = next;
}

/// 按 `delta`（±1）在当前模式的可见屏位间循环切换（键盘导航）。
pub(super) fn cycle(app: &mut App, delta: i32) {
    let target = cycle_target(app.mode, app.screen, delta);
    navigate(app, target);
}

/// 纯逻辑：取 `current` 在可见列表中的相邻屏位（首尾环绕）。
fn cycle_target(mode: AppMode, current: Screen, delta: i32) -> Screen {
    let screens: &[Screen] = match mode {
        AppMode::Simple => &SIMPLE_SCREENS,
        AppMode::Expert => &EXPERT_SCREENS,
    };
    let pos = screens.iter().position(|s| *s == current).unwrap_or(0) as i32;
    let len = screens.len() as i32;
    let next = (pos + delta).rem_euclid(len) as usize;
    screens[next]
}

/// 清理各屏缓存的瞬态（已翻译提示、二次确认、测速/维护结果）。
pub(super) fn clear_transient(app: &mut App) {
    app.startup.clear_transient();
    app.process.clear_transient();
    app.network.clear_transient();
    app.maintenance.clear_transient();
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn simple_mode_cycles_and_wraps() {
        assert_eq!(
            cycle_target(AppMode::Simple, Screen::Dashboard, 1),
            Screen::Startup
        );
        assert_eq!(
            cycle_target(AppMode::Simple, Screen::Settings, 1),
            Screen::Dashboard
        );
        assert_eq!(
            cycle_target(AppMode::Simple, Screen::Dashboard, -1),
            Screen::Settings
        );
    }

    #[test]
    fn expert_mode_reaches_all_ten_screens() {
        assert_eq!(
            cycle_target(AppMode::Expert, Screen::Settings, 1),
            Screen::Process
        );
        assert_eq!(
            cycle_target(AppMode::Expert, Screen::Process, -1),
            Screen::Settings
        );
        assert_eq!(
            cycle_target(AppMode::Expert, Screen::Maintenance, 1),
            Screen::Dashboard
        );
    }

    #[test]
    fn simple_mode_excludes_expert_screens() {
        // 简单版列表里不存在专家屏 ⇒ 从 Settings 前进回到 Dashboard。
        let next = cycle_target(AppMode::Simple, Screen::Settings, 1);
        assert!(!next.is_expert());
        assert_eq!(next, Screen::Dashboard);
    }
}
