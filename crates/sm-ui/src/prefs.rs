//! crates/sm-ui/src/prefs.rs v1.8.204 — F-1/F-4：界面偏好（模式 / 主题 / 语言）跨重启持久化
//!
//! 分层与职责：
//! - **核心层** `sm_core::prefs` 负责 JSON 读写、原子写与 fail-closed 语义
//!   （文件缺失 / 损坏 ⇒ `Ok(None)`；其他 I/O 失败 ⇒ `Err` 上抛）；
//! - **宿主层**（本模块）只做类型映射：sm-ui 的 `AppMode` / `AppTheme` / `Lang` ↔ 字符串键，
//!   并对未知键值回退默认偏好（脏数据不进 UI 状态）。
//!
//! 落盘位置：`<documents>/sysmaster_prefs.json`（与窗口状态分文件，避免互相清空）。

use std::io;
use std::path::{Path, PathBuf};

use sm_core::prefs::{PrefsStore, UiPrefs};

use crate::i18n::Lang;
use crate::settings::AppMode;
use crate::theme::AppTheme;

/// 宿主层类型化偏好。
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Prefs {
    /// 界面模式。
    pub mode: AppMode,
    /// 亮 / 暗主题。
    pub theme: AppTheme,
    /// 界面语言（F-4：简体中文默认 → 繁体中文 → English）。
    pub language: Lang,
}

impl Default for Prefs {
    fn default() -> Self {
        Self {
            mode: AppMode::Simple,
            theme: AppTheme::default(),
            language: Lang::default(),
        }
    }
}

impl Prefs {
    /// 由核心层记录恢复（未知键值 ⇒ 回退默认，不让脏数据进 UI）。
    pub fn from_record(record: UiPrefs) -> Self {
        Self {
            mode: AppMode::from_key(&record.mode).unwrap_or_default(),
            theme: AppTheme::from_key(&record.theme).unwrap_or_default(),
            language: Lang::from_key(&record.language).unwrap_or_default(),
        }
    }

    /// 转为核心层记录（仅写合法键值）。
    pub fn to_record(&self) -> UiPrefs {
        UiPrefs {
            mode: self.mode.key().to_string(),
            theme: self.theme.key().to_string(),
            language: self.language.key().to_string(),
        }
    }
}

/// 偏好服务（核心层存储的宿主层薄封装）。
#[derive(Debug, Default)]
pub struct PrefsService {
    store: PrefsStore,
}

impl PrefsService {
    /// 构造服务。
    pub fn new() -> Self {
        Self {
            store: PrefsStore::new(),
        }
    }

    /// 默认偏好文件路径；`USERPROFILE` 缺失时为 `None`（调用方如实提示）。
    pub fn default_path(&self) -> Option<PathBuf> {
        self.store.default_path()
    }

    /// 加载偏好；文件缺失 / 损坏 ⇒ `Ok(None)`，其他 I/O 失败 ⇒ `Err`。
    pub fn load_from(&self, path: &Path) -> Result<Option<Prefs>, io::Error> {
        Ok(self.store.load_from(path)?.map(Prefs::from_record))
    }

    /// 保存偏好（原子写）。
    pub fn save_to(&self, path: &Path, prefs: &Prefs) -> Result<(), io::Error> {
        self.store.save_to(path, &prefs.to_record())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn record_roundtrip_maps_known_keys() {
        let p = Prefs {
            mode: AppMode::Expert,
            theme: AppTheme::Light,
            language: Lang::ZhTw,
        };
        let back = Prefs::from_record(p.to_record());
        assert_eq!(back, p);
    }

    #[test]
    fn unknown_keys_fall_back_to_defaults() {
        let record = UiPrefs {
            mode: "expert_v2".into(),
            theme: "neon".into(),
            language: "xx-YY".into(),
        };
        let p = Prefs::from_record(record);
        assert_eq!(p.mode, AppMode::default());
        assert_eq!(p.theme, AppTheme::default());
        assert_eq!(p.language, Lang::default());
    }
}
