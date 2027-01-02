//! crates/sm-ui/src/dashboard.rs v1.8.211 — 系统概览屏（P0：接 collect_metrics；P1 完善）
//!
//! 数据契约红线：PlatformCall 三态原样呈现；SystemMetric 字段为 Option，
//! 缺测一律渲染「未接入」，禁止以 0/默认值兜底（见 sm-core models/metric.rs）。
//! iced 0.14：widget 尺寸/间距/内边距参数均为 f32。
//! F-4（v1.8.204）：全部文案经 `i18n::t()` / `i18n::tf()` 取得。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Alignment, Element, Length, Task};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::models::SystemMetric;

use crate::i18n::{t, tf};

#[derive(Debug, Clone)]
pub enum Message {
    Refresh,
    /// 采集结果回传（`Task::perform` 在后台线程完成后下发）。
    ///
    /// 装箱：`PlatformCall<SystemMetric>` ≥ 320 字节，与无载荷变体差距过大
    /// （clippy `large_enum_variant`）；消息会在主循环里逐条搬运，不宜压大栈帧。
    Loaded(Box<PlatformCall<SystemMetric>>),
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

    /// 交互期采集经 `Task::perform` 异步执行。
    ///
    /// `collect_metrics` 内部要枚举进程 / 网络 / 磁盘，同步跑在 Iced 主循环上会让
    /// 窗口在刷新期间无响应（`ui-component-spec.md` §5.2 禁止 update 内阻塞）。
    /// 首帧仍由 `new()` 同步取一次（窗口尚未显示，且 `iced::application` 的 boot
    /// 不支持返回 `Task`，见 `main.rs`）。
    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::Refresh => {
                return Task::perform(async { collection::collect_metrics() }, |call| {
                    Message::Loaded(Box::new(call))
                });
            }
            Message::Loaded(call) => self.call = *call,
        }
        Task::none()
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("dash.realtime")).size(18.0),
            Space::new().width(Length::Fill),
            button(t("common.refresh")).on_press(Message::Refresh),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let body: Element<'_, Message> = match &self.call.value {
            Some(m) => grid(m),
            None => container(text(self.status_text()).size(14.0))
                .width(Length::Fill)
                .into(),
        };

        container(column![header, Space::new().height(12.0), body])
            .id("screen:dashboard")
            .width(Length::Fill)
            .into()
    }

    fn status_text(&self) -> String {
        match self.call.status {
            PlatformCallStatus::Failed => {
                tf("common.collect_failed", &[("msg", &self.call.message)])
            }
            PlatformCallStatus::Fallback => t("common.degraded_short").to_string(),
            PlatformCallStatus::Ok => t("dash.no_data").to_string(),
        }
    }
}

/// 两列卡片网格：逐项展示已确认存在的 SystemMetric 字段；缺测一律「未接入」。
fn grid(m: &SystemMetric) -> Element<'_, Message> {
    column![
        row![
            metric_card(t("dash.cpu_usage"), pct(m.cpu_percent)),
            metric_card(t("dash.cpu_freq"), ghz(m.cpu_freq_ghz)),
        ]
        .spacing(8.0),
        row![
            metric_card(t("dash.ram_usage"), pct(m.ram_percent())),
            metric_card(
                t("dash.ram_capacity"),
                gb_pair(m.ram_used_gb, m.ram_total_gb)
            ),
        ]
        .spacing(8.0),
        row![
            metric_card(t("dash.disk_usage"), pct(m.disk_percent())),
            metric_card(
                t("dash.disk_capacity"),
                gb_pair(m.disk_used_gb, m.disk_total_gb)
            ),
        ]
        .spacing(8.0),
        row![
            metric_card(t("dash.net_down"), mbs(m.net_download_mbs)),
            metric_card(t("dash.net_up"), mbs(m.net_upload_mbs)),
        ]
        .spacing(8.0),
        metric_card(t("dash.health"), score(m.health_score)),
    ]
    .spacing(8.0)
    .into()
}

fn pct(v: Option<f64>) -> String {
    match v {
        Some(x) => format!("{:.1}%", x),
        None => t("common.not_available").to_string(),
    }
}

fn mbs(v: Option<f64>) -> String {
    match v {
        Some(x) => format!("{:.1} MB/s", x),
        None => t("common.not_available").to_string(),
    }
}

fn ghz(v: Option<f64>) -> String {
    match v {
        Some(x) => format!("{:.2} GHz", x),
        None => t("common.not_available").to_string(),
    }
}

fn gb_pair(u: Option<f64>, tot: Option<f64>) -> String {
    match (u, tot) {
        (Some(u), Some(tot)) => format!("{:.1} / {:.1} GB", u, tot),
        _ => t("common.not_available").to_string(),
    }
}

fn score(v: Option<i64>) -> String {
    match v {
        Some(x) => format!("{}/100", x),
        None => t("common.not_available").to_string(),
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

#[cfg(test)]
mod tests;
