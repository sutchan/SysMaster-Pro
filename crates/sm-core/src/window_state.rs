//! crates/sm-core/src/window_state.rs v1.8.168
//!
//! M-05 · 窗口状态**数据契约**：几何量与最大化标记的解析、序列化与边界判定。
//! 文件读写见 [`crate::window_state_io`]（按 200 行门禁拆分）。
//!
//! 对齐 Dart 侧 `WindowStateService`（历史实现 `ad53390`，
//! `lib/services/system/window_state_service.dart`），`window_state.json`
//! 字段名兼容，便于并行期对照。
//!
//! 行为契约（rust-migration-plan §13.4）：
//! - 边界保护：恢复时目标位置超出**任一**显示器工作区 ⇒ 回退居中默认；
//! - 脏数据钳制：尺寸低于最小值时钳到最小可用尺寸，非有限数字视为非法；
//! - 最大化：窗口最大化时写入**最大化前的正常态几何 + 标记 true**
//!   （对齐 Dart「最大化时保留正常态边界」）。
//!
//! ⚠️ v1.8.168 修复（第 11 轮审查 C-1/C-2）：
//! - **C-1 最大化状态是死字段**：`is_maximized` 只在 `from_json` 被读取、
//!   在 `to_json` 被写出，但宿主层 `snapshot()` 从不把它置为 `true`
//!   （最大化时直接返回 `None` 不写）⇒ 该字段在真实运行中**恒为 false**，
//!   `restore_window` 里的 `if state.is_maximized { window.maximize() }`
//!   是**永不执行的死分支**。现由 [`WindowStateData::maximized_over`]
//!   提供正确构造，宿主层改为维护「最大化前正常态几何」。
//! - **C-2 多显示器恢复必然失效**：宿主层用 `current_monitor()`（窗口**当前**
//!   所在显示器）作为唯一工作区；启动时窗口尚在配置默认位置（主屏居中），
//!   存档却可能位于副屏（x 为负）⇒ 副屏存档恒被判越界 ⇒ 每次启动都被拉回主屏。
//!   现改为遍历 `available_monitors()`，用 [`WindowStateData::is_visible_in_any`]
//!   对**任一**显示器判定；全部不可见时才回退居中。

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
        Self {
            x,
            y,
            width,
            height,
            is_maximized,
        }
    }

    /// 由「正常态几何」+「当前处于最大化」构造快照。
    ///
    /// 宿主层在窗口最大化时应传入**最大化发生前记录的正常态几何**，
    /// 否则存档里会写入整屏尺寸；下次还原并「取消最大化」时窗口会被撑成全屏。
    pub fn maximized_over(normal: (f64, f64, f64, f64)) -> Self {
        Self::new(normal.0, normal.1, normal.2, normal.3, true)
    }

    /// 默认窗口尺寸（读写失败时的降级值）。
    pub fn default_size() -> (f64, f64) {
        (1280.0, 800.0)
    }

    /// 从已解码 JSON 值反序列化；字段缺失/非法返回 `None`（宽容解析）。
    pub fn from_json(value: &serde_json::Value) -> Option<Self> {
        let obj = value.as_object()?;
        let x = Self::to_f64(obj.get("x")?)?;
        let y = Self::to_f64(obj.get("y")?)?;
        let width = Self::to_f64(obj.get("width")?)?;
        let height = Self::to_f64(obj.get("height")?)?;
        Some(Self {
            x,
            y,
            width: Self::clamp_width(width),
            height: Self::clamp_height(height),
            is_maximized: obj
                .get("isMaximized")
                .and_then(|v| v.as_bool())
                .unwrap_or(false),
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

    /// 在**给定工作区**内是否可见（可见宽/高至少为最小尺寸的一半）。
    ///
    /// 工作区为 `(x, y, width, height)`，多显示器下 x/y 可为负。
    pub fn is_visible_in_area(&self, area: (f64, f64, f64, f64)) -> bool {
        let (ax, ay, aw, ah) = area;
        let w = Self::clamp_width(self.width);
        let h = Self::clamp_height(self.height);
        let visible_w = f64::min(self.x + w, ax + aw) - f64::max(self.x, ax);
        let visible_h = f64::min(self.y + h, ay + ah) - f64::max(self.y, ay);
        visible_w >= Self::MIN_WIDTH / 2.0
            && visible_h >= Self::MIN_HEIGHT / 2.0
            // 尺寸本身超出工作区也属越界：脏存档的 5000×3000 窗口左上角虽在
            // 工作区内，旧实现仍判「可见」并原样恢复，绕过回退分支的钳制。
            && w <= aw
            && h <= ah
    }

    /// 在**任一**显示器工作区内可见（多显示器恢复的判定口径）。
    ///
    /// `areas` 为 `(x, y, width, height)` 列表（宿主层来自
    /// `Window::available_monitors()`）。**空列表返回 `false`**，
    /// 由调用方走「回退居中」分支——不猜测、不静默保留越界位置。
    pub fn is_visible_in_any(&self, areas: &[(f64, f64, f64, f64)]) -> bool {
        areas.iter().any(|a| self.is_visible_in_area(*a))
    }

    /// 越出给定工作区（`is_visible_in_area` 的否定，保留旧调用点语义）。
    pub fn is_outside_workarea(&self, area: (f64, f64, f64, f64)) -> bool {
        !self.is_visible_in_area(area)
    }

    /// 越界时回退到工作区内居中的**默认尺寸**（边界保护）。
    ///
    /// ⚠️ 调用方须先确认「对所有显示器均不可见」才可调用，
    /// 否则多显示器下的合法存档会被误回退（见 [`Self::is_visible_in_any`]）。
    pub fn clamped_to_workarea(&self, area: (f64, f64, f64, f64)) -> Self {
        if self.is_visible_in_area(area) {
            return self.clone();
        }
        let (ax, ay, aw, ah) = area;
        let (def_w, def_h) = Self::default_size();
        // 越界时按「默认尺寸优先」回退：脏数据尺寸不应被带到新位置。
        let w = f64::min(def_w, aw);
        let h = f64::min(def_h, ah);
        Self {
            x: ax + (aw - w) / 2.0,
            y: ay + (ah - h) / 2.0,
            width: w,
            height: h,
            is_maximized: self.is_maximized,
        }
    }

    /// 宽度钳制到最小可用值。
    fn clamp_width(width: f64) -> f64 {
        if width < Self::MIN_WIDTH {
            Self::MIN_WIDTH
        } else {
            width
        }
    }

    /// 高度钳制到最小可用值。
    fn clamp_height(height: f64) -> f64 {
        if height < Self::MIN_HEIGHT {
            Self::MIN_HEIGHT
        } else {
            height
        }
    }

    /// 安全转换数值字段：非有限数字返回 `None`。
    fn to_f64(v: &serde_json::Value) -> Option<f64> {
        v.as_f64().filter(|n| n.is_finite())
    }
}
