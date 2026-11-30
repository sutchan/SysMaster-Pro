//! crates/sm-core/src/window_state_io.rs v1.8.219
//!
//! M-05 · 窗口状态**持久化**：加载/保存 `%USERPROFILE%\Documents\window_state.json`。
//! 数据契约与边界判定见 [`crate::window_state`]。
//!
//! 失败语义（对齐 §13.4「如实返回，不静默吞」）：
//! - 文件不存在 / 内容损坏 ⇒ `Ok(None)`（首次启动或脏数据，走默认尺寸）；
//! - 其他 I/O 失败（权限、占用）⇒ `Err` 上抛，由宿主层记录日志。

use std::io;
use std::path::{Path, PathBuf};

use crate::window_state::WindowStateData;

/// 窗口状态持久化服务：加载/保存 `window_state.json`。
///
/// 与应用设置分离存储，避免「重置设置」误清窗口布局（对齐 Dart 侧设计）。
#[derive(Debug, Default)]
pub struct WindowStateService;

impl WindowStateService {
    /// 状态文件名。
    pub const FILE_NAME: &'static str = "window_state.json";

    /// 构造服务（无状态，宿主按需持有）。
    pub fn new() -> Self {
        Self
    }

    /// 默认状态文件路径：`<documents>/window_state.json`。
    ///
    /// `USERPROFILE` 缺失时返回 `None`（调用方降级默认尺寸并如实记录），
    /// **不猜测**其他路径。
    pub fn default_path(&self) -> Option<PathBuf> {
        let profile = std::env::var_os("USERPROFILE")?;
        let documents = PathBuf::from(profile).join("Documents");
        Some(documents.join(Self::FILE_NAME))
    }

    /// 从指定路径加载状态；文件不存在或数据非法返回 `Ok(None)`，
    /// 其他 I/O 失败返回 `Err`（**如实上抛**，不静默吞）。
    ///
    /// v1.8.219（PR-21）：读取带 `schema_version` 门（缺失 = 历史文件兼容读取，
    /// 高于当前版本不猜测语义）；主文件损坏 / 未知版本时回退上一份可用备份 `.bak`，
    /// 仍不可用才走默认尺寸。
    pub fn load_from(&self, path: &Path) -> Result<Option<WindowStateData>, io::Error> {
        match std::fs::read_to_string(path) {
            Ok(text) => {
                let parsed: serde_json::Value =
                    serde_json::from_str(&text).unwrap_or(serde_json::Value::Null);
                // PR-21 schema_version 门：缺失 = 旧版（v0）兼容；未来版本 fail-closed。
                let version = parsed
                    .get("schema_version")
                    .and_then(serde_json::Value::as_u64)
                    .unwrap_or(0);
                if version <= crate::fs_atomic::CONFIG_SCHEMA_VERSION {
                    if let Some(state) = WindowStateData::from_json(&parsed) {
                        return Ok(Some(state));
                    }
                }
                // 损坏回退（PR-21）：主文件不可解析时尝试上一份可用备份 `.bak`。
                let backup = path.with_extension("bak");
                if let Ok(old) = std::fs::read_to_string(&backup) {
                    let bparsed: serde_json::Value =
                        serde_json::from_str(&old).unwrap_or(serde_json::Value::Null);
                    return Ok(WindowStateData::from_json(&bparsed));
                }
                Ok(None)
            }
            Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(None),
            Err(e) => Err(e),
        }
    }

    /// 保存状态到指定路径（flush 后原子替换：临时文件落盘 → 旧文件转 `.bak` → 新文件就位）。
    ///
    /// v1.8.218：改用 `fs_atomic::write_replacing`，替换失败时还原旧文件。
    /// v1.8.219（PR-21）：落盘统一带 `schema_version`；成功后 `.bak` 保留为
    /// 「上一份可用副本」，供损坏回退。
    pub fn save_to(&self, path: &Path, state: &WindowStateData) -> Result<(), io::Error> {
        let mut value = state.to_json();
        if let Some(obj) = value.as_object_mut() {
            obj.insert(
                "schema_version".to_string(),
                serde_json::Value::from(crate::fs_atomic::CONFIG_SCHEMA_VERSION),
            );
        }
        crate::fs_atomic::write_replacing(path, &value.to_string())
    }
}

#[cfg(test)]
mod tests;
