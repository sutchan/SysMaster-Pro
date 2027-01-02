//! crates/sm-ui/src/disk_cleanup.rs v1.8.204 — P1：C盘清理（垃圾清理，M-09）
//!
//! 消费 `sm_app::collection::clean_junk`（回收站软删；白名单：系统 Temp /
//! 浏览器缓存 / WinUpdate 下载）。三态如实：失败/退化/未接入原样呈现，禁止编造数字。
//! 初始为中性态（不自动执行清理），仅「开始清理」按钮触发。
//! F-4（v1.8.204）：全部文案经 `i18n` 取得。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Alignment, Element, Length, Task};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::models::cleaner::CleanResult;

use crate::i18n::{t, tf};

#[derive(Debug, Clone)]
pub enum Message {
    Run,
    /// 执行结果回传（异步；清理 / 整理可能持续数秒）。
    Loaded(Box<PlatformCall<CleanResult>>),
}

pub struct State {
    call: PlatformCall<CleanResult>,
}

impl State {
    pub fn new() -> Self {
        Self {
            // 中性态：未执行，不触发真实清理。
            call: PlatformCall::neutral(),
        }
    }

    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::Run => {
                return Task::perform(async { collection::clean_junk() }, |call| {
                    Message::Loaded(Box::new(call))
                });
            }
            Message::Loaded(call) => self.call = *call,
        }
        Task::none()
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.disk_cleanup")).size(18.0),
            Space::new().width(Length::Fill),
            button(t("disk.start")).on_press(Message::Run),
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
            .id("screen:disk_cleanup")
            .width(Length::Fill)
            .into()
    }

    fn status_text(&self) -> String {
        match self.call.status {
            PlatformCallStatus::Failed => tf("disk.failed", &[("msg", &self.call.message)]),
            PlatformCallStatus::Fallback => t("disk.fallback").to_string(),
            PlatformCallStatus::Ok => t("disk.hint").to_string(),
        }
    }
}

fn result_view(r: &CleanResult) -> Element<'_, Message> {
    let mb = r.cleaned_bytes as f64 / (1024.0 * 1024.0);
    container(
        column![
            row![
                text(t("disk.file_count")).width(Length::Fixed(120.0)),
                text(format!("{}", r.file_count))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text(t("disk.freed")).width(Length::Fixed(120.0)),
                text(format!("{:.1} MB", mb))
            ]
            .align_y(Alignment::Center)
            .spacing(10.0),
            row![
                text(t("disk.categories")).width(Length::Fixed(120.0)),
                text(r.categories.join("、"))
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

#[cfg(test)]
mod tests {
    use super::{Message, State};
    use sm_app::PlatformCall;
    use sm_core::models::cleaner::CleanResult;

    fn clean() -> CleanResult {
        CleanResult {
            file_count: 3,
            cleaned_bytes: 2 * 1024 * 1024,
            categories: vec!["%TEMP%".into(), "%WINDIR%\\Temp".into()],
            message: "已软删至回收站".into(),
        }
    }

    #[test]
    fn neutral_state_renders_hint() {
        let state = State::new();
        let _ = state.view();
    }

    #[test]
    fn run_returns_task_and_loaded_fills_result_view() {
        let mut state = State::new();
        let _ = state.update(Message::Run);
        let _ = state.update(Message::Loaded(Box::new(PlatformCall::ok(clean()))));
        let _ = state.view();
    }

    #[test]
    fn failed_and_fallback_states_show_status_text() {
        let mut state = State::new();
        let _ = state.update(Message::Loaded(Box::new(PlatformCall::failed("清理失败"))));
        let _ = state.view();
        let _ = state.update(Message::Loaded(Box::new(PlatformCall::fallback(
            clean(),
            vec!["categories".to_string()],
        ))));
        let _ = state.view();
    }
}
