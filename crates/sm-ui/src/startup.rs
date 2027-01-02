//! crates/sm-ui/src/startup.rs v1.8.211 — P1 首屏：启动项管理
//!
//! 消费 `sm_app::collection::{list_startup_items, toggle_startup_item}`，三态如实呈现；
//! 红线（sm-core list_result.rs）：`CollectList.ok=false` 的空列表**不得**渲染成「本机无启动项」，
//! 失败/退化字段必须如实标注；破坏性操作（启用/禁用）走二次确认；
//! F-4（v1.8.204）：全部文案经 `i18n` 取得，后端枚举值（类型/影响等级）经标签映射本地化。

mod rows;

use iced::widget::{button, column, container, row, text, Space};
use iced::{Element, Length, Task};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::list_result::CollectList;
use sm_core::models::StartupItem;

use crate::i18n::{t, tf};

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
    /// 列表回传（异步；启动项枚举含注册表 / 文件夹 / 服务 / 计划任务四源）。
    Loaded(Box<PlatformCall<CollectList<StartupItem>>>),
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

    /// 清理瞬态（切屏 / 切换语言时由根 `App` 调用）：二次确认与已翻译提示
    /// 均基于操作时快照，跨屏或跨语言保留会变成陈旧上下文。
    pub fn clear_transient(&mut self) {
        self.pending = None;
        self.notice = None;
    }

    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::Refresh => {
                self.pending = None;
                self.notice = None;
                return load_items();
            }
            Message::RequestToggle { id, name, enabled } => {
                self.pending = Some(PendingToggle { id, name, enabled });
                self.notice = None;
            }
            Message::CancelToggle => self.pending = None,
            Message::ConfirmToggle => {
                let Some(p) = self.pending.take() else {
                    return Task::none();
                };
                let target = p.enabled;
                let res = collection::toggle_startup_item(p.id.clone(), target);
                self.notice = Some(match res.status {
                    PlatformCallStatus::Failed => tf("common.op_failed", &[("msg", &res.message)]),
                    _ => match &res.value {
                        // 英文需过去分词（enabled/disabled），中文/繁中需动词（启用/禁用），
                        // 共用 `{action}` 无法同时满足三语 ⇒ 按目标状态选独立模板。
                        Some(r) if r.ok => tf(
                            if target {
                                "startup.toggled_on"
                            } else {
                                "startup.toggled_off"
                            },
                            &[("name", &p.name)],
                        ),
                        Some(r) => tf(
                            "common.unchanged_msg",
                            &[("name", &p.name), ("msg", &r.message)],
                        ),
                        None => tf("common.unchanged_noresp", &[("name", &p.name)]),
                    },
                });
                // 写回后以真实后端状态异步刷新列表，不再阻塞 Iced 主循环。
                return load_items();
            }
            Message::Loaded(call) => self.call = *call,
        }
        Task::none()
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.startup")).size(18.0),
            Space::new().width(Length::Fill),
            button(t("common.refresh")).on_press(Message::Refresh),
        ]
        .align_y(iced::Alignment::Center)
        .spacing(10.0);

        let mut body = column![header, Space::new().height(12.0)].spacing(8.0);

        match self.call.status {
            PlatformCallStatus::Failed => {
                body = body.push(
                    text(tf("common.collect_failed", &[("msg", &self.call.message)])).size(14.0),
                );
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
            let action = if p.enabled {
                t("common.enable")
            } else {
                t("common.disable")
            };
            body = body.push(
                container(
                    row![
                        text(tf(
                            "startup.confirm_toggle",
                            &[("action", action), ("name", &p.name)]
                        ))
                        .size(14.0),
                        Space::new().width(Length::Fill),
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
                    body = body.push(
                        text(tf("common.not_available_msg", &[("msg", &list.message)])).size(14.0),
                    );
                } else if list.items.is_empty() {
                    body = body.push(text(t("startup.empty")).size(14.0));
                } else {
                    let pending_id = self.pending.as_ref().map(|p| p.id.as_str());
                    for item in &list.items {
                        body = body.push(rows::startup_row(item, pending_id));
                    }
                }
            }
        }

        container(body)
            .id("screen:startup")
            .width(Length::Fill)
            .into()
    }
}

/// 后台枚举启动项（四源 IO 不进入 Iced 主循环）。
fn load_items() -> Task<Message> {
    Task::perform(async { collection::list_startup_items() }, |call| {
        Message::Loaded(Box::new(call))
    })
}

#[cfg(test)]
mod tests;
