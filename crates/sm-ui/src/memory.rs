//! crates/sm-ui/src/memory.rs v1.8.204 — P1：内存清理（内存整理，M-09）
//!
//! 消费 `sm_app::collection::trim_memory`（工作集回收）。三态如实呈现。
//! 初始为中性态（不自动执行），仅「整理内存」按钮触发。
//! F-4（v1.8.204）：全部文案经 `i18n` 取得。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Alignment, Element, Length, Task};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::models::maintenance::TrimResult;

use crate::i18n::{t, tf};

#[derive(Debug, Clone)]
pub enum Message {
    Run,
    /// 执行结果回传（异步；清理 / 整理可能持续数秒）。
    Loaded(Box<PlatformCall<TrimResult>>),
}

pub struct State {
    call: PlatformCall<TrimResult>,
}

impl State {
    pub fn new() -> Self {
        Self {
            call: PlatformCall::neutral(),
        }
    }

    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::Run => {
                return Task::perform(async { collection::trim_memory() }, |call| {
                    Message::Loaded(Box::new(call))
                });
            }
            Message::Loaded(call) => self.call = *call,
        }
        Task::none()
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.memory")).size(18.0),
            Space::new().width(Length::Fill),
            button(t("mem.trim")).on_press(Message::Run),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let body: Element<'_, Message> = match &self.call.value {
            Some(r) => result_view(r),
            None => container(text(self.status_text()).size(14.0))
                .width(Length::Fill)
                .into(),
        };

        container(column![header, Space::new().height(12.0), body])
            .id("screen:memory")
            .width(Length::Fill)
            .into()
    }

    fn status_text(&self) -> String {
        match self.call.status {
            PlatformCallStatus::Failed => tf("mem.failed", &[("msg", &self.call.message)]),
            PlatformCallStatus::Fallback => t("mem.fallback").to_string(),
            PlatformCallStatus::Ok => t("mem.hint").to_string(),
        }
    }
}

fn result_view(r: &TrimResult) -> Element<'_, Message> {
    container(
        column![
            row![
                text(t("mem.trimmed")).width(Length::Fixed(120.0)),
                text(format!("{}", r.trimmed_count))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text(t("mem.failed_count")).width(Length::Fixed(120.0)),
                text(format!("{}", r.failed_count))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text(t("mem.freed_ws")).width(Length::Fixed(120.0)),
                text(format!("{:.1} MB", r.freed_mb))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text(t("common.description")).width(Length::Fixed(120.0)),
                text(r.message.as_str())
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
        ]
        .spacing(8.0),
    )
    .padding(12.0)
    .width(Length::Fill)
    .into()
}
