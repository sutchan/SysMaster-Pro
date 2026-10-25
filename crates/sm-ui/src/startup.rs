//! crates/sm-ui/src/startup.rs — P1 首屏：启动项管理
//!
//! 消费 `sm_app::collection::{list_startup_items, toggle_startup_item}`，三态如实呈现。
//! 红线（sm-core list_result.rs）：`CollectList.ok=false` 的空列表**不得**渲染成
//! 「本机无启动项」；失败/退化字段必须如实标注。
//! 破坏性操作（启用/禁用）走二次确认，遵循 openspec 交互口径。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Element, Length};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::list_result::CollectList;
use sm_core::models::StartupItem;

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
                self.notice = Some(match res.status {
                    PlatformCallStatus::Failed => format!("操作失败：{}", res.message),
                    _ => match &res.value {
                        Some(r) if r.ok => {
                            format!("「{}」已{}", p.name, if target { "启用" } else { "禁用" })
                        }
                        Some(r) => format!("「{}」未变更：{}", p.name, r.message),
                        None => format!("「{}」未变更（无返回）", p.name),
                    },
                });
                // 写回后以真实后端状态刷新列表。
                self.call = collection::list_startup_items();
            }
        }
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text("启动项管理").size(18u16),
            Space::with_width(Length::Fill),
            button("刷新").on_press(Message::Refresh),
        ]
        .align_y(iced::Alignment::Center)
        .spacing(10u16);

        let mut body = column![header, Space::with_height(12u16)].spacing(8u16);

        // 三态如实呈现（失败原因 / 退化字段）。
        match self.call.status {
            PlatformCallStatus::Failed => {
                body = body.push(text(format!("采集失败：{}", self.call.message)).size(14u16));
            }
            PlatformCallStatus::Fallback => {
                body = body.push(
                    text(format!(
                        "部分数据未接入（退化字段：{}）",
                        self.call.degraded_fields.join("、")
                    ))
                    .size(14u16),
                );
            }
            PlatformCallStatus::Ok => {}
        }

        if let Some(n) = &self.notice {
            body = body.push(text(n.as_str()).size(14u16));
        }

        // 二次确认横幅（破坏性操作）。
        if let Some(p) = &self.pending {
            body = body.push(
                container(
                    row![
                        text(format!(
                            "确认{}「{}」？",
                            if p.enabled { "启用" } else { "禁用" },
                            p.name
                        ))
                        .size(14u16),
                        Space::with_width(Length::Fill),
                        button("确认").on_press(Message::ConfirmToggle),
                        button("取消").on_press(Message::CancelToggle),
                    ]
                    .align_y(iced::Alignment::Center)
                    .spacing(10u16),
                )
                .padding(10u16)
                .width(Length::Fill),
            );
        }

        match &self.call.value {
            None => body = body.push(text("未接入").size(14u16)),
            Some(list) => {
                if !list.ok {
                    // 红线：采集未成功 ⇒ 空列表不等于「本机无数据」。
                    body = body.push(text(format!("未接入：{}", list.message)).size(14u16));
                } else if list.items.is_empty() {
                    body = body.push(text("本机真实数据：0 条启动项").size(14u16));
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
        text("待确认…").size(12u16).into()
    } else {
        button(if item.is_enabled { "禁用" } else { "启用" })
            .on_press(Message::RequestToggle {
                id: item.id.clone(),
                name: item.name.clone(),
                enabled: !item.is_enabled,
            })
            .into()
    };

    container(
        row![
            column![
                text(item.name.as_str()).size(14u16),
                text(format!(
                    "{} · {} · 影响{} · 开机 +{:.1}s",
                    item.item_type, item.publisher, item.impact, item.boot_delay_seconds
                ))
                .size(12u16),
            ]
            .spacing(4u16)
            .width(Length::Fill),
            text(if item.is_enabled {
                "已启用"
            } else {
                "已禁用"
            })
            .size(12u16),
            action,
        ]
        .align_y(iced::Alignment::Center)
        .spacing(10u16),
    )
    .padding(10u16)
    .width(Length::Fill)
    .into()
}
