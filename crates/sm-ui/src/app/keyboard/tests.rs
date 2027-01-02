//! crates/sm-ui/src/app/keyboard/tests.rs — 快捷键映射单测。
//!
//! CI 无人值守会话无法把合成按键送进 iced 窗口（PostMessage / keybd_event 两路实测均无效），
//! 因此「按键 → 导航」这一层必须在单测里钉死，像素冒烟只负责「窗口确实画出了东西」。

use iced::keyboard::{
    key::{Named, Physical},
    Event, Key, Location, Modifiers,
};

use super::shortcut;
use crate::app::Message;

fn pressed(key: Key, modifiers: Modifiers, repeat: bool) -> Event {
    Event::KeyPressed {
        key: key.clone(),
        modified_key: key,
        physical_key: Physical::Code(iced::keyboard::key::Code::ArrowRight),
        location: Location::Standard,
        modifiers,
        text: None,
        repeat,
    }
}

fn step_of(msg: Message) -> Option<i32> {
    match msg {
        Message::Navigate(step) => Some(step),
        Message::Noop => None,
        _ => None,
    }
}

#[test]
fn ctrl_arrow_right_moves_next() {
    let msg = shortcut(pressed(
        Key::Named(Named::ArrowRight),
        Modifiers::CTRL,
        false,
    ));
    assert_eq!(step_of(msg), Some(1));
}

#[test]
fn ctrl_arrow_left_moves_prev() {
    let msg = shortcut(pressed(
        Key::Named(Named::ArrowLeft),
        Modifiers::CTRL,
        false,
    ));
    assert_eq!(step_of(msg), Some(-1));
}

#[test]
fn ctrl_tab_moves_next_and_shift_reverses() {
    assert_eq!(
        step_of(shortcut(pressed(
            Key::Named(Named::Tab),
            Modifiers::CTRL,
            false
        ))),
        Some(1)
    );
    assert_eq!(
        step_of(shortcut(pressed(
            Key::Named(Named::Tab),
            Modifiers::CTRL | Modifiers::SHIFT,
            false
        ))),
        Some(-1)
    );
}

#[test]
fn bare_arrows_and_repeat_do_not_navigate() {
    // 无 Ctrl：交给控件（焦点遍历等），本模块不得抢走。
    assert_eq!(
        step_of(shortcut(pressed(
            Key::Named(Named::ArrowRight),
            Modifiers::empty(),
            false
        ))),
        None
    );
    // 长按重复事件不切屏，避免一按跳过十几屏。
    assert_eq!(
        step_of(shortcut(pressed(
            Key::Named(Named::ArrowRight),
            Modifiers::CTRL,
            true
        ))),
        None
    );
    // 其它按键无副作用。
    assert_eq!(
        step_of(shortcut(pressed(
            Key::Character("a".into()),
            Modifiers::CTRL,
            false
        ))),
        None
    );
}
