//! crates/sm-ui/src/nav.rs v1.8.211 — 侧边栏导航（主题令牌配色 + 稳定元素标识）
//!
//! F-3（v1.8.203）：当前屏标记由旧实现的 `> ` 文本前缀改为**主题令牌强调色**
//! （`theme.rs` 的 `nav_active_style` / `nav_idle_style`），亮暗双主题一致，
//! 且不再把状态只编码在文本里。
//!
//! 专家版屏（进程 / 网络 / 日志 / 维护）仅在专家模式出现；消息类型为 `Screen`，
//! 由根 `main.rs` 映射为根消息。

use iced::widget::{button, column, container, text, tooltip, tooltip::Position, Space};
use iced::{Element, Length};

use crate::i18n::t;
use crate::screen::Screen;
use crate::settings::AppMode;
use crate::theme::AppTheme;

/// 侧边栏导航。
pub fn sidebar<'a>(mode: AppMode, theme: AppTheme, current: Screen) -> Element<'a, Screen> {
    let mut col = column![text("SysMaster-Pro").size(22.0), Space::new().height(16.0),];

    for s in [
        Screen::Dashboard,
        Screen::Startup,
        Screen::Memory,
        Screen::DiskCleanup,
        Screen::Optimize,
        Screen::Settings,
    ] {
        col = col.push(nav_button(s, current, theme));
    }

    if mode == AppMode::Expert {
        col = col
            .push(Space::new().height(12.0))
            .push(text(t("nav.expert_section")).size(12.0));
        for s in [
            Screen::Process,
            Screen::Network,
            Screen::Logs,
            Screen::Maintenance,
        ] {
            col = col.push(nav_button(s, current, theme));
        }
    } else {
        col = col
            .push(Space::new().height(12.0))
            .push(text(t("nav.more_in_expert")).size(12.0));
    }

    container(col.spacing(8.0).padding(12.0).width(Length::Fixed(220.0)))
        .id("nav:sidebar")
        .height(Length::Fill)
        .into()
}

/// 单个导航按钮：选中态用主题令牌强调色；`Tooltip` 文本作为稳定元素标识。
fn nav_button<'a>(target: Screen, current: Screen, theme: AppTheme) -> Element<'a, Screen> {
    let active = current == target;
    tooltip(
        button(target.title())
            .width(Length::Fill)
            .on_press(target)
            .style(move |_, _| {
                if active {
                    theme.nav_active_style()
                } else {
                    theme.nav_idle_style()
                }
            }),
        text(format!("nav:{}", target.id())),
        Position::Bottom,
    )
    .into()
}
