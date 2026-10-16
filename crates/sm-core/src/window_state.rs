//! crates/sm-core/src/window_state.rs v1.8.167
//!
//! M-05 · 窗口状态持久化：对齐 Dart 侧 `WindowStateService`（历史实现
//! `ad53390`），文件格式 `window_state.json` 兼容，便于并行期对照。
//!
//! 行为契约（rust-migration-plan §13.4）：
//! - 存储位置：`%USERPROFILE%\Documents\window_state.json`；
//! - 边界保护：恢复时目标位置超出显示器工作区 ⇒ 回退居中默认；
//! - 失败语义：读写失败不影响启动（降级默认尺寸），但**如实返回**，不静默吞；
//! - 最大化/最小化不写入由宿主层负责（M-02），本模块只做数据与文件语义。

use std::fs;
use std::io;
use std::path::{Path, PathBuf};

/// 窗口状态快照：位置、尺寸与最大化标记。
#[derive(Debug, Clone, PartialEq)]
pub struct WindowStateData {
    /// 窗口左上角 X（可为负，多显示器合法）
    pub x: f64,
    /// 窗口左上角 Y
    pub y: f64,
    /// 窗口宽度
    pub width: f64,
    /// 窗口高度
    pub height: f64,
    /// 是否最大化（正常态位置/尺寸保留在其余字段）
    pub is_maximized: bool,
}

impl WindowStateData {
    /// 恢复时允许的最小宽度（与 Dart minWidth 一致）
    pub const MIN_WIDTH: f64 = 640.0;
    /// 恢复时允许的最小高度（与 Dart minHeight 一致）
    pub const MIN_HEIGHT: f64 = 400.0;

    /// 构造快照。
    pub fn new(x: f64, y: f64, width: f64, height: f64, is_maximized: bool) -> Self {
        Self { x, y, width, height, is_maximized }
    }

    /// 默认窗口尺寸（读写失败时的降级值）。
    pub fn default_size() -> (f64, f64) {
        (1280.0, 800.0)
    }

    /// 从已解码 JSON 值反序列化；字段缺失/非法返回 `None`（宽容解析）。
    ///
    /// 与 Dart `fromJson` 对齐：尺寸低于最小值时钳制到最小可用尺寸；
    /// 非有限数字视为脏数据。
    pub fn from_json(value: &serde_json::Value) -> Option<Self> {
        let obj = value.as_object()?;
        let x = Self::to_f64(obj.get("x")?)?;
        let y = Self::to_f64(obj.get("y")?)?;
        let width = Self::to_f64(obj.get("width")?)?;
        let height = Self::to_f64(obj.get("height")?)?;
        Some(Self {
            x,
            y,
            width: if width < Self::MIN_WIDTH { Self::MIN_WIDTH } else { width },
            height: if height < Self::MIN_HEIGHT { Self::MIN_HEIGHT } else { height },
            is_maximized: obj.get("isMaximized").and_then(|v| v.as_bool()).unwrap_or(false),
        })
    }

    /// 序列化为 JSON 值（字段名与 Dart `toJson` 一致）。
    pub fn to_json(&self) -> serde_json::Value {
        serde_json::json!({
            "x": self.x,
            "y": self.y,
            "width": self.width,
            "height": self.height,
            "isMaximized": self.is_maximized,
        })
    }

    /// 目标位置/尺寸是否越出工作区（任一边越界即视为不可见）。
    ///
    /// 宽高按钳制后的最小值兜底参与判定，防「窗口消失」。
    pub fn is_outside_workarea(&self, area: (f64, f64, f64, f64)) -> bool {
        let (aw, ah) = (area.2, area.3);
        let w = if self.width < Self::MIN_WIDTH { Self::MIN_WIDTH } else { self.width };
        let h = if self.height < Self::MIN_HEIGHT { Self::MIN_HEIGHT } else { self.height };
        let right = self.x + w;
        let bottom = self.y + h;
        // 至少保证窗口与工作区有交叠：可见高度/宽度需 ≥ 最小尺寸的一半。
        let visible_w = f64::min(right, area.0 + aw) - f64::max(self.x, area.0);
        let visible_h = f64::min(bottom, area.1 + ah) - f64::max(self.y, area.1);
        visible_w < Self::MIN_WIDTH / 2.0 || visible_h < Self::MIN_HEIGHT / 2.0
    }

    /// 越界时回退到工作区内居中默认（边界保护）。
    pub fn clamped_to_workarea(&self, area: (f64, f64, f64, f64)) -> Self {
        if !self.is_outside_workarea(area) {
            return self.clone();
        }
        let (aw, ah) = (area.2, area.3);
        let (def_w, def_h) = Self::default_size();
        let w = if self.width < Self::MIN_WIDTH { def_w } else { self.width };
        let h = if self.height < Self::MIN_HEIGHT { def_h } else { self.height };
        let w = f64::min(w, aw);
        let h = f64::min(h, ah);
        Self {
            x: area.0 + (aw - w) / 2.0,
            y: area.1 + (ah - h) / 2.0,
            width: w,
            height: h,
            is_maximized: self.is_maximized,
        }
    }

    /// 安全转换数值字段：非有限数字返回 `None`。
    fn to_f64(v: &serde_json::Value) -> Option<f64> {
        v.as_f64().filter(|n| n.is_finite())
    }
}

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
    /// `Documents` 目录解析失败时返回 `None`（调用方降级默认尺寸并记录）。
    pub fn default_path(&self) -> Option<PathBuf> {
        // Windows：`%USERPROFILE%\Documents`；无 USERPROFILE 时不猜测路径。
        let profile = std::env::var_os("USERPROFILE")?;
        let documents = PathBuf::from(profile).join("Documents");
        Some(documents.join(Self::FILE_NAME))
    }

    /// 从指定路径加载状态；文件不存在或数据非法返回 `Ok(None)`，
    /// I/O 失败返回 `Err`（**如实上抛**，由宿主记录日志，不静默吞）。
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
        fs::rename(&tmp, path)?;
        Ok(())
    }
}
