//! crates/sm-ui/src/settings.rs — P1：设置屏（界面模式 + 主题）
//!
//! 偏好（模式/主题）由根 Model `App` 持有，本屏**不自持状态**，只渲染并发出消息，
//! 避免 App 与屏内状态双向同步。模式切换决定侧边栏可见屏幕（简单版 6 屏 /
//! 专家版 4 屏，见 openspec 与 prototype）。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Element, Length};

use crate::theme::AppTheme;

/// 应用模式：简单版 / 专家版（两套信息密度，openspec 既定）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AppMode {
    Simple,
    Expert,
}

#[derive(Debug, Clone)]
pub enum Message {
    SetMode(AppMode),
    SetTheme(AppTheme),
}

/// 设置屏：偏好由根 Model 传入，本屏仅渲染 + 发消息。
pub fn view(mode: AppMode, theme: AppTheme) -> Element<'static, Message> {
    let mode_row = row![
        text("界面模式").size(14u16),
        Space::with_width(Length::Fill),
        choice_button("简单版", AppMode::Simple, mode, Message::SetMode),
        choice_button("专家版", AppMode::Expert, mode, Message::SetMode),
    ]
    .align_y(iced::Alignment::Center)
    .spacing(10u16);

    let theme_row = row![
        text("主题").size(14u16),
        Space::with_width(Length::Fill),
        choice_button("亮色", AppTheme::Light, theme, Message::SetTheme),
        choice_button("暗色", AppTheme::Dark, theme, Message::SetTheme),
    ]
    .align_y(iced::Alignment::Center)
    .spacing(10u16);

    container(
        column![
            text("设置").size(18u16),
            Space::with_height(12u16),
            mode_row,
            theme_row,
            Space::with_height(12u16),
            text("模式切换后侧边栏显示对应屏幕；专家版屏幕 P2 逐屏接入。").size(12u16),
        ]
        .spacing(8u16),
    )
    .width(Length::Fill)
    .into()
}

/// 通用二选一按钮：当前选中项以 `>` 前缀标记（自定义令牌配色留待 P1 后续）。
fn choice_button<'a, T: Copy + PartialEq>(
    label: &'a str,
    target: T,
    current: T,
    to_message: fn(T) -> Message,
) -> Element<'a, Message> {
    let label = if current == target {
        format!("> {label}")
    } else {
        label.to_string()
    };
    button(label).on_press(to_message(target)).into()
}
