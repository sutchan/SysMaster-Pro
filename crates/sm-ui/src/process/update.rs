//! crates/sm-ui/src/process/update.rs v1.8.225 — 进程屏消息处理（自 `process.rs` 拆分）
//!
//! 列表枚举与操作后刷新全部走 `Task::perform`，不阻塞 Iced 主循环。

use iced::Task;

use super::{collection, PendingTerminate, PlatformCallStatus, State};
use crate::{
    i18n::{t, tf},
    process::Message,
};

/// 后台枚举进程，避免同步系统调用冻结窗口。
fn load_processes() -> Task<Message> {
    Task::perform(async { collection::list_processes() }, |call| {
        Message::Loaded(Box::new(call))
    })
}

impl State {
    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::Refresh => {
                self.pending = None;
                self.notice = None;
                return load_processes();
            }
            Message::RequestTerminate { pid, name } => {
                self.pending = Some(PendingTerminate { pid, name });
                self.notice = None;
            }
            Message::CancelTerminate => self.pending = None,
            Message::ConfirmTerminate => {
                let Some(p) = self.pending.take() else {
                    return Task::none();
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
                // 操作后以真实后端状态异步刷新列表。
                return load_processes();
            }
            Message::Loaded(call) => self.call = *call,
        }
        Task::none()
    }
}
