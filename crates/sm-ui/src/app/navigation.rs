//! 屏位导航与瞬态失效策略（从 `app.rs` 拆分，保持单文件 ≤200 行）。
//!
//! 专家专属屏在简单版下不可达：把校验下沉到屏位的唯一写入点，避免未来
//! 任何非侧栏导航入口绕过约束。切屏 / 切换语言时清理各屏缓存的瞬态，
//! 防止陈旧二次确认与旧语言提示跨屏残留。

use super::App;
use crate::screen::Screen;
use crate::settings::AppMode;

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

/// 清理各屏缓存的瞬态（已翻译提示、二次确认、测速/维护结果）。
pub(super) fn clear_transient(app: &mut App) {
    app.startup.clear_transient();
    app.process.clear_transient();
    app.network.clear_transient();
    app.maintenance.clear_transient();
}
