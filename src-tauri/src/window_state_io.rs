// src-tauri/src/window_state_io.rs v1.8.184
// M-05 宿主接线：恢复窗口、防抖落盘、事件回写抑制、窗口显示聚焦。
// 快照采集与宿主状态见 `window_state_host.rs`。
//
// ⚠️ v1.8.168 修复（第 11 轮审查 C-2/C-3）：
// - **C-2 多显示器恢复失效**：旧代码用 `current_monitor()`（窗口**当前**所在
//   显示器，启动时即配置默认位置的主屏）作为唯一工作区；副屏存档（x 为负）
//   恒被判越界 ⇒ 每次启动都被拉回主屏。现改为遍历 `available_monitors()`，
//   任一可见即原样恢复；全部不可见才回退居中。
// - **C-3 恢复期自我回写**：`restore_window` 自身调用 `set_position`/`set_size`
//   会触发 `Moved`/`Resized`，把刚恢复的值再写回存档，与 C-2 叠加会二次篡改。
//   现用 RAII 抑制标志在恢复窗口内关闭事件回写。
//
// ⚠️ v1.8.184（Tauri 2.12 本机编译修复）：`available_monitors()` 返回
// `Result<Vec<Monitor>>`（非 `Result<Option<Vec>>`），匹配形态改为 `Ok(monitors)`。

use std::sync::mpsc::{self, Receiver, RecvTimeoutError};
use std::time::Duration;

use sm_core::{WindowStateData, WindowStateService};
use tauri::{AppHandle, Manager, PhysicalPosition, PhysicalSize, WindowEvent};

use crate::window_state_host::{snapshot, WindowGeometry, WindowStateHost};

/// 防抖间隔：窗口移动/缩放后 500ms 才落盘（rust-migration-plan §13.4）。
pub const DEBOUNCE: Duration = Duration::from_millis(500);

/// 同步落盘一次窗口状态（退出/隐藏前调用）；失败如实打印，不静默吞。
pub fn save_now(host: &WindowStateHost, window: &impl WindowGeometry) {
    let Some(state) = snapshot(host, window) else {
        return;
    };
    let service = WindowStateService::new();
    let Some(path) = service.default_path() else {
        eprintln!("[window_state] 无法解析 Documents 路径，状态未保存");
        return;
    };
    if let Err(e) = service.save_to(&path, &state) {
        eprintln!("[window_state] 保存失败: {e}");
    }
}

/// 列出全部显示器工作区 `(x, y, w, h)`；无显示器时返回空列表（调用方回退默认）。
fn monitor_areas(window: &impl WindowGeometry) -> Vec<(f64, f64, f64, f64)> {
    let Ok(monitors) = window.available_monitors() else {
        return Vec::new();
    };
    monitors
        .iter()
        .map(|m| {
            let p = m.position();
            let s = m.size();
            (p.x as f64, p.y as f64, s.width as f64, s.height as f64)
        })
        .collect()
}

/// 启动时恢复窗口状态：越界回居中、最小尺寸钳制（§13.4 边界保护）。
pub fn restore_window(host: &WindowStateHost, window: &impl WindowGeometry) {
    let service = WindowStateService::new();
    let Some(path) = service.default_path() else {
        eprintln!("[window_state] 无法解析 Documents 路径，使用默认尺寸");
        return;
    };
    let loaded = match service.load_from(&path) {
        Ok(v) => v,
        Err(e) => {
            // 失败语义：不影响启动，但如实记录。
            eprintln!("[window_state] 读取失败，使用默认尺寸: {e}");
            return;
        }
    };
    let Some(state) = loaded else {
        return;
    };

    // 抑制恢复自身触发的事件回写（C-3）。
    let _guard = host.begin_restore();

    let areas = monitor_areas(window);
    let state = if state.is_visible_in_any(&areas) {
        state
    } else {
        // 全部显示器都不可见：回退居中。基准取 current_monitor，
        // 取不到则用 (0,0) + 1920x1080 兜底。
        let fallback = window
            .current_monitor()
            .ok()
            .flatten()
            .map(|m| {
                let p = m.position();
                let s = m.size();
                (p.x as f64, p.y as f64, s.width as f64, s.height as f64)
            })
            .unwrap_or((0.0, 0.0, 1920.0, 1080.0));
        state.clamped_to_workarea(fallback)
    };

    // 正常态几何入库，避免「启动即最大化」时无正常态可退。
    if !state.is_maximized {
        host.remember_normal((state.x, state.y, state.width, state.height));
    }

    if let Err(e) = window.set_position(PhysicalPosition::new(state.x as i32, state.y as i32)) {
        eprintln!("[window_state] 恢复位置失败: {e}");
    }
    if let Err(e) = window.set_size(PhysicalSize::new(state.width as u32, state.height as u32)) {
        eprintln!("[window_state] 恢复尺寸失败: {e}");
    }
    if state.is_maximized {
        if let Err(e) = window.maximize() {
            eprintln!("[window_state] 恢复最大化失败: {e}");
        }
    }
}

/// 防抖落盘线程：收到快照后等待 500ms 无新事件才写盘。
pub fn spawn_debouncer(rx: Receiver<WindowStateData>) {
    std::thread::spawn(move || {
        let service = WindowStateService::new();
        let Some(path) = service.default_path() else {
            eprintln!("[window_state] 无法解析 Documents 路径，防抖线程退出");
            return;
        };
        let mut pending = match rx.recv() {
            Ok(v) => v,
            Err(_) => return,
        };
        loop {
            match rx.recv_timeout(DEBOUNCE) {
                Ok(v) => pending = v,
                Err(RecvTimeoutError::Timeout) => {
                    if let Err(e) = service.save_to(&path, &pending) {
                        eprintln!("[window_state] 保存失败: {e}");
                    }
                    match rx.recv() {
                        Ok(v) => pending = v,
                        Err(_) => return,
                    }
                }
                Err(RecvTimeoutError::Disconnected) => {
                    // 通道关闭前最后落盘一次，避免丢失尾部状态。
                    if let Err(e) = service.save_to(&path, &pending) {
                        eprintln!("[window_state] 保存失败: {e}");
                    }
                    return;
                }
            }
        }
    });
}

/// 处理窗口事件：移动/缩放 → 防抖落盘（恢复期与隐藏期抑制）。
///
/// 隐藏期不写：托盘隐藏后 `outer_size` 在部分平台返回 0，写回会污染存档。
pub fn on_window_event(
    host: &WindowStateHost,
    window: &impl WindowGeometry,
    event: &WindowEvent,
) {
    if !matches!(event, WindowEvent::Moved(_) | WindowEvent::Resized(_)) {
        return;
    }
    if host.is_restoring() || !window.is_visible().unwrap_or(false) {
        return;
    }
    let tx = host.tx.lock().ok().and_then(|g| g.as_ref().cloned());
    if let (Some(tx), Some(state)) = (tx, snapshot(host, window)) {
        let _ = tx.send(state);
    }
}

/// 显示并聚焦主窗口（托盘菜单 / 单实例 / 左键单击三处共用）。
pub fn focus_main(app: &AppHandle) {
    if let Some(w) = app.get_webview_window("main") {
        let _ = w.show();
        let _ = w.unminimize();
        let _ = w.set_focus();
    }
}

/// 装配落盘通道（供 setup 调用；锁中毒时如实返回错误，不静默跳过）。
pub fn attach_channel(host: &WindowStateHost) -> Result<(), &'static str> {
    let (tx, rx) = mpsc::channel();
    {
        let mut guard = host.tx.lock().map_err(|_| "窗口状态通道锁已中毒")?;
        *guard = Some(tx);
    }
    spawn_debouncer(rx);
    Ok(())
}
