//! crates/sm-ui/src/app/boot.rs v1.8.225 — 启动期偏好装载（自 `app.rs` 拆出，守 200 行门禁）
//!
//! F-1 / F-4：读已持久化偏好（模式 / 主题 / 语言）。缺失或损坏 ⇒ 默认偏好并如实给出提示语；
//! 读失败原因不吞掉。`i18n::set_lang` 必须在这里、**在建任何文案之前**完成。

use crate::i18n::Lang;
use crate::i18n::{self, t, tf};
use crate::prefs::{Prefs, PrefsService};
use crate::settings::AppMode;
use crate::theme::AppTheme;

/// 启动期一次性装载的结果。
pub(super) struct Loaded {
    pub theme: AppTheme,
    pub mode: AppMode,
    pub language: Lang,
    pub service: PrefsService,
    /// 装载失败提示（写入失败 / 无用户目录），`None` = 正常。
    pub notice: Option<String>,
}

/// 读偏好并设置全局语言；任何失败都退回默认偏好且带原因。
pub(super) fn load() -> Loaded {
    let service = PrefsService::new();
    let (loaded, notice) = match service.default_path() {
        Some(path) => match service.load_from(&path) {
            Ok(Some(p)) => (Some(p), None),
            Ok(None) => (None, None),
            Err(e) => (
                None,
                Some(tf("app.prefs_load_failed", &[("msg", &e.to_string())])),
            ),
        },
        None => (None, Some(t("app.prefs_no_userdir").to_string())),
    };
    let d: Prefs = loaded.unwrap_or_default();
    i18n::set_lang(d.language);
    Loaded {
        theme: d.theme,
        mode: d.mode,
        language: d.language,
        service,
        notice,
    }
}
