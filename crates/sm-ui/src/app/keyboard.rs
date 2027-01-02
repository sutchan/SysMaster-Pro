//! crates/sm-ui/src/app/keyboard.rs — 键盘导航（PR-30 无障碍）
//!
//! iced 0.14 的 `keyboard::listen()` 只上报**未被控件消费**的键盘事件
//! （`Status::Ignored`）；侧栏按钮不抢焦点，故 Ctrl+Tab / Ctrl+方向键可稳定生效。
//! 快捷键：
//!   - `Ctrl+Tab` / `Ctrl+ArrowRight`：下一屏
//!   - `Ctrl+Shift+Tab` / `Ctrl+ArrowLeft`：上一屏
//!
//! 屏位集合随界面模式变化（简单版 6 屏 / 专家版 10 屏），由 `navigation` 统一裁决。
//!
//! 本模块只做「事件 → 根消息」映射，切屏逻辑与单测在 `app/navigation.rs`。

use iced::keyboard::{key::Named, Event, Key, Modifiers};
use iced::Subscription;

use super::Message;

/// 全局键盘订阅；无匹配按键时回 `Message::Noop`（无副作用）。
pub(super) fn subscription() -> Subscription<Message> {
    iced::keyboard::listen().map(shortcut)
}

/// 单次按键 → 导航消息。
fn shortcut(event: Event) -> Message {
    if let Event::KeyPressed {
        key,
        modifiers,
        repeat: false,
        ..
    } = event
    {
        if modifiers.contains(Modifiers::CTRL) {
            match key {
                Key::Named(Named::Tab) => {
                    let step = if modifiers.contains(Modifiers::SHIFT) {
                        -1
                    } else {
                        1
                    };
                    return Message::Navigate(step);
                }
                Key::Named(Named::ArrowRight) => return Message::Navigate(1),
                Key::Named(Named::ArrowLeft) => return Message::Navigate(-1),
                _ => {}
            }
        }
    }
    Message::Noop
}

#[cfg(test)]
mod tests;
