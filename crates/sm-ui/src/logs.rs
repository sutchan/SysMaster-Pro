//! crates/sm-ui/src/logs.rs v1.8.211 — P2 专家屏：日志查看
//!
//! ⚠️ 能力边界（如实呈现，不虚构）：
//! - **日志文件读取未接入**：Rust 侧目前只有日志**脱敏**能力（`sm_core::maintenance::LogManager`）
//!   与**归档索引**结构（`LogArchive`），尚无日志写入方与文件读取实现；
//!   故本屏不显示「日志文件列表」，而是明确标注未接入（避免「虚假成功」反模式）。
//! - **脱敏预览为已接入的真实能力**：对任意一行文本执行脱敏，用于核对敏感信息遮蔽规则。
//!
//! 语义化标识：容器 `screen:logs`、按钮 `btn:logs:*`。
//! F-4（v1.8.204）：全部文案经 `i18n` 取得。

use iced::widget::{
    button, column, container, row, text, text_input, tooltip, tooltip::Position, Space,
};
use iced::{Alignment, Element, Length};

use sm_core::maintenance::{LogArchive, LogManager};

use crate::i18n::{t, tf};

#[derive(Debug, Clone)]
pub enum Message {
    SampleChanged(String),
    Sanitize,
    RefreshArchive,
}

pub struct State {
    archive: LogArchive,
    sample: String,
    preview: Option<String>,
}

impl State {
    pub fn new() -> Self {
        Self {
            archive: LogArchive::from_entries(Vec::new()),
            sample: String::new(),
            preview: None,
        }
    }

    pub fn update(&mut self, message: Message) {
        match message {
            Message::SampleChanged(s) => {
                self.sample = s;
                self.preview = None;
            }
            Message::Sanitize => {
                // 真实能力：对输入行执行脱敏（敏感信息遮蔽）。
                self.preview = Some(LogManager::sanitize_line(&self.sample));
            }
            Message::RefreshArchive => {
                // 归档索引当前无写入方 ⇒ 维持空索引并如实标注，不伪造条目。
                self.archive = LogArchive::from_entries(Vec::new());
            }
        }
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.logs")).size(18.0),
            Space::with_width(Length::Fill),
            tooltip(
                button(t("logs.refresh_archive")).on_press(Message::RefreshArchive),
                text("btn:logs:refresh-archive"),
                Position::Bottom,
            ),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let body = column![
            header,
            Space::with_height(10.0),
            // 能力边界声明（避免用户误以为日志文件已接入）。
            container(
                column![
                    text(t("logs.not_available_title")).size(14.0),
                    text(t("logs.not_available_desc")).size(12.0),
                ]
                .spacing(4.0),
            )
            .padding(10.0)
            .width(Length::Fill),
            Space::with_height(10.0),
            text(t("logs.sanitize_title")).size(14.0),
            row![
                text_input(t("logs.sanitize_placeholder"), &self.sample)
                    .on_input(Message::SampleChanged)
                    .width(Length::Fill),
                tooltip(
                    button(t("logs.sanitize")).on_press(Message::Sanitize),
                    text("btn:logs:sanitize"),
                    Position::Bottom,
                ),
            ]
            .spacing(10.0)
            .align_y(Alignment::Center),
            Space::with_height(8.0),
            match &self.preview {
                Some(p) => text(tf("logs.sanitize_result", &[("r", p)])).size(13.0),
                None => text(t("logs.sanitize_idle")).size(12.0),
            },
            Space::with_height(12.0),
            text(tf(
                "logs.archive_count",
                &[("n", &self.archive.len().to_string())]
            ))
            .size(13.0),
            text(
                self.archive
                    .entries()
                    .iter()
                    .map(|e| format!("{} · {} · {} B", e.name, e.created_at, e.size_bytes))
                    .collect::<Vec<_>>()
                    .join("\n"),
            )
            .size(12.0),
        ]
        .spacing(8.0);

        container(body)
            .id(container::Id::new("screen:logs"))
            .width(Length::Fill)
            .into()
    }
}
