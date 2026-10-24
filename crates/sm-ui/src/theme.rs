//! crates/sm-ui/src/theme.rs — 应用主题（P0：内置亮/暗）
//!
//! 自定义设计令牌 → Iced palette 的完整映射留待 P1（令牌源见
//! docs/design/prototype/css/tokens.css 与 docs/design/design_system.md）。

use iced::Theme;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AppTheme {
    Light,
    Dark,
}

impl AppTheme {
    pub fn toggle(self) -> Self {
        match self {
            AppTheme::Light => AppTheme::Dark,
            AppTheme::Dark => AppTheme::Light,
        }
    }

    pub fn to_iced(self) -> Theme {
        match self {
            AppTheme::Light => Theme::Light,
            AppTheme::Dark => Theme::Dark,
        }
    }
}

impl Default for AppTheme {
    fn default() -> Self {
        AppTheme::Dark
    }
}
