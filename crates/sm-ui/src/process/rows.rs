//! crates/sm-ui/src/process/rows.rs v1.8.204 — 进程行渲染（自 `process.rs` 拆分，保持单文件 ≤200 行）
//!
//! 破坏性操作（结束进程）入口在此渲染：受保护进程不提供结束按钮（sm-sys 侧亦会拒绝），
//! 待确认进程显示「待确认…」；`Tooltip` 文本作为稳定元素标识（`btn:process:terminate:<pid>`）。
//! F-4（v1.8.204）：全部文案经 `i18n` 取得。

use iced::widget::{button, column, container, row, text, tooltip, tooltip::Position, Space};
use iced::{Alignment, Element, Length};

use sm_core::models::ProcessInfo;

use super::{Message, PendingTerminate};
use crate::i18n::t;

/// 单行进程：名称 / PID / CPU / 工作集 / 受保护标记 / 结束按钮。
pub fn process_row<'a>(
    item: &'a ProcessInfo,
    pending: Option<&PendingTerminate>,
) -> Element<'a, Message> {
    let cpu = match item.cpu_percent {
        Some(v) => format!("{v:.1}%"),
        None => t("common.unmeasured").to_string(),
    };
    let mem = match item.working_set_mb {
        Some(v) => format!("{v:.1} MB"),
        None => t("common.unmeasured").to_string(),
    };
    let protected = item.is_system;

    let action: Element<'a, Message> = if pending.is_some_and(|p| p.pid == item.pid) {
        text(t("common.pending")).size(12.0).into()
    } else if protected {
        // 受保护进程：如实标注，不提供结束入口（sm-sys 侧亦会拒绝）。
        text(t("proc.protected")).size(12.0).into()
    } else {
        tooltip(
            button(t("proc.end")).on_press(Message::RequestTerminate {
                pid: item.pid,
                name: item.name.clone(),
            }),
            text(format!("btn:process:terminate:{}", item.pid)),
            Position::Bottom,
        )
        .into()
    };

    container(
        row![
            column![
                text(item.name.as_str()).size(14.0),
                text(format!("PID {} · CPU {} · {}", item.pid, cpu, mem)).size(12.0),
            ]
            .spacing(4.0)
            .width(Length::Fill),
            action,
        ]
        .align_y(Alignment::Center)
        .spacing(10.0),
    )
    .padding(10.0)
    .width(Length::Fill)
    .into()
}
