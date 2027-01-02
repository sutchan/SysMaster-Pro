//! crates/sm-ui/src/optimize.rs v1.8.204 — P1：系统优化（指标快照 + 清理/整理快捷动作）
//!
//! 聚合：实时指标（`collect_metrics`，点击刷新后异步取）+ 垃圾清理（`clean_junk`）+
//! 内存整理（`trim_memory`）。三者初始均为中性态（不自动执行），由按钮触发。
//! 三态如实：每项 PlatformCall 独立呈现，缺测/失败原样标注。
//! F-4（v1.8.204）：全部文案经 `i18n` 取得。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Alignment, Element, Length, Task};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::models::cleaner::CleanResult;
use sm_core::models::maintenance::TrimResult;
use sm_core::models::SystemMetric;

use crate::i18n::{t, tf};

#[derive(Debug, Clone)]
pub enum Message {
    RefreshMetrics,
    RunClean,
    RunTrim,
    /// 指标快照回传（异步；含 1 秒网络采样）。
    MetricsLoaded(Box<PlatformCall<SystemMetric>>),
    /// 垃圾清理结果回传（异步）。
    CleanLoaded(Box<PlatformCall<CleanResult>>),
    /// 内存整理结果回传（异步）。
    TrimLoaded(Box<PlatformCall<TrimResult>>),
}

pub struct State {
    metric: PlatformCall<SystemMetric>,
    clean: PlatformCall<CleanResult>,
    trim: PlatformCall<TrimResult>,
}

impl State {
    pub fn new() -> Self {
        Self {
            // 指标初始化保持中性态：`collect_metrics` 含 1 秒网络双采样，
            // 启动期在概览屏已采一次，此处再采会让窗口出现前多阻塞 1 秒。
            metric: PlatformCall::neutral(),
            clean: PlatformCall::neutral(),
            trim: PlatformCall::neutral(),
        }
    }

    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::RefreshMetrics => {
                return Task::perform(async { collection::collect_metrics() }, |call| {
                    Message::MetricsLoaded(Box::new(call))
                });
            }
            Message::RunClean => {
                return Task::perform(async { collection::clean_junk() }, |call| {
                    Message::CleanLoaded(Box::new(call))
                });
            }
            Message::RunTrim => {
                return Task::perform(async { collection::trim_memory() }, |call| {
                    Message::TrimLoaded(Box::new(call))
                });
            }
            Message::MetricsLoaded(call) => self.metric = *call,
            Message::CleanLoaded(call) => self.clean = *call,
            Message::TrimLoaded(call) => self.trim = *call,
        }
        Task::none()
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.optimize")).size(18.0),
            Space::new().width(Length::Fill),
            button(t("opt.refresh_metrics")).on_press(Message::RefreshMetrics),
            button(t("opt.clean_junk")).on_press(Message::RunClean),
            button(t("mem.trim")).on_press(Message::RunTrim),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let mut body = column![header, Space::new().height(12.0)].spacing(8.0);
        body = body.push(metric_block(&self.metric));
        body = body.push(clean_block(&self.clean));
        body = body.push(trim_block(&self.trim));

        container(body)
            .id("screen:optimize")
            .width(Length::Fill)
            .into()
    }
}

fn metric_block(call: &PlatformCall<SystemMetric>) -> Element<'_, Message> {
    let inner: Element<'_, Message> = match &call.value {
        Some(m) => container(
            column![
                kv("CPU", pct(m.cpu_percent)),
                kv(t("dash.ram_usage"), pct(m.ram_percent())),
                kv(t("dash.disk_usage"), pct(m.disk_percent())),
                kv(t("dash.health"), score(m.health_score)),
            ]
            .spacing(6.0),
        )
        .padding(12.0)
        .width(Length::Fill)
        .into(),
        None => container(text(status_text(call)).size(14.0))
            .padding(12.0)
            .width(Length::Fill)
            .into(),
    };
    container(column![text(t("dash.realtime")).size(14.0), inner].spacing(4.0))
        .width(Length::Fill)
        .into()
}

fn clean_block(call: &PlatformCall<CleanResult>) -> Element<'_, Message> {
    let inner: Element<'_, Message> = match &call.value {
        Some(r) => container(
            column![
                kv(t("disk.file_count"), format!("{}", r.file_count)),
                kv(
                    t("disk.freed"),
                    format!("{:.1} MB", r.cleaned_bytes as f64 / (1024.0 * 1024.0)),
                ),
                kv(t("common.description"), r.message.clone()),
            ]
            .spacing(6.0),
        )
        .padding(12.0)
        .width(Length::Fill)
        .into(),
        None => container(text(status_text(call)).size(14.0))
            .padding(12.0)
            .width(Length::Fill)
            .into(),
    };
    container(column![text(t("opt.clean_block")).size(14.0), inner].spacing(4.0))
        .width(Length::Fill)
        .into()
}

fn trim_block(call: &PlatformCall<TrimResult>) -> Element<'_, Message> {
    let inner: Element<'_, Message> = match &call.value {
        Some(r) => container(
            column![
                kv(t("mem.trimmed"), format!("{}", r.trimmed_count)),
                kv(t("mem.failed_count"), format!("{}", r.failed_count)),
                kv(t("mem.freed_ws"), format!("{:.1} MB", r.freed_mb)),
                kv(t("common.description"), r.message.clone()),
            ]
            .spacing(6.0),
        )
        .padding(12.0)
        .width(Length::Fill)
        .into(),
        None => container(text(status_text(call)).size(14.0))
            .padding(12.0)
            .width(Length::Fill)
            .into(),
    };
    container(column![text(t("opt.trim_block")).size(14.0), inner].spacing(4.0))
        .width(Length::Fill)
        .into()
}

fn kv<'a>(label: &'a str, value: String) -> Element<'a, Message> {
    row![text(label).width(Length::Fixed(120.0)), text(value)]
        .align_y(Alignment::Center)
        .spacing(10.0)
        .into()
}

fn pct(v: Option<f64>) -> String {
    match v {
        Some(x) => format!("{:.1}%", x),
        None => t("common.not_available").to_string(),
    }
}

fn score(v: Option<i64>) -> String {
    match v {
        Some(x) => format!("{}/100", x),
        None => t("common.not_available").to_string(),
    }
}

fn status_text<T>(call: &PlatformCall<T>) -> String {
    match call.status {
        PlatformCallStatus::Failed => tf("common.failed", &[("msg", &call.message)]),
        PlatformCallStatus::Fallback => t("common.degraded_short").to_string(),
        PlatformCallStatus::Ok => t("opt.idle").to_string(),
    }
}

#[cfg(test)]
mod tests;
