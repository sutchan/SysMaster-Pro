//! crates/sm-ui/src/tray.rs v1.8.225 — PR-02：Windows 系统托盘（Iced 宿主）
//!
//! 托盘图标复用 `src-tauri/icons/app.ico` 的 32bpp 解码结果（`icons.rs`）；
//! 菜单项「打开 / 退出」经三语 i18n 取得，切换语言后由 `refresh_labels` 同步。
//!
//! 线程模型：托盘事件回调运行在托盘窗口消息泵线程，不能直接触碰 Iced 状态，
//! 因此写入全局动作队列（`Mutex<VecDeque<TrayAction>>`），主线程经 150ms 定时
//! 订阅轮询取出并映射为根消息。`TrayIcon` 内部为 `Rc<RefCell<..>>`（非 `Send`），
//! 只能保存在主线程 `thread_local!` 中。

use std::cell::RefCell;
use std::collections::VecDeque;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex, OnceLock};
use std::time::Duration;

use iced::Subscription;
use tray_icon::menu::{Menu, MenuEvent, MenuEventHandler, MenuItem};
use tray_icon::{MouseButton, MouseButtonState, TrayIcon, TrayIconBuilder, TrayIconEvent};

use crate::app::Message;
use crate::i18n::t;
use crate::window_host::TrayAction;

/// 托盘图标 id（单托盘，便于日志与调试定位）。
const TRAY_ID: &str = "main";
/// 菜单项 id：打开主窗口。
const MENU_OPEN_ID: &str = "tray.open";
/// 菜单项 id：退出应用。
const MENU_QUIT_ID: &str = "tray.quit";
/// 托盘事件轮询周期：缓冲区取出，不跨线程触碰 Iced 状态。
const POLL_INTERVAL: Duration = Duration::from_millis(150);

static AVAILABLE: AtomicBool = AtomicBool::new(false);

/// 托盘是否可用；不可用时关闭窗口必须退出，避免应用无入口存活。
pub fn is_available() -> bool {
    AVAILABLE.load(Ordering::Acquire)
}

/// 托盘存活状态（仅主线程持有；退出时整体 drop 以移除任务栏图标）。
struct TrayState {
    _icon: TrayIcon,
    open: MenuItem,
    quit: MenuItem,
}

thread_local! {
    static TRAY: RefCell<Option<TrayState>> = const { RefCell::new(None) };
}

/// 托盘动作全局队列（托盘线程写入、Iced 主线程取出）。
fn queue() -> &'static Mutex<VecDeque<TrayAction>> {
    static QUEUE: OnceLock<Mutex<VecDeque<TrayAction>>> = OnceLock::new();
    QUEUE.get_or_init(|| Mutex::new(VecDeque::new()))
}

fn push(action: TrayAction) {
    if let Ok(mut guard) = queue().lock() {
        guard.push_back(action);
    }
}

/// 初始化系统托盘（图标 / 菜单 / 事件处理器）；失败返回原因，由调用方如实记录。
pub fn init() -> Result<(), String> {
    let (rgba, width, height) = crate::icons::app_icon_rgba()
        .ok_or_else(|| "托盘初始化失败：内嵌应用图标无法解码".to_string())?;
    let icon = tray_icon::Icon::from_rgba(rgba, width, height)
        .map_err(|e| format!("托盘初始化失败：图标数据非法（{e}）"))?;

    let open = MenuItem::with_id(MENU_OPEN_ID, t("tray.open"), true, None);
    let quit = MenuItem::with_id(MENU_QUIT_ID, t("tray.quit"), true, None);
    let items: [&dyn tray_icon::menu::IsMenuItem; 2] = [&open, &quit];
    let menu =
        Menu::with_items(&items).map_err(|e| format!("托盘初始化失败：菜单创建失败（{e}）"))?;

    let handler: MenuEventHandler = Arc::new(|event: MenuEvent| match event.id.0.as_str() {
        MENU_OPEN_ID => push(TrayAction::Open),
        MENU_QUIT_ID => push(TrayAction::Quit),
        _ => {}
    });
    let _ = MenuEvent::set_event_handler(Some(handler));
    TrayIconEvent::set_event_handler(Some(|event: TrayIconEvent| {
        if let TrayIconEvent::Click {
            button: MouseButton::Left,
            button_state: MouseButtonState::Up,
            ..
        } = event
        {
            push(TrayAction::LeftClick);
        }
    }));

    let tray = TrayIconBuilder::new()
        .with_id(TRAY_ID)
        .with_menu(Box::new(menu))
        .with_icon(icon)
        .with_tooltip(t("tray.tooltip"))
        .with_menu_on_left_click(false)
        .build()
        .map_err(|e| format!("托盘初始化失败：{e}"))?;

    TRAY.with(|cell| {
        *cell.borrow_mut() = Some(TrayState {
            _icon: tray,
            open,
            quit,
        });
    });
    Ok(())
}

/// 语言切换后同步托盘菜单文案（无托盘时跳过）。
pub fn refresh_labels() {
    TRAY.with(|cell| {
        if let Some(state) = cell.borrow().as_ref() {
            state.open.set_text(t("tray.open"));
            state.quit.set_text(t("tray.quit"));
        }
    });
}

/// 退出前移除托盘图标，避免任务栏残留幽灵图标。
pub fn shutdown() {
    TRAY.with(|cell| {
        cell.borrow_mut().take();
    });
}

/// 取出全部待处理的托盘动作。
pub fn take_actions() -> Vec<TrayAction> {
    match queue().lock() {
        Ok(mut guard) => guard.drain(..).collect(),
        Err(_) => Vec::new(),
    }
}

/// 托盘动作轮询订阅（每 [`POLL_INTERVAL`] 触发一次根消息 `TrayPolled`）。
pub fn subscription() -> Subscription<Message> {
    iced::time::every(POLL_INTERVAL).map(|_| Message::TrayPolled)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 队列是进程级全局量，测试间互相可见 ⇒ 各用例只断言「自己压入的相对顺序」。
    #[test]
    fn queued_actions_are_drained_in_order() {
        let _ = take_actions(); // 清掉其他用例残留
        push(TrayAction::Open);
        push(TrayAction::LeftClick);
        push(TrayAction::Quit);
        assert_eq!(
            take_actions(),
            vec![TrayAction::Open, TrayAction::LeftClick, TrayAction::Quit]
        );
        assert!(take_actions().is_empty(), "取出后队列应清空");
    }

    #[test]
    fn actions_are_global_across_threads() {
        let _ = take_actions();
        let handle = std::thread::spawn(|| push(TrayAction::Quit));
        handle.join().unwrap();
        assert_eq!(take_actions(), vec![TrayAction::Quit]);
    }

    #[test]
    fn lifecycle_calls_are_harmless_without_init() {
        // 未调用 init ⇒ 托盘不可用；shutdown/refresh_labels 必须是无害空操作。
        assert!(!is_available(), "未初始化前托盘应不可用");
        shutdown();
        refresh_labels();
        let _ = subscription();
    }
}
