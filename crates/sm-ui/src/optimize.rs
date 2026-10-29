//! crates/sm-ui/src/optimize.rs — P1：系统优化（指标快照 + 清理/整理快捷动作）
//!
//! 聚合：实时指标（`collect_metrics`，读取，构造即取）+ 垃圾清理（`clean_junk`）+
//! 内存整理（`trim_memory`）。后两者初始为中性态（不自动执行），由按钮触发。
//! 三态如实：每项 PlatformCall 独立呈现，缺测/失败原样标注。

use iced::widget::{button, column, container, row, text, Space};
use iced::{Alignment, Element, Length};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::models::cleaner::CleanResult;
use sm_core::models::maintenance::TrimResult;
use sm_core::models::SystemMetric;

#[derive(Debug, Clone)]
pub enum Message {
    RefreshMetrics,
    RunClean,
    RunTrim,
}

pub struct State {
    metric: PlatformCall<SystemMetric>,
    clean: PlatformCall<CleanResult>,
    trim: PlatformCall<TrimResult>,
}

impl State {
    pub fn new() -> Self {
        Self {
            metric: collection::collect_metrics(),
            clean: neutral(),
            trim: neutral(),
        }
    }

    pub fn update(&mut self, message: Message) {
        match message {
            Message::RefreshMetrics => self.metric = collection::collect_metrics(),
            Message::RunClean => self.clean = collection::clean_junk(),
            Message::RunTrim => self.trim = collection::trim_memory(),
        }
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text("系统优化").size(18.0),
            Space::with_width(Length::Fill),
            button("刷新指标").on_press(Message::RefreshMetrics),
            button("清理垃圾").on_press(Message::RunClean),
            button("整理内存").on_press(Message::RunTrim),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let mut body = column![header, Space::with_height(12.0)].spacing(8.0);
        body = body.push(metric_block(&self.metric));
        body = body.push(clean_block(&self.clean));
        body = body.push(trim_block(&self.trim));

        container(body).width(Length::Fill).into()
    }
}

/// 中性态：未执行，不触发真实动作。
fn neutral<T>() -> PlatformCall<T> {
    PlatformCall {
        status: PlatformCallStatus::Ok,
        value: None,
        message: String::new(),
        degraded_fields: Vec::new(),
    }
}

fn metric_block(call: &PlatformCall<SystemMetric>) -> Element<'_, Message> {
    let inner: Element<'_, Message> = match &call.value {
        Some(m) => container(
            column![
                kv("CPU", pct(m.cpu_percent)),
                kv("内存", pct(m.ram_percent())),
                kv("磁盘", pct(m.disk_percent())),
                kv("健康度", score(m.health_score)),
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
    container(column![text("实时指标").size(14.0), inner].spacing(4.0))
        .width(Length::Fill)
        .into()
}

fn clean_block(call: &PlatformCall<CleanResult>) -> Element<'_, Message> {
    let inner: Element<'_, Message> = match &call.value {
        Some(r) => container(
            column![
                kv("清理文件数", format!("{}", r.file_count)),
                kv(
                    "释放空间",
                    format!("{:.1} MB", r.cleaned_bytes as f64 / (1024.0 * 1024.0)),
                ),
                kv("说明", r.message.clone()),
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
    container(column![text("垃圾清理").size(14.0), inner].spacing(4.0))
        .width(Length::Fill)
        .into()
}

fn trim_block(call: &PlatformCall<TrimResult>) -> Element<'_, Message> {
    let inner: Element<'_, Message> = match &call.value {
        Some(r) => container(
            column![
                kv("成功回收", format!("{}", r.trimmed_count)),
                kv("失败", format!("{}", r.failed_count)),
                kv("释放工作集", format!("{:.1} MB", r.freed_mb)),
                kv("说明", r.message.clone()),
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
    container(column![text("内存整理").size(14.0), inner].spacing(4.0))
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
        None => "未接入".to_string(),
    }
}

fn score(v: Option<i64>) -> String {
    match v {
        Some(x) => format!("{}/100", x),
        None => "未接入".to_string(),
    }
}

fn status_text<T>(call: &PlatformCall<T>) -> String {
    match call.status {
        PlatformCallStatus::Failed => format!("失败：{}", call.message),
        PlatformCallStatus::Fallback => "部分未接入".to_string(),
        PlatformCallStatus::Ok => "尚未执行".to_string(),
    }
}
