//! crates/sm-ui/src/startup/rows.rs v1.8.211 — 启动项行渲染（自 `startup.rs` 拆分，保持单文件 ≤200 行）
//!
//! 破坏性操作（启用/禁用）入口在此渲染，父模块负责二次确认；
//! F-4（v1.8.204）：全部文案经 `i18n` 取得，后端枚举值经标签映射本地化。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Element, Length};

use sm_core::models::StartupItem;

use super::Message;
use crate::i18n::{self, t, tf};

/// 单行启动项：名称 / 类型 / 发布者 / 影响等级 / 延迟 / 状态 / 开关按钮。
pub fn startup_row<'a>(item: &'a StartupItem, pending_id: Option<&str>) -> Element<'a, Message> {
    let action: Element<'a, Message> = if pending_id == Some(item.id.as_str()) {
        text(t("common.pending")).size(12.0).into()
    } else {
        button(if item.is_enabled {
            t("common.disable")
        } else {
            t("common.enable")
        })
        .on_press(Message::RequestToggle {
            id: item.id.clone(),
            name: item.name.clone(),
            enabled: !item.is_enabled,
        })
        .into()
    };

    let meta = tf(
        "startup.meta",
        &[
            ("type", &i18n::startup_type_label(&item.item_type)),
            ("publisher", &item.publisher),
            ("impact", &i18n::impact_label(&item.impact)),
            ("delay", &format!("+{:.1}s", item.boot_delay_seconds)),
        ],
    );

    container(
        row![
            column![text(item.name.as_str()).size(14.0), text(meta).size(12.0),]
                .spacing(4.0)
                .width(Length::Fill),
            text(if item.is_enabled {
                t("common.enabled")
            } else {
                t("common.disabled")
            })
            .size(12.0),
            action,
        ]
        .align_y(iced::Alignment::Center)
        .spacing(10.0),
    )
    .padding(10.0)
    .width(Length::Fill)
    .into()
}
