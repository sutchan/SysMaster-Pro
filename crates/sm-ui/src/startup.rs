//! crates/sm-ui/src/startup.rs v1.8.204 — P1 首屏：启动项管理
//!
//! 消费 `sm_app::collection::{list_startup_items, toggle_startup_item}`，三态如实呈现；
//! 红线（sm-core list_result.rs）：`CollectList.ok=false` 的空列表**不得**渲染成「本机无启动项」，
//! 失败/退化字段必须如实标注；破坏性操作（启用/禁用）走二次确认；
//! F-4（v1.8.204）：全部文案经 `i18n` 取得，后端枚举值（类型/影响等级）经标签映射本地化。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Element, Length};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::list_result::CollectList;
use sm_core::models::StartupItem;

use crate::i18n::{self, t, tf};

#[derive(Debug, Clone)]
pub enum Message {
    Refresh,
    /// 请求开关（进入二次确认）。
    RequestToggle {
        id: String,
        name: String,
        enabled: bool,
    },
    ConfirmToggle,
    CancelToggle,
}

/// 待确认的开关操作。
struct PendingToggle {
    id: String,
    name: String,
    enabled: bool,
}

pub struct State {
    call: PlatformCall<CollectList<StartupItem>>,
    pending: Option<PendingToggle>,
    notice: Option<String>,
}

impl State {
    pub fn new() -> Self {
        Self {
            call: collection::list_startup_items(),
            pending: None,
            notice: None,
        }
    }

    pub fn update(&mut self, message: Message) {
        match message {
            Message::Refresh => {
                self.call = collection::list_startup_items();
                self.pending = None;
                self.notice = None;
            }
            Message::RequestToggle { id, name, enabled } => {
                self.pending = Some(PendingToggle { id, name, enabled });
                self.notice = None;
            }
            Message::CancelToggle => self.pending = None,
            Message::ConfirmToggle => {
                let Some(p) = self.pending.take() else {
                    return;
                };
                let target = p.enabled;
                let res = collection::toggle_startup_item(p.id.clone(), target);
                let action = if target { t("common.enable") } else { t("common.disable") };
                self.notice = Some(match res.status {
                    PlatformCallStatus::Failed => tf("common.op_failed", &[("msg", &res.message)]),
                    _ => match &res.value {
                        Some(r) if r.ok => {
                            tf("startup.toggled_ok", &[("name", &p.name), ("action", action)])
                        }
                        Some(r) => tf("common.unchanged_msg", &[("name", &p.name), ("msg", &r.message)]),
                        None => tf("common.unchanged_noresp", &[("name", &p.name)]),
                    },
                });
                // 写回后以真实后端状态刷新列表。
                self.call = collection::list_startup_items();
            }
        }
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.startup")).size(18.0),
            Space::with_width(Length::Fill),
            button(t("common.refresh")).on_press(Message::Refresh),
        ]
        .align_y(iced::Alignment::Center)
        .spacing(10.0);

        let mut body = column![header, Space::with_height(12.0)].spacing(8.0);

        match self.call.status {
            PlatformCallStatus::Failed => {
                body = body
                    .push(text(tf("common.collect_failed", &[("msg", &self.call.message)])).size(14.0));
            }
            PlatformCallStatus::Fallback => {
                let fields = self.call.degraded_fields.join("、");
                body = body.push(text(tf("common.degraded", &[("fields", &fields)])).size(14.0));
            }
            PlatformCallStatus::Ok => {}
        }

        if let Some(n) = &self.notice {
            body = body.push(text(n.as_str()).size(14.0));
        }

        // 二次确认横幅（破坏性操作）。
        if let Some(p) = &self.pending {
            let action = if p.enabled { t("common.enable") } else { t("common.disable") };
            body = body.push(
                container(
                    row![
                        text(tf("startup.confirm_toggle", &[("action", action), ("name", &p.name)]))
                            .size(14.0),
                        Space::with_width(Length::Fill),
                        button(t("common.confirm")).on_press(Message::ConfirmToggle),
                        button(t("common.cancel")).on_press(Message::CancelToggle),
                    ]
                    .align_y(iced::Alignment::Center)
                    .spacing(10.0),
                )
                .padding(10.0)
                .width(Length::Fill),
            );
        }

        match &self.call.value {
            None => body = body.push(text(t("common.not_available")).size(14.0)),
            Some(list) => {
                if !list.ok {
                    // 红线：采集未成功 ⇒ 空列表不等于「本机无数据」。
                    body = body.push(text(tf("common.not_available_msg", &[("msg", &list.message)])).size(14.0));
                } else if list.items.is_empty() {
                    body = body.push(text(t("startup.empty")).size(14.0));
                } else {
                    let pending_id = self.pending.as_ref().map(|p| p.id.as_str());
                    for item in &list.items {
                        body = body.push(startup_row(item, pending_id));
                    }
                }
            }
        }

        container(body).width(Length::Fill).into()
    }
}

fn startup_row<'a>(item: &'a StartupItem, pending_id: Option<&str>) -> Element<'a, Message> {
    let action: Element<'a, Message> = if pending_id == Some(item.id.as_str()) {
        text(t("common.pending")).size(12.0).into()
    } else {
        button(if item.is_enabled { t("common.disable") } else { t("common.enable") })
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
            column![
                text(item.name.as_str()).size(14.0),
                text(meta).size(12.0),
            ]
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
