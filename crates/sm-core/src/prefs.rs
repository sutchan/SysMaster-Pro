//! crates/sm-core/src/prefs.rs v1.8.218 — 界面偏好持久化（JSON / 原子写 / fail-closed）
//!
//! F-1（v1.8.203）：界面偏好（模式 / 主题）此前仅存于内存，重启即丢失。
//! F-4（v1.8.204）：新增 `language` 键（宿主取值域 `zh-CN` / `zh-TW` / `en`）。
//! 本模块提供**核心层**的偏好读写能力，与 `window_state_io` 同语义：
//! - 文件不存在 / 内容损坏 ⇒ `Ok(None)`（首次启动或脏数据 ⇒ 走默认偏好）；
//! - 其他 I/O 失败（权限、占用）⇒ `Err` 上抛，由宿主如实提示（不静默吞）。
//!
//! 落盘采用**原子写**（临时文件 + 替换）；与窗口状态**分文件**存储，
//! 避免「重置界面偏好」误清窗口布局。
//!
//! 值域（`mode` / `theme` 的合法取值）由**宿主层**（sm-ui）校验：本层只负责
//! 读写与结构完整性，不做语义假设（核心层零 UI 依赖）。

use std::io;
use std::path::{Path, PathBuf};

use serde::{Deserialize, Serialize};

/// 偏好文件名（与窗口状态 `window_state.json` 分离）。
pub const FILE_NAME: &str = "sysmaster_prefs.json";

/// 界面偏好记录（值为字符串键，由宿主层映射到具体枚举）。
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct UiPrefs {
    /// 界面模式键（宿主取值域：`simple` / `expert`）。
    pub mode: String,
    /// 主题键（宿主取值域：`light` / `dark`）。
    pub theme: String,
    /// 语言键（宿主取值域：`zh-CN` / `zh-TW` / `en`；F-4）。
    /// 旧版本偏好文件无此字段 ⇒ 反序列化回退默认（简体中文），不判为脏数据。
    #[serde(default = "default_language")]
    pub language: String,
}

/// `language` 的 serde 默认值（F-4：默认语言 = 简体中文）。
fn default_language() -> String {
    "zh-CN".to_string()
}

impl Default for UiPrefs {
    fn default() -> Self {
        Self {
            mode: "simple".to_string(),
            theme: "dark".to_string(),
            // F-4：默认语言 = 简体中文（全局规范语言优先级第一位）。
            language: "zh-CN".to_string(),
        }
    }
}

/// 偏好存储服务（无状态；路径与读写分离，便于测试注入临时目录）。
#[derive(Debug, Default)]
pub struct PrefsStore;

impl PrefsStore {
    /// 构造存储服务。
    pub fn new() -> Self {
        Self
    }

    /// 默认偏好文件路径：`<documents>/sysmaster_prefs.json`。
    ///
    /// `USERPROFILE` 缺失时返回 `None`（调用方降级默认偏好并如实记录），
    /// **不猜测**其他路径。
    pub fn default_path(&self) -> Option<PathBuf> {
        let profile = std::env::var_os("USERPROFILE")?;
        Some(PathBuf::from(profile).join("Documents").join(FILE_NAME))
    }

    /// 从指定路径加载偏好；文件不存在或数据非法返回 `Ok(None)`，
    /// 其他 I/O 失败返回 `Err`（**如实上抛**，不静默吞）。
    pub fn load_from(&self, path: &Path) -> Result<Option<UiPrefs>, io::Error> {
        match std::fs::read_to_string(path) {
            Ok(text) => Ok(serde_json::from_str::<UiPrefs>(&text).ok()),
            Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(None),
            Err(e) => Err(e),
        }
    }

    /// 保存偏好到指定路径（原子替换：临时文件 → 旧文件转 `.bak` → 新文件就位）。
    ///
    /// v1.8.218：替换为 `fs_atomic::write_replacing`，失败时保留/还原旧文件，
    /// 不再出现「旧文件已删、新文件未就位」的丢配置窗口。
    pub fn save_to(&self, path: &Path, prefs: &UiPrefs) -> Result<(), io::Error> {
        let body = serde_json::to_string_pretty(prefs)
            .map_err(|e| io::Error::new(io::ErrorKind::InvalidData, e))?;
        crate::fs_atomic::write_replacing(path, &body)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::fs;

    fn scratch(name: &str) -> PathBuf {
        let d = std::env::temp_dir().join(format!("sm_core_prefs_{name}"));
        let _ = fs::remove_dir_all(&d);
        d
    }

    #[test]
    fn missing_file_yields_none() {
        let store = PrefsStore::new();
        let dir = scratch("missing");
        let r = store
            .load_from(&dir.join(FILE_NAME))
            .expect("读取失败应 Err");
        assert_eq!(r, None);
    }

    #[test]
    fn corrupt_file_yields_none_not_error() {
        let store = PrefsStore::new();
        let dir = scratch("corrupt");
        fs::create_dir_all(&dir).unwrap();
        let p = dir.join(FILE_NAME);
        fs::write(&p, "{ not json").unwrap();
        assert_eq!(store.load_from(&p).unwrap(), None);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn save_load_roundtrip_and_overwrite() {
        let store = PrefsStore::new();
        let dir = scratch("roundtrip");
        fs::create_dir_all(&dir).unwrap();
        let p = dir.join(FILE_NAME);
        let a = UiPrefs {
            mode: "expert".into(),
            theme: "light".into(),
            language: "zh-CN".into(),
        };
        store.save_to(&p, &a).unwrap();
        assert_eq!(store.load_from(&p).unwrap(), Some(a));
        let b = UiPrefs {
            mode: "simple".into(),
            theme: "dark".into(),
            language: "zh-TW".into(),
        };
        store.save_to(&p, &b).unwrap();
        assert_eq!(store.load_from(&p).unwrap(), Some(b));
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn default_path_ends_with_prefs_file() {
        let store = PrefsStore::new();
        if let Some(p) = store.default_path() {
            assert!(p.ends_with(FILE_NAME));
            assert!(p.parent().is_some_and(|d| d.ends_with("Documents")));
        }
    }
}
