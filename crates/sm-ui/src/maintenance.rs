//! crates/sm-ui/src/maintenance.rs v1.8.225 — P2 专家屏：定时维护
//!
//! 消费 `sm_app::collection::run_maintenance`（内部走 `sm_core::maintenance::MaintenanceExecutor`
//! + `sm_sys::maintenance_probe::NativeMaintenanceProbe`），展示真实执行结果。
//!
//! 能力边界（如实呈现）：
//! - 「立即执行」维护动作（垃圾清理 / 内存整理）为**已接入**的真实能力，异步执行；
//! - 「空闲触发调度」已由 `app/scheduler.rs` 接入（30 分钟阈值 / 60 秒 Tick），
//!   与手动执行共用维护执行器与日志口径。
//!
//! F-4（v1.8.204）：全部文案经 `i18n` 取得。

use iced::widget::{button, column, container, row, text, tooltip, tooltip::Position, Space};
use iced::{Alignment, Element, Length, Task};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::models::MaintenanceResult;

use crate::i18n::{t, tf};

#[derive(Debug, Clone)]
pub enum Message {
    RunCleanJunk,
    RunTrimMemory,
    Clear,
    /// 手动维护结果回传（异步；清理 / 整理可能持续数秒）。
    Done(Box<PlatformCall<MaintenanceResult>>),
}

pub struct State {
    result: Option<PlatformCall<MaintenanceResult>>,
}

impl State {
    pub fn new() -> Self {
        Self { result: None }
    }

    /// 清理瞬态（切屏 / 切换语言时由根 `App` 调用）：旧维护结果不再代表当前状态。
    pub fn clear_transient(&mut self) {
        self.result = None;
    }

    /// 接收空闲调度派发的后台执行结果（PR-20），与手动执行共用展示与日志口径。
    pub fn apply_result(&mut self, result: PlatformCall<MaintenanceResult>) {
        self.result = Some(result);
        self.log_current();
    }

    fn log_current(&self) {
        let Some(call) = &self.result else { return };
        let detail = call
            .value
            .as_ref()
            .map(|r| format!("维护 {}：ok={} {}", r.action, r.ok, r.detail))
            .unwrap_or_else(|| format!("维护失败：{}", call.message));
        if let Some(path) = sm_core::maintenance::log::default_path() {
            let _ = sm_core::maintenance::log::append(&path, &detail);
        }
    }

    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::RunCleanJunk => return run_action("clean_junk"),
            Message::RunTrimMemory => return run_action("trim_memory"),
            Message::Clear => self.result = None,
            Message::Done(call) => {
                self.result = Some(*call);
                self.log_current();
            }
        }
        Task::none()
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.maintenance")).size(18.0),
            Space::new().width(Length::Fill),
            tooltip(
                button(t("maint.clean")).on_press(Message::RunCleanJunk),
                text("btn:maintenance:clean-junk"),
                Position::Bottom,
            ),
            tooltip(
                button(t("mem.trim")).on_press(Message::RunTrimMemory),
                text("btn:maintenance:trim-memory"),
                Position::Bottom,
            ),
            tooltip(
                button(t("maint.clear")).on_press(Message::Clear),
                text("btn:maintenance:clear"),
                Position::Bottom,
            ),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let mut body = column![header, Space::new().height(12.0)].spacing(8.0);

        body = body.push(
            container(
                column![
                    text(t("maint.idle_title")).size(14.0),
                    text(t("maint.idle_desc")).size(12.0),
                ]
                .spacing(4.0),
            )
            .padding(10.0)
            .width(Length::Fill),
        );

        match &self.result {
            None => body = body.push(text(t("maint.idle")).size(13.0)),
            Some(call) => match (call.status, &call.value) {
                (PlatformCallStatus::Failed, _) => {
                    body =
                        body.push(text(tf("maint.failed", &[("msg", &call.message)])).size(14.0));
                }
                (_, Some(r)) => {
                    body = body.push(
                        text(tf(
                            "maint.result_line",
                            &[
                                ("action", &r.action),
                                (
                                    "result",
                                    if r.ok {
                                        t("maint.ok")
                                    } else {
                                        t("maint.partial")
                                    },
                                ),
                                ("ram", &format!("{:.2}", r.freed_ram_gb)),
                                ("disk", &format!("{:.2}", r.freed_disk_gb)),
                            ],
                        ))
                        .size(14.0),
                    );
                    body = body.push(text(r.detail.as_str()).size(12.0));
                }
                (_, None) => body = body.push(text(t("maint.no_data")).size(13.0)),
            },
        }

        container(body)
            .id("screen:maintenance")
            .width(Length::Fill)
            .into()
    }
}

/// 后台执行维护动作（系统调用不进入 Iced 主循环）。
fn run_action(action: &'static str) -> Task<Message> {
    Task::perform(
        async move { collection::run_maintenance(action.to_string()) },
        |call| Message::Done(Box::new(call)),
    )
}

#[cfg(test)]
mod tests;
