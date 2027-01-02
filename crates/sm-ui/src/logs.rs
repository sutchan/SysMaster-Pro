//! crates/sm-ui/src/logs.rs v1.8.224 — P2 专家屏：日志查看（PR-19 接线）
//!
//! 读取真实日志文件 `%LOCALAPPDATA%\SysMaster-Pro\logs\app.log`（最近 200 行），
//! 支持关键字过滤与轮转归档索引；文件不存在时显示空态而非虚构条目。
//! 写入方见 `sm_core::maintenance::log::append`（PR-18：脱敏 + 时间戳 + 轮转）。
//!
//! 语义化标识：容器 `screen:logs`、按钮 `btn:logs:*` / 输入 `input:logs:filter`。
//! F-4（v1.8.204）：全部文案经 `i18n` 取得。

use std::path::PathBuf;

use iced::widget::{
    button, column, container, row, text, text_input, tooltip, tooltip::Position, Space,
};
use iced::{Alignment, Element, Length};

use sm_core::maintenance::log::{archives, default_dir, default_path, read_recent};
use sm_core::maintenance::{LogArchive, LogManager};

use crate::i18n::{t, tf};

const RECENT_LINES: usize = 200;

#[derive(Debug, Clone)]
pub enum Message {
    Refresh,
    FilterChanged(String),
    SampleChanged(String),
    Sanitize,
}

pub struct State {
    archive: LogArchive,
    lines: Vec<String>,
    filter: String,
    sample: String,
    preview: Option<String>,
    error: Option<String>,
}

impl State {
    pub fn new() -> Self {
        let mut st = Self {
            archive: LogArchive::default(),
            lines: Vec::new(),
            filter: String::new(),
            sample: String::new(),
            preview: None,
            error: None,
        };
        st.reload();
        st
    }

    pub fn update(&mut self, message: Message) {
        match message {
            Message::Refresh => self.reload(),
            Message::FilterChanged(s) => self.filter = s,
            Message::SampleChanged(s) => {
                self.sample = s;
                self.preview = None;
            }
            Message::Sanitize => {
                self.preview = Some(LogManager::sanitize_line(&self.sample));
            }
        }
    }

    /// 重新读取当前日志与归档索引；读取失败如实留存原因（不清空为“无日志”）。
    fn reload(&mut self) {
        self.error = None;
        self.lines = match default_path() {
            Some(path) => match read_recent(&path, RECENT_LINES) {
                Ok(v) => v,
                Err(e) => {
                    self.error = Some(tf("logs.read_error", &[("msg", &e.to_string())]));
                    Vec::new()
                }
            },
            None => {
                self.error = Some(t("logs.no_dir").to_string());
                Vec::new()
            }
        };
        self.archive = default_dir().map(|d| archives(&d)).unwrap_or_default();
    }

    fn visible_lines(&self) -> Vec<&str> {
        let needle = self.filter.trim().to_lowercase();
        self.lines
            .iter()
            .map(String::as_str)
            .filter(|line| needle.is_empty() || line.to_lowercase().contains(&needle))
            .collect()
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.logs")).size(18.0),
            Space::new().width(Length::Fill),
            tooltip(
                button(t("logs.refresh_archive")).on_press(Message::Refresh),
                text("btn:logs:refresh-archive"),
                Position::Bottom,
            ),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let path_line = default_path()
            .map(|p: PathBuf| p.display().to_string())
            .unwrap_or_else(|| t("logs.no_dir").to_string());

        let visible = self.visible_lines();
        let body_text = match &self.error {
            Some(e) => e.clone(),
            None if self.lines.is_empty() => t("logs.empty").to_string(),
            // 有日志但过滤后为空：必须显示「无匹配」，不能渲染成空白。
            None if visible.is_empty() => t("logs.no_match").to_string(),
            None => visible.join("\n"),
        };

        let body = column![
            header,
            text(path_line).size(11.0),
            row![
                text_input(t("logs.filter_placeholder"), &self.filter)
                    .id("input:logs:filter")
                    .on_input(Message::FilterChanged)
                    .width(Length::Fill),
                text(tf("logs.line_count", &[("n", &visible.len().to_string())])).size(12.0),
            ]
            .spacing(10.0)
            .align_y(Alignment::Center),
            container(text(body_text).size(12.0))
                .padding(10.0)
                .width(Length::Fill),
            Space::new().height(10.0),
            text(t("logs.sanitize_title")).size(14.0),
            row![
                text_input(t("logs.sanitize_placeholder"), &self.sample)
                    .id("input:logs:sanitize")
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
            match &self.preview {
                Some(p) => text(tf("logs.sanitize_result", &[("r", p)])).size(13.0),
                None => text(t("logs.sanitize_idle")).size(12.0),
            },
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

        container(body).id("screen:logs").width(Length::Fill).into()
    }
}

#[cfg(test)]
mod tests;
