//! crates/sm-ui/src/disk_cleanup.rs — P1：C盘清理（垃圾清理，M-09）
//!
//! 消费 `sm_app::collection::clean_junk`（回收站软删；白名单：系统 Temp /
//! 浏览器缓存 / WinUpdate 下载）。三态如实：失败/退化/未接入原样呈现，禁止编造数字。
//! 初始为中性态（不自动执行清理），仅「开始清理」按钮触发。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Alignment, Element, Length};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::models::cleaner::CleanResult;

#[derive(Debug, Clone)]
pub enum Message {
    Run,
}

pub struct State {
    call: PlatformCall<CleanResult>,
}

impl State {
    pub fn new() -> Self {
        Self {
            // 中性态：未执行，不触发真实清理。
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
            Message::Run => self.call = collection::clean_junk(),
        }
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text("C盘清理").size(18.0),
            Space::with_width(Length::Fill),
            button("开始清理").on_press(Message::Run),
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
            PlatformCallStatus::Failed => format!("清理失败：{}", self.call.message),
            PlatformCallStatus::Fallback => "部分清理未接入".to_string(),
            PlatformCallStatus::Ok => "尚未清理（点击「开始清理」）".to_string(),
        }
    }
}

fn result_view(r: &CleanResult) -> Element<'_, Message> {
    let mb = r.cleaned_bytes as f64 / (1024.0 * 1024.0);
    container(
        column![
            row![
                text("清理文件数").width(Length::Fixed(120.0)),
                text(format!("{}", r.file_count))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text("释放空间").width(Length::Fixed(120.0)),
                text(format!("{:.1} MB", mb))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text("分类").width(Length::Fixed(120.0)),
                text(r.categories.join("、"))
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
