//! crates/sm-ui/src/settings.rs v1.8.204 — P1/F-4：设置屏（界面模式 + 主题 + 语言）
//!
//! 偏好（模式/主题/语言）由根 Model `App` 持有，本屏**不自持状态**，只渲染并发出消息，
//! 避免 App 与屏内状态双向同步。模式切换决定侧边栏可见屏幕（简单版 6 屏 /
//! 专家版 4 屏，见 openspec 与 prototype）。
//! F-4（v1.8.204）：新增语言切换（简体中文默认 → 繁体中文 → English，即时生效并持久化）。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Element, Length};

use crate::i18n::{t, Lang};
use crate::theme::AppTheme;

/// 应用模式：简单版 / 专家版（两套信息密度，openspec 既定）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum AppMode {
    #[default]
    Simple,
    Expert,
}

impl AppMode {
    /// 持久化键值（F-1：偏好落盘用）。
    pub fn key(self) -> &'static str {
        match self {
            AppMode::Simple => "simple",
            AppMode::Expert => "expert",
        }
    }

    /// 由持久化键值还原；未知键值返回 `None`（调用方回退默认）。
    pub fn from_key(key: &str) -> Option<Self> {
        match key {
            "simple" => Some(AppMode::Simple),
            "expert" => Some(AppMode::Expert),
            _ => None,
        }
    }
}

#[derive(Debug, Clone)]
// 变体统一以 `Set` 开头是刻意的消息语义（切换偏好），与全局 `app::Message` 的命名对齐；
// 改名会牵连各屏消息映射与持久化测试，收益为零，故局部豁免该 lint。
#[allow(clippy::enum_variant_names)]
pub enum Message {
    SetMode(AppMode),
    SetTheme(AppTheme),
    /// F-4：切换界面语言（根 Model 设置全局 `i18n::set_lang` 并持久化）。
    SetLanguage(Lang),
    /// PR-27：导出诊断文件夹。
    ExportDiagnostics,
}

/// 设置屏：偏好由根 Model 传入，本屏仅渲染 + 发消息。
pub fn view(mode: AppMode, theme: AppTheme, lang: Lang) -> Element<'static, Message> {
    let mode_row = row![
        text(t("set.mode")).size(14.0),
        Space::new().width(Length::Fill),
        choice_button(t("set.simple"), AppMode::Simple, mode, Message::SetMode),
        choice_button(t("set.expert"), AppMode::Expert, mode, Message::SetMode),
    ]
    .align_y(iced::Alignment::Center)
    .spacing(10.0);

    let theme_row = row![
        text(t("set.theme")).size(14.0),
        Space::new().width(Length::Fill),
        choice_button(t("set.light"), AppTheme::Light, theme, Message::SetTheme),
        choice_button(t("set.dark"), AppTheme::Dark, theme, Message::SetTheme),
    ]
    .align_y(iced::Alignment::Center)
    .spacing(10.0);

    // F-4：语言三选一（简体中文 → 繁體中文 → English，按全局优先级排列）。
    let mut lang_row = row![
        text(t("set.language")).size(14.0),
        Space::new().width(Length::Fill),
    ]
    .align_y(iced::Alignment::Center)
    .spacing(10.0);
    for l in Lang::ALL {
        lang_row = lang_row.push(choice_button(l.label(), l, lang, Message::SetLanguage));
    }

    container(
        column![
            text(t("screen.settings")).size(18.0),
            Space::new().height(12.0),
            mode_row,
            theme_row,
            lang_row,
            Space::new().height(12.0),
            text(t("set.mode_hint")).size(12.0),
            button(t("set.export_diagnostics")).on_press(Message::ExportDiagnostics),
        ]
        .spacing(8.0),
    )
    .id("screen:settings")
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
    button(text(label)).on_press(to_message(target)).into()
}

#[cfg(test)]
mod tests {
    use super::{view, AppMode};
    use crate::i18n::Lang;
    use crate::theme::AppTheme;

    #[test]
    fn mode_key_roundtrip_rejects_unknown() {
        assert_eq!(AppMode::default(), AppMode::Simple);
        assert_eq!(AppMode::Simple.key(), "simple");
        assert_eq!(AppMode::Expert.key(), "expert");
        for m in [AppMode::Simple, AppMode::Expert] {
            assert_eq!(AppMode::from_key(m.key()), Some(m));
        }
        assert_eq!(AppMode::from_key("SIMPLE"), None);
        assert_eq!(AppMode::from_key(""), None);
    }

    #[test]
    fn view_renders_every_mode_theme_and_language() {
        for mode in [AppMode::Simple, AppMode::Expert] {
            for theme in [AppTheme::Light, AppTheme::Dark] {
                for lang in Lang::ALL {
                    let _ = view(mode, theme, lang);
                }
            }
        }
    }
}
