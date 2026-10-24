//! crates/sm-ui/src/dashboard.rs — 系统概览屏（P0：接 collect_metrics）
//!
//! 数据契约红线：PlatformCall 三态原样呈现；SystemMetric 字段为 Option，
//! 缺测一律渲染「未接入」，禁止以 0/默认值兜底（见 sm-core models/metric.rs）。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Element, Length};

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
            text("实时指标").size(18u16),
            Space::with_width(Length::Fill),
            button("刷新").on_press(Message::Refresh),
        ]
        .align_y(iced::Alignment::Center)
        .spacing(10u16);

        let cards = match &self.call.value {
            Some(m) => column![
                metric_card("CPU", pct(m.cpu_percent)),
                metric_card("内存", pct(m.ram_percent())),
                metric_card("磁盘", pct(m.disk_percent())),
                metric_card("网络下载", mbs(m.net_download_mbs)),
                metric_card("健康度", score(m.health_score)),
            ]
            .spacing(8u16),
            None => column![text(self.status_text()).size(14u16)],
        };

        container(column![header, Space::with_height(12u16), cards])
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

fn score(v: Option<i64>) -> String {
    match v {
        Some(x) => format!("{}/100", x),
        None => "未接入".to_string(),
    }
}

fn metric_card<'a>(label: &'a str, value: String) -> Element<'a, Message> {
    container(
        row![text(label).width(Length::Fixed(120.0)), text(value)]
            .align_y(iced::Alignment::Center)
            .spacing(10u16),
    )
    .padding(12u16)
    .width(Length::Fill)
    .into()
}
