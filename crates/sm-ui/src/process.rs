//! crates/sm-ui/src/process.rs v1.8.211 — P2 专家屏：进程管理
//!
//! 消费 `sm_app::collection::{list_processes, end_process}`，三态如实呈现。
//! 红线（sm-core list_result.rs）：`CollectList.ok=false` 的空列表**不得**渲染成
//! 「本机无进程」；失败/退化字段必须如实标注。
//!
//! 安全：结束进程属破坏性操作 ⇒ ①二次确认；②传入 `expected_name` 由 sm-sys 侧做
//! 身份复核（消弭 PID 复用竞态，fail-closed）；③系统/受保护进程在 sm-sys 侧拒绝，
//!   本屏如实显示「受保护，未结束」，不谎报成功。
//!
//! 语义化标识：iced 0.13 无 `Id` 通用 API（`container`/`scrollable`/`text_input`
//! 才有），故以 `Tooltip` 文本作为稳定元素标识（进入无障碍树，可被 UI 测试定位）。
//! F-4（v1.8.204）：全部文案经 `i18n` 取得。

mod rows;

use iced::widget::{button, column, container, row, text, tooltip, tooltip::Position, Space};
use iced::{Alignment, Element, Length};

use sm_app::{collection, PlatformCall, PlatformCallStatus};
use sm_core::list_result::CollectList;
use sm_core::models::ProcessInfo;

use self::rows::process_row;
use crate::i18n::{t, tf};

#[derive(Debug, Clone)]
pub enum Message {
    Refresh,
    /// 请求结束进程（进入二次确认）。
    RequestTerminate {
        pid: i64,
        name: String,
    },
    ConfirmTerminate,
    CancelTerminate,
}

/// 待确认的结束操作。
struct PendingTerminate {
    pid: i64,
    name: String,
}

pub struct State {
    call: PlatformCall<CollectList<ProcessInfo>>,
    pending: Option<PendingTerminate>,
    notice: Option<String>,
}

impl State {
    pub fn new() -> Self {
        Self {
            call: collection::list_processes(),
            pending: None,
            notice: None,
        }
    }

    /// 清理瞬态（切屏 / 切换语言时由根 `App` 调用）：避免陈旧 PID 快照
    /// 的二次确认横幅在返回后被确认，也避免旧语言提示残留。
    pub fn clear_transient(&mut self) {
        self.pending = None;
        self.notice = None;
    }

    pub fn update(&mut self, message: Message) {
        match message {
            Message::Refresh => {
                self.call = collection::list_processes();
                self.pending = None;
                self.notice = None;
            }
            Message::RequestTerminate { pid, name } => {
                self.pending = Some(PendingTerminate { pid, name });
                self.notice = None;
            }
            Message::CancelTerminate => self.pending = None,
            Message::ConfirmTerminate => {
                let Some(p) = self.pending.take() else {
                    return;
                };
                // 身份复核：把预期进程名一并传下去，PID 复用时 sm-sys 侧 fail-closed 拒绝。
                let res = collection::end_process(p.pid, Some(p.name.clone()));
                let pid = p.pid.to_string();
                self.notice = Some(match res.status {
                    PlatformCallStatus::Failed => tf("proc.end_failed", &[("msg", &res.message)]),
                    _ => match &res.value {
                        Some(r) if r.ok => {
                            tf("proc.terminated", &[("name", &p.name), ("pid", &pid)])
                        }
                        Some(r) => tf(
                            "proc.not_terminated",
                            &[("name", &p.name), ("pid", &pid), ("msg", &r.message)],
                        ),
                        None => tf(
                            "proc.not_terminated",
                            &[
                                ("name", &p.name),
                                ("pid", &pid),
                                ("msg", t("common.no_return")),
                            ],
                        ),
                    },
                });
                // 操作后以真实后端状态刷新列表。
                self.call = collection::list_processes();
            }
        }
    }

    pub fn view(&self) -> Element<'_, Message> {
        let header = row![
            text(t("screen.process")).size(18.0),
            Space::with_width(Length::Fill),
            tooltip(
                button(t("common.refresh")).on_press(Message::Refresh),
                text("btn:process:refresh"),
                Position::Bottom,
            ),
        ]
        .align_y(Alignment::Center)
        .spacing(10.0);

        let mut body = column![header, Space::with_height(12.0)].spacing(8.0);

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

        if let Some(n) = &self.notice {
            body = body.push(text(n.as_str()).size(14.0));
        }

        // 二次确认横幅（破坏性操作）。
        if let Some(p) = &self.pending {
            body = body.push(
                container(
                    row![
                        text(tf(
                            "proc.confirm_end",
                            &[("name", &p.name), ("pid", &p.pid.to_string())]
                        ))
                        .size(14.0),
                        Space::with_width(Length::Fill),
                        tooltip(
                            button(t("common.confirm")).on_press(Message::ConfirmTerminate),
                            text("btn:process:confirm-terminate"),
                            Position::Bottom,
                        ),
                        tooltip(
                            button(t("common.cancel")).on_press(Message::CancelTerminate),
                            text("btn:process:cancel-terminate"),
                            Position::Bottom,
                        ),
                    ]
                    .align_y(Alignment::Center)
                    .spacing(10.0),
                )
                .padding(10.0)
                .width(Length::Fill),
            );
        }

        match &self.call.value {
            None => body = body.push(text(t("common.not_available")).size(14.0)),
            Some(list) => {
                if !list.ok {
                    // 红线：采集未成功 ⇒ 空列表不等于「本机无进程」。
                    body = body.push(
                        text(tf("common.not_available_msg", &[("msg", &list.message)])).size(14.0),
                    );
                } else if list.items.is_empty() {
                    body = body.push(text(t("proc.empty")).size(14.0));
                } else {
                    for item in &list.items {
                        body = body.push(process_row(item, self.pending.as_ref()));
                    }
                }
            }
        }

        container(body)
            .id(container::Id::new("screen:process"))
            .width(Length::Fill)
            .into()
    }
}

// 单行进程渲染已迁至 `process/rows.rs`（保持单文件 ≤200 行）。
