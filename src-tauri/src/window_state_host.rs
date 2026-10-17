// src-tauri/src/window_state_host.rs v1.8.168
// M-05 宿主状态与快照采集：持有 Tauri 类型，把「窗口当前状态」翻译成 sm-core 快照。
//
// ⚠️ v1.8.168 修复（第 11 轮审查 C-1）：
// 旧 `snapshot()` 在最大化时返回 `None`（不写），而存档字段只能来自快照
// ⇒ `is_maximized` 在真实运行中**恒为 false**，`restore` 里的 maximize
// 分支永不执行。现由 [`WindowStateHost::last_normal`] 记录最近一次**非最大化**
// 几何，最大化时写入 `maximized_over(last_normal)` ⇒ 标记真正落盘、真正被读取。

use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::mpsc::Sender;
use std::sync::Mutex;

use sm_core::WindowStateData;
use tauri::{PhysicalPosition, PhysicalSize, Window};

/// 宿主状态：落盘通道 + 最近一次正常态几何 + 恢复期抑制标志。
#[derive(Default)]
pub struct WindowStateHost {
    /// 快照发送端（`None` 表示未装配，防抖线程据此退出）。
    pub tx: Mutex<Option<Sender<WindowStateData>>>,
    /// 最近一次**非最大化**窗口几何，供最大化时写入正常态边界。
    pub last_normal: Mutex<Option<(f64, f64, f64, f64)>>,
    /// 恢复窗口期间为 true：抑制 `Moved`/`Resized` 事件回写（C-3）。
    restoring: AtomicBool,
}

impl WindowStateHost {
    /// 标记进入恢复期（RAII：析构时自动复位，异常路径不遗漏）。
    pub fn begin_restore(&self) -> RestoreGuard<'_> {
        self.restoring.store(true, Ordering::SeqCst);
        RestoreGuard { host: self }
    }

    /// 当前是否处于恢复期（供事件回调判定）。
    pub fn is_restoring(&self) -> bool {
        self.restoring.load(Ordering::SeqCst)
    }

    /// 记录正常态几何。
    pub fn remember_normal(&self, geom: (f64, f64, f64, f64)) {
        if let Ok(mut g) = self.last_normal.lock() {
            *g = Some(geom);
        }
    }

    /// 读取最近一次正常态几何（无记录时返回 `None`，由调用方决定兜底）。
    pub fn last_normal(&self) -> Option<(f64, f64, f64, f64)> {
        self.last_normal.lock().ok().and_then(|g| *g)
    }
}

/// 恢复期守卫：离开作用域即清除抑制标志。
pub struct RestoreGuard<'a> {
    host: &'a WindowStateHost,
}

impl Drop for RestoreGuard<'_> {
    fn drop(&mut self) {
        self.host.restoring.store(false, Ordering::SeqCst);
    }
}

/// 读取窗口当前几何（物理像素，不做最大化/最小化判定）。
pub fn geometry(window: &Window) -> Option<(f64, f64, f64, f64)> {
    let pos: PhysicalPosition<i32> = window.outer_position().ok()?;
    let size: PhysicalSize<u32> = window.outer_size().ok()?;
    Some((
        pos.x as f64,
        pos.y as f64,
        size.width as f64,
        size.height as f64,
    ))
}

/// 采集窗口快照：最大化时写入**正常态几何 + 标记 true**，最小化时跳过。
///
/// 契约（对齐 Dart `ad53390`）：最小化不保存（否则还原到错误位置）；
/// 最大化**要**保存，但存的是最大化前的正常态边界。
pub fn snapshot(host: &WindowStateHost, window: &Window) -> Option<WindowStateData> {
    let geom = geometry(window)?;

    if window.is_minimized().unwrap_or(false) {
        // 最小化：跳过保存（保留上次有效状态）。
        return None;
    }
    if window.is_maximized().unwrap_or(false) {
        // 最大化：几何取「最近一次正常态」；无记录（如启动即最大化）时
        // 用当前几何兜底，至少让标记落盘，不谎报为「未最大化」。
        let last = host.last_normal().unwrap_or(geom);
        return Some(WindowStateData::maximized_over(last));
    }
    // 正常态：记录并返回。
    host.remember_normal(geom);
    Some(WindowStateData::new(geom.0, geom.1, geom.2, geom.3, false))
}
