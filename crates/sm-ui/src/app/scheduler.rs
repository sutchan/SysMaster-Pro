//! crates/sm-ui/src/app/scheduler.rs v1.8.224 — 空闲维护调度（PR-20 接线）
//!
//! 宿主每分钟检查一次：连续 [`IDLE_THRESHOLD_MS`] 无任何界面消息且无维护在跑时，
//! 执行一次内存整理（非破坏性动作）。任何用户消息都会通过 `note_activity` 重新计时，
//! 因此「用户回来」即取消下一次触发；触发后同样重置基准，形成节流，不会每分钟重复执行。
//!
//! 调度判定复用 `sm_core::maintenance::IdleTrigger`（纯函数、已覆盖 NaN / 重入 / 单调性用例）。

use std::time::{Duration, SystemTime, UNIX_EPOCH};

use iced::{Subscription, Task};

use sm_app::collection;
use sm_core::maintenance::IdleTrigger;

use super::{App, Message};

/// 空闲阈值：30 分钟无界面操作。
pub const IDLE_THRESHOLD_MS: u64 = 30 * 60 * 1000;
/// 检查周期：每分钟一次（不频繁唤醒，也不显著延迟触发）。
pub const TICK_SECS: u64 = 60;

pub(super) fn now_ms() -> u64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_millis() as u64)
        .unwrap_or(0)
}

/// 构造空闲触发器（启动时刻视为刚有活动，避免一启动就触发）。
pub(super) fn new_trigger() -> IdleTrigger {
    IdleTrigger::new(IDLE_THRESHOLD_MS, None, now_ms())
}

/// 周期订阅：映射为根消息 `Tick`。
pub(super) fn subscription() -> Subscription<Message> {
    iced::time::every(Duration::from_secs(TICK_SECS)).map(|_| Message::Tick)
}

/// 处理一次 Tick：满足条件时派发后台内存整理任务。
pub(super) fn on_tick(app: &mut App) -> Task<Message> {
    let now = now_ms();
    if !app.idle.should_trigger(now, None, app.idle_running) {
        return Task::none();
    }
    // 先重置基准，保证本轮触发的动作结束后不会立即再次触发。
    app.idle.note_activity(now);
    app.idle_running = true;
    log("空闲触发：开始内存整理");
    Task::perform(
        async { collection::run_maintenance("trim_memory".to_string()) },
        Message::IdleMaintenanceDone,
    )
}

/// 统一日志写入（best-effort）：失败不影响主流程，日志屏可显示读取状态。
pub(super) fn log(line: &str) {
    if let Some(path) = sm_core::maintenance::log::default_path() {
        let _ = sm_core::maintenance::log::append(&path, line);
    }
}
