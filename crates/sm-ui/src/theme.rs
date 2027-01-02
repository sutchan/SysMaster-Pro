//! crates/sm-ui/src/theme.rs v1.8.203 — 应用主题令牌（亮/暗）+ 语义色
//!
//! F-3（v1.8.203）：此前导航「当前屏」仅靠 `> ` 文本前缀标记（代码注释「自定义令牌配色
//! 留待 P1 后续」），既不可读也不可测。现提供最小语义令牌集（强调色 / 次级文字色 /
//! 分隔线色），供导航与主操作按钮统一取用，避免硬编码 hex 散落。
//!
//! 令牌源见 `docs/design/design_system.md` 与 `docs/design/prototype/css/tokens.css`；
//! 本模块是**桌面端运行时**的唯一令牌出口，亮暗两套一一对应。
//!
//! serde 派生用于 F-1 偏好持久化（`light` / `dark` 小写落盘）。

use iced::widget::button;
use iced::{Background, Border, Color, Theme};

/// 应用主题（亮 / 暗）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum AppTheme {
    Light,
    /// 默认暗色（clippy `derivable_impls`：手写 impl 可由 derive + `#[default]` 等价替代）。
    #[default]
    Dark,
}

impl AppTheme {
    /// 持久化键值（F-1：偏好落盘用）。
    pub fn key(self) -> &'static str {
        match self {
            AppTheme::Light => "light",
            AppTheme::Dark => "dark",
        }
    }

    /// 由持久化键值还原；未知键值返回 `None`（调用方回退默认，不让脏数据进 UI）。
    pub fn from_key(key: &str) -> Option<Self> {
        match key {
            "light" => Some(AppTheme::Light),
            "dark" => Some(AppTheme::Dark),
            _ => None,
        }
    }

    /// 亮暗切换。
    pub fn toggle(self) -> Self {
        match self {
            AppTheme::Light => AppTheme::Dark,
            AppTheme::Dark => AppTheme::Light,
        }
    }

    /// 映射到 Iced 内置主题。
    pub fn to_iced(self) -> Theme {
        match self {
            AppTheme::Light => Theme::Light,
            AppTheme::Dark => Theme::Dark,
        }
    }

    /// 强调色：当前屏标记与主操作。
    pub fn accent(self) -> Color {
        match self {
            AppTheme::Light => Color::from_rgb(0.11, 0.42, 0.80),
            AppTheme::Dark => Color::from_rgb(0.40, 0.68, 1.00),
        }
    }

    /// 强调色浅底（选中态背景）。
    pub fn accent_soft(self) -> Color {
        match self {
            AppTheme::Light => Color::from_rgb(0.90, 0.94, 1.00),
            AppTheme::Dark => Color::from_rgb(0.16, 0.22, 0.32),
        }
    }

    /// 次级文字色（说明 / 元信息）。
    pub fn muted(self) -> Color {
        match self {
            AppTheme::Light => Color::from_rgb(0.42, 0.45, 0.50),
            AppTheme::Dark => Color::from_rgb(0.68, 0.71, 0.76),
        }
    }

    /// 分隔线 / 边框色。
    pub fn border(self) -> Color {
        match self {
            AppTheme::Light => Color::from_rgb(0.82, 0.84, 0.88),
            AppTheme::Dark => Color::from_rgb(0.32, 0.35, 0.42),
        }
    }

    /// 选中态导航按钮样式（令牌取色，禁止硬编码）。
    pub fn nav_active_style(&self) -> button::Style {
        button::Style {
            background: Some(Background::Color(self.accent_soft())),
            text_color: self.accent(),
            border: Border {
                color: self.accent(),
                width: 1.0,
                radius: 4.0.into(),
            },
            ..button::Style::default()
        }
    }

    /// 未选中态导航按钮样式。
    pub fn nav_idle_style(&self) -> button::Style {
        button::Style {
            background: None,
            text_color: self.muted(),
            border: Border {
                color: self.border(),
                width: 1.0,
                radius: 4.0.into(),
            },
            ..button::Style::default()
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn default_is_dark_and_key_roundtrips() {
        assert_eq!(AppTheme::default(), AppTheme::Dark);
        for theme in [AppTheme::Light, AppTheme::Dark] {
            assert_eq!(AppTheme::from_key(theme.key()), Some(theme));
        }
    }

    #[test]
    fn unknown_key_is_rejected() {
        assert_eq!(AppTheme::from_key(""), None);
        assert_eq!(AppTheme::from_key("LIGHT"), None);
        assert_eq!(AppTheme::from_key("solarized"), None);
    }

    #[test]
    fn toggle_switches_both_ways() {
        assert_eq!(AppTheme::Light.toggle(), AppTheme::Dark);
        assert_eq!(AppTheme::Dark.toggle(), AppTheme::Light);
    }

    #[test]
    fn iced_theme_mapping_matches_app_theme() {
        assert_eq!(AppTheme::Light.to_iced(), Theme::Light);
        assert_eq!(AppTheme::Dark.to_iced(), Theme::Dark);
    }

    #[test]
    fn tokens_differ_between_light_and_dark() {
        let (l, d) = (AppTheme::Light, AppTheme::Dark);
        for (name, lc, dc) in [
            ("accent", l.accent(), d.accent()),
            ("accent_soft", l.accent_soft(), d.accent_soft()),
            ("muted", l.muted(), d.muted()),
            ("border", l.border(), d.border()),
        ] {
            assert_ne!(lc, dc, "亮暗 {name} 应不同");
        }
    }

    #[test]
    fn nav_styles_follow_theme_tokens() {
        for theme in [AppTheme::Light, AppTheme::Dark] {
            let active = theme.nav_active_style();
            assert_eq!(active.text_color, theme.accent());
            assert!(active.background.is_some(), "选中态应有底色");
            assert_eq!(active.border.color, theme.accent());

            let idle = theme.nav_idle_style();
            assert_eq!(idle.text_color, theme.muted());
            assert!(idle.background.is_none(), "未选中态应无底色");
            assert_eq!(idle.border.color, theme.border());
        }
    }
}
