//! crates/sm-ui/src/window_host.rs v1.8.225 — PR-02：Iced 宿主窗口生命周期
//!
//! 承接 `src-tauri` 退役迁入的三项宿主能力（`docs/ARCHIVE.md` §5.1）：
//! - 单实例：命名互斥锁；二次启动唤回既有主窗口后退出当前进程；
//! - 系统托盘：打开 / 退出菜单与左键唤回（托盘实现见 `tray.rs`）；
//! - 窗口状态：启动恢复（多显示器可见性判定 / 越界回退居中 / 最大化保留正常态）、
//!   移动缩放 500ms 防抖落盘、关闭主窗口先落盘再隐藏到托盘、退出前同步落盘。
//!
//! 观测 / 快照 / 落盘状态见 `window_host/state.rs`，启动恢复与防抖线程见 `window_host/persist.rs`。

mod persist;
mod state;

pub use state::save_now;

use std::sync::atomic::Ordering;
use std::sync::Mutex;
use std::time::Duration;

use iced::{Subscription, Task};

use crate::app::Message;

/// 窗口标题前缀；完整标题含版本号（见 [`window_title`]）。
const TITLE_PREFIX: &str = "SysMaster-Pro";
/// 单实例互斥锁名（`Local\` 会话级命名空间）。
const INSTANCE_LOCK_NAME: &str = "Local\\SysMaster-Pro.SingleInstance";

/// 托盘触发的宿主动作（托盘线程写入队列 → 主线程取出处理）：打开 / 退出 / 左键唤回。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TrayAction {
    Open,
    Quit,
    LeftClick,
}

/// 窗口运行时观测（物理像素，口径同 `WindowStateData`）。
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct WindowMetrics {
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
    pub is_minimized: bool,
    pub is_maximized: bool,
    pub is_visible: bool,
}

/// 主窗口标题：`SysMaster-Pro vX.Y.Z`（版本取自 Cargo 工作区版本，不写死）。
pub fn window_title() -> String {
    format!("{TITLE_PREFIX} v{}", env!("CARGO_PKG_VERSION"))
}

/// 主窗口的 Iced 窗口 Id（`Opened` 时记录）。
static MAIN_WINDOW: Mutex<Option<iced::window::Id>> = Mutex::new(None);

/// 宿主初始化（在 `App::new` 内、主线程调用）：装入防抖落盘通道并创建系统托盘。
pub fn init() {
    persist::spawn_debouncer();
    #[cfg(windows)]
    if let Err(e) = crate::tray::init() {
        state::log(&e);
    }
}

/// 根订阅：窗口事件（仅 Opened / CloseRequested / Moved / Resized 四类）+ 托盘动作轮询。
pub fn subscription() -> Subscription<Message> {
    // `window::events` 含每帧 RedrawRequested，必须过滤，不能全量映射成消息。
    let windows = iced::window::events().filter_map(|(id, event)| {
        let wanted = matches!(
            &event,
            iced::window::Event::Opened { .. }
                | iced::window::Event::CloseRequested
                | iced::window::Event::Moved(_)
                | iced::window::Event::Resized(_)
        );
        wanted.then_some(Message::WindowEvent(id, event))
    });
    #[cfg(windows)]
    let tray = crate::tray::subscription();
    #[cfg(not(windows))]
    let tray = Subscription::none();
    Subscription::batch([windows, tray])
}

/// 处理窗口事件：`Opened` 取原始句柄并恢复；`CloseRequested` 落盘后隐藏；移动 / 缩放防抖。
pub fn on_window_event(id: iced::window::Id, event: &iced::window::Event) -> Task<Message> {
    match event {
        iced::window::Event::Opened { .. } => {
            if let Ok(mut guard) = MAIN_WINDOW.lock() {
                *guard = Some(id);
            }
            iced::window::raw_id::<Message>(id).map(Message::WindowRawId)
        }
        // 关闭主窗口 → 落盘后隐藏到托盘（不退出）；托盘不可用必须退出，否则再无入口存活。
        iced::window::Event::CloseRequested => {
            save_now();
            #[cfg(windows)]
            let tray_ok = crate::tray::is_available();
            #[cfg(not(windows))]
            let tray_ok = false;
            if tray_ok {
                iced::window::set_mode::<Message>(id, iced::window::Mode::Hidden)
            } else {
                iced::exit()
            }
        }
        iced::window::Event::Moved(_) | iced::window::Event::Resized(_) => {
            state::on_geometry_changed();
            Task::none()
        }
        _ => Task::none(),
    }
}

/// 绑定主窗口原始句柄（`raw_id` 异步返回）并恢复上次存档的几何 / 最大化状态。
pub fn attach_main_window(raw_hwnd: u64) {
    state::RAW_HWND.store(raw_hwnd, Ordering::SeqCst);
    persist::restore_window(raw_hwnd);
}

/// 语言切换后同步托盘菜单文案（无托盘时跳过）。
pub fn refresh_tray_labels() {
    #[cfg(windows)]
    crate::tray::refresh_labels();
}

/// 处理一次托盘轮询：退出优先（落盘 + 移除图标 + 退出）；否则唤回主窗口。
pub fn on_tray_poll() -> Task<Message> {
    #[cfg(windows)]
    let actions = crate::tray::take_actions();
    #[cfg(not(windows))]
    let actions: Vec<TrayAction> = Vec::new();
    if actions.is_empty() {
        return Task::none();
    }
    if actions.contains(&TrayAction::Quit) {
        save_now();
        #[cfg(windows)]
        crate::tray::shutdown();
        return iced::exit();
    }
    if actions
        .iter()
        .any(|a| matches!(a, TrayAction::Open | TrayAction::LeftClick))
    {
        return focus_main();
    }
    Task::none()
}

/// 唤回主窗口：取消隐藏（Windowed）/ 取消最小化并置前（托盘「打开」与左键单击共用）。
fn focus_main() -> Task<Message> {
    let Some(id) = MAIN_WINDOW.lock().ok().and_then(|g| *g) else {
        return Task::none();
    };
    Task::batch([
        iced::window::set_mode::<Message>(id, iced::window::Mode::Windowed),
        iced::window::minimize::<Message>(id, false),
        iced::window::gain_focus::<Message>(id),
    ])
}

/// 单实例入口：尝试获取命名互斥锁。
///
/// - 首个实例：返回锁句柄（调用方保活到进程结束）；
/// - 已有实例：唤回其主窗口后退出当前进程（本函数不返回）；
/// - 互斥锁创建失败：如实记录后返回 `None`（无锁继续，不伪装单实例）。
#[cfg(windows)]
pub fn acquire_single_instance() -> Option<crate::win32::SingleInstanceLock> {
    match crate::win32::SingleInstanceLock::acquire(INSTANCE_LOCK_NAME) {
        Ok(Some(lock)) => Some(lock),
        Ok(None) => focus_existing_and_exit(),
        Err(e) => {
            state::log(&e);
            None
        }
    }
}

/// 二次启动：按主窗口标题定位既有实例并唤回前台，随后退出当前进程。
#[cfg(windows)]
fn focus_existing_and_exit() -> ! {
    let title = window_title();
    // 首个实例可能尚未建窗：短暂重试后再放弃（避免无限等待）。
    for _ in 0..20 {
        if crate::win32::focus_window_by_title(&title) {
            std::process::exit(0);
        }
        std::thread::sleep(Duration::from_millis(100));
    }
    state::log("单实例：检测到已有实例但未能定位主窗口，本次启动退出");
    std::process::exit(0);
}

#[cfg(test)]
mod tests;
