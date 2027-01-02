//! crates/sm-ui/src/network.rs v1.8.211 — P2 专家屏：网络连接
//!
//! 消费 `sm_app::collection::{list_connections, probe_network_latency}`。
//! 测速目标由用户输入，**sm-sys 侧先做语义校验**（F-3：仅主机名 / IPv4 / IPv6
//! 字面量，fail-closed），非法目标直接返回失败并如实展示原因。
//! F-4（v1.8.204）：全部文案经 `i18n` 取得。

mod rows;

use iced::widget::{
    button, column, container, row, text, text_input, tooltip, tooltip::Position, Space,
};
use iced::{Alignment, Element, Length, Task};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::list_result::CollectList;
use sm_core::models::{LatencyResult, NetworkConnection};

use self::rows::connection_row;
use crate::i18n::{t, tf};

#[derive(Debug, Clone)]
pub enum Message {
    Refresh,
    TargetChanged(String),
    ProbeLatency,
    /// 连接列表回传（异步）。
    Loaded(PlatformCall<CollectList<NetworkConnection>>),
    /// 测速结果回传（异步；`probe_network_latency` 最长可等待 1500ms）。
    ProbeLoaded(PlatformCall<LatencyResult>),
}

pub struct State {
    call: PlatformCall<CollectList<NetworkConnection>>,
    target: String,
    latency: Option<PlatformCall<LatencyResult>>,
}

impl State {
    pub fn new() -> Self {
        Self {
            call: collection::list_connections(),
            target: String::new(),
            latency: None,
        }
    }

    /// 清理瞬态（切屏 / 切换语言时由根 `App` 调用）：旧测速结果不再代表当前目标。
    pub fn clear_transient(&mut self) {
        self.latency = None;
    }

    /// 交互期枚举与测速全部异步：
    /// - `list_connections` 走 `GetExtendedTcpTable`，连接多时可达数百毫秒；
    /// - `probe_network_latency` 最多等待 1500ms（`WAIT_TIMEOUT`），同步执行会让
    ///   整个窗口在这段时间内失去响应（`ui-component-spec.md` §5.2）。
    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::Refresh => {
                // 列表已刷新，旧测速结果（含旧 target 与失败原因）不再代表当前状态。
                self.latency = None;
                return Task::perform(async { collection::list_connections() }, Message::Loaded);
            }
            Message::TargetChanged(t) => {
                self.target = t;
                // 目标已变，旧结果必须失效，避免误读为当前目标的延迟。
                self.latency = None;
            }
            Message::ProbeLatency => {
                let target = self.target.trim().to_string();
                if target.is_empty() {
                    // 空目标不发起调用（如实提示，避免「无数据」歧义）。
                    self.latency = Some(PlatformCall::failed(t("net.probe_empty").to_string()));
                    return Task::none();
                }
                return Task::perform(
                    async move { collection::probe_network_latency(target) },
                    Message::ProbeLoaded,
                );
            }
            Message::Loaded(call) => self.call = call,
            Message::ProbeLoaded(call) => self.latency = Some(call),
        }
        Task::none()
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.network")).size(18.0),
            Space::new().width(Length::Fill),
            tooltip(
                button(t("common.refresh")).on_press(Message::Refresh),
                text("btn:network:refresh"),
                Position::Bottom,
            ),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let probe = row![
            text_input(t("net.target_placeholder"), &self.target)
                .id("input:network:target")
                .on_input(Message::TargetChanged)
                .on_submit(Message::ProbeLatency)
                .width(Length::Fill),
            tooltip(
                button(t("net.probe")).on_press(Message::ProbeLatency),
                text("btn:network:probe"),
                Position::Bottom,
            ),
        ]
        .spacing(10.0)
        .align_y(Alignment::Center);

        let mut body = column![
            header,
            Space::new().height(10.0),
            probe,
            Space::new().height(10.0)
        ]
        .spacing(8.0);

        if let Some(l) = &self.latency {
            match (&l.status, &l.value) {
                (PlatformCallStatus::Failed, _) => {
                    body =
                        body.push(text(tf("net.probe_failed", &[("msg", &l.message)])).size(14.0));
                }
                (_, Some(r)) => {
                    // 缺测不伪造：ping_ms 为 None 时如实标注「未测得」，不显示 0。
                    let ms = match r.ping_ms {
                        Some(v) => format!("{v} ms"),
                        None => t("common.unmeasured").to_string(),
                    };
                    body = body.push(
                        text(tf(
                            "net.latency_line",
                            &[("target", &r.target), ("ms", &ms), ("msg", &r.message)],
                        ))
                        .size(14.0),
                    );
                }
                (_, None) => body = body.push(text(t("net.no_probe_data")).size(14.0)),
            }
        }

        match self.call.status {
            PlatformCallStatus::Failed => {
                body = body.push(
                    text(tf("common.collect_failed", &[("msg", &self.call.message)])).size(14.0),
                );
            }
            PlatformCallStatus::Fallback => {
                let fields = self.call.degraded_fields.join("、");
                body = body.push(text(tf("common.degraded", &[("fields", &fields)])).size(14.0));
            }
            PlatformCallStatus::Ok => {}
        }

        match &self.call.value {
            None => body = body.push(text(t("common.not_available")).size(14.0)),
            Some(list) => {
                if !list.ok {
                    body = body.push(
                        text(tf("common.not_available_msg", &[("msg", &list.message)])).size(14.0),
                    );
                } else if list.items.is_empty() {
                    body = body.push(text(t("net.empty")).size(14.0));
                } else {
                    for c in &list.items {
                        body = body.push(connection_row(c));
                    }
                }
            }
        }

        container(body)
            .id("screen:network")
            .width(Length::Fill)
            .into()
    }
}

#[cfg(test)]
mod tests;
