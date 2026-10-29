//! crates/sm-ui/src/dashboard.rs — 系统概览屏（P0：接 collect_metrics；P1 完善）
//!
//! 数据契约红线：PlatformCall 三态原样呈现；SystemMetric 字段为 Option，
//! 缺测一律渲染「未接入」，禁止以 0/默认值兜底（见 sm-core models/metric.rs）。
//! iced 0.14：widget 尺寸/间距/内边距参数均为 f32。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Alignment, Element, Length};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::models::SystemMetric;

#[derive(Debug, Clone)]
pub enum Message {
    Refresh,
}

pub struct State {
    call: PlatformCall<SystemMetric>,
}

impl State {
    pub fn new() -> Self {
        Self {
            call: collection::collect_metrics(),
        }
    }

    pub fn update(&mut self, message: Message) {
        match message {
            Message::Refresh => self.call = collection::collect_metrics(),
        }
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text("实时指标").size(18.0),
            Space::with_width(Length::Fill),
            button("刷新").on_press(Message::Refresh),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let body: Element<'_, Message> = match &self.call.value {
            Some(m) => grid(m),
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
            PlatformCallStatus::Failed => format!("采集失败：{}", self.call.message),
            PlatformCallStatus::Fallback => "部分数据未接入".to_string(),
            PlatformCallStatus::Ok => "暂无数据".to_string(),
        }
    }
}

/// 两列卡片网格：逐项展示已确认存在的 SystemMetric 字段；缺测一律「未接入」。
fn grid(m: &SystemMetric) -> Element<'_, Message> {
    column![
        row![
            metric_card("CPU 占用", pct(m.cpu_percent)),
            metric_card("CPU 频率", ghz(m.cpu_freq_ghz)),
        ]
        .spacing(8.0),
        row![
            metric_card("内存占用", pct(m.ram_percent())),
            metric_card("内存容量", gb_pair(m.ram_used_gb, m.ram_total_gb)),
        ]
        .spacing(8.0),
        row![
            metric_card("磁盘占用", pct(m.disk_percent())),
            metric_card("磁盘容量", gb_pair(m.disk_used_gb, m.disk_total_gb)),
        ]
        .spacing(8.0),
        row![
            metric_card("网络下行", mbs(m.net_download_mbs)),
            metric_card("网络上行", mbs(m.net_upload_mbs)),
        ]
        .spacing(8.0),
        metric_card("健康度", score(m.health_score)),
    ]
    .spacing(8.0)
    .into()
}

fn pct(v: Option<f64>) -> String {
    match v {
        Some(x) => format!("{:.1}%", x),
        None => "未接入".to_string(),
    }
}

fn mbs(v: Option<f64>) -> String {
    match v {
        Some(x) => format!("{:.1} MB/s", x),
        None => "未接入".to_string(),
    }
}

fn ghz(v: Option<f64>) -> String {
    match v {
        Some(x) => format!("{:.2} GHz", x),
        None => "未接入".to_string(),
    }
}

fn gb_pair(u: Option<f64>, t: Option<f64>) -> String {
    match (u, t) {
        (Some(u), Some(t)) => format!("{:.1} / {:.1} GB", u, t),
        _ => "未接入".to_string(),
    }
}

fn score(v: Option<i64>) -> String {
    match v {
        Some(x) => format!("{}/100", x),
        None => "未接入".to_string(),
    }
}

fn metric_card<'a>(label: &'a str, value: String) -> Element<'a, Message> {
    container(
        row![text(label).width(Length::Fixed(120.0)), text(value)]
            .align_y(Alignment::Center)
            .spacing(10.0),
    )
    .padding(12.0)
    .width(Length::Fill)
    .into()
}
