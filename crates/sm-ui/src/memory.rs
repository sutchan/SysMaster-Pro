//! crates/sm-ui/src/memory.rs — P1：内存清理（内存整理，M-09）
//!
//! 消费 `sm_app::collection::trim_memory`（工作集回收）。三态如实呈现。
//! 初始为中性态（不自动执行），仅「整理内存」按钮触发。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Alignment, Element, Length};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::models::maintenance::TrimResult;

#[derive(Debug, Clone)]
pub enum Message {
    Run,
}

pub struct State {
    call: PlatformCall<TrimResult>,
}

impl State {
    pub fn new() -> Self {
        Self {
            call: PlatformCall {
                status: PlatformCallStatus::Ok,
                value: None,
                message: String::new(),
                degraded_fields: Vec::new(),
            },
        }
    }

    pub fn update(&mut self, message: Message) {
        match message {
            Message::Run => self.call = collection::trim_memory(),
        }
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text("内存清理").size(18.0),
            Space::with_width(Length::Fill),
            button("整理内存").on_press(Message::Run),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let body: Element<'_, Message> = match &self.call.value {
            Some(r) => result_view(r),
            None => container(text(self.status_text()).size(14.0))
                .width(Length::Fill)
                .into(),
        };

        container(column![header, Space::with_height(12.0), body])
            .width(Length::Fill)
            .into()
    }

    fn status_text(&self) -> String {
        match self.call.status {
            PlatformCallStatus::Failed => format!("整理失败：{}", self.call.message),
            PlatformCallStatus::Fallback => "部分整理未接入".to_string(),
            PlatformCallStatus::Ok => "尚未整理（点击「整理内存」）".to_string(),
        }
    }
}

fn result_view(r: &TrimResult) -> Element<'_, Message> {
    container(
        column![
            row![
                text("成功回收进程").width(Length::Fixed(120.0)),
                text(format!("{}", r.trimmed_count))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text("失败进程").width(Length::Fixed(120.0)),
                text(format!("{}", r.failed_count))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text("释放工作集").width(Length::Fixed(120.0)),
                text(format!("{:.1} MB", r.freed_mb))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text("说明").width(Length::Fixed(120.0)),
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
