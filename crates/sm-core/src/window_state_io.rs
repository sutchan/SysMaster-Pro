//! crates/sm-core/src/window_state_io.rs v1.8.168
//!
//! M-05 · 窗口状态**持久化**：加载/保存 `%USERPROFILE%\Documents\window_state.json`。
//! 数据契约与边界判定见 [`crate::window_state`]。
//!
//! 失败语义（对齐 §13.4「如实返回，不静默吞」）：
//! - 文件不存在 / 内容损坏 ⇒ `Ok(None)`（首次启动或脏数据，走默认尺寸）；
//! - 其他 I/O 失败（权限、占用）⇒ `Err` 上抛，由宿主层记录日志。

use std::fs;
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
    pub fn load_from(&self, path: &Path) -> Result<Option<WindowStateData>, io::Error> {
        match fs::read_to_string(path) {
            Ok(text) => {
                let parsed: serde_json::Value =
                    serde_json::from_str(&text).unwrap_or(serde_json::Value::Null);
                Ok(WindowStateData::from_json(&parsed))
            }
            Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(None),
            Err(e) => Err(e),
        }
    }

    /// 保存状态到指定路径（原子写：先写临时文件再替换，防半截文件）。
    pub fn save_to(&self, path: &Path, state: &WindowStateData) -> Result<(), io::Error> {
        if let Some(dir) = path.parent() {
            fs::create_dir_all(dir)?;
        }
        let tmp = path.with_extension("json.tmp");
        fs::write(&tmp, state.to_json().to_string())?;
        // ⚠️ Windows 上覆盖式改名会失败——已实测：`File.Move(a, b)` 在 b 已存在时
        // 抛「当文件已存在时，无法创建该文件」，`std::fs::rename` 同源。
        // 故先删旧文件再改名，保证「重复保存」这一常态路径可用。
        // 删旧失败（被占用）不阻断：改名仍会如实返回错误。
        if path.exists() {
            let _ = fs::remove_file(path);
        }
        fs::rename(&tmp, path)?;
        Ok(())
    }
}
