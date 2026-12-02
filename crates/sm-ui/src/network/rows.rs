//! crates/sm-ui/src/network/rows.rs — 网络连接单行渲染（自 `network.rs` 拆分，保持 200 行门禁）
//!
//! 缺进程名（空串）时显示「—」，不回退成「PID 0」这类伪造值；
//! 本地 / 远端地址按「本地 → 远端」呈现，状态取系统枚举原文。

use iced::widget::{column, container, row, text, Space};
use iced::{Alignment, Element, Length};

use sm_core::models::NetworkConnection;

use crate::i18n::tf;

use super::Message;

/// 单条连接：协议 / 本地 / 远端 / 状态 / 进程。
pub(super) fn connection_row<'a>(c: &'a NetworkConnection) -> Element<'a, Message> {
    let proc = if c.process_name.is_empty() {
        "—".to_string()
    } else {
        format!("{}（PID {}）", c.process_name, c.pid)
    };
    container(
        column![
            row![
                text(c.protocol.as_str()).size(14.0),
                Space::new().width(Length::Fill),
                text(c.state.as_str()).size(12.0),
            ]
            .align_y(Alignment::Center),
            text(format!("{} → {}", c.local_address, c.remote_address)).size(12.0),
            text(tf("net.process", &[("proc", &proc)])).size(12.0),
        ]
        .spacing(4.0),
    )
    .padding(10.0)
    .width(Length::Fill)
    .into()
}
