//! crates/sm-ui/src/app/message.rs v1.8.225 — 根消息枚举（自 `app.rs` 拆分，保持单文件 ≤200 行）
//!
//! 各屏消息经 `Message` 汇总后由 `app::update` 分发；新增屏位须在此登记变体，
//! 并在 `app.rs` 的 `update` / `view` 中补齐分发与映射。

use crate::dashboard::Message as DashMessage;
use crate::disk_cleanup::Message as DiskMessage;
use crate::logs::Message as LogsMessage;
use crate::maintenance::Message as MaintMessage;
use crate::memory::Message as MemMessage;
use crate::network::Message as NetMessage;
use crate::optimize::Message as OptMessage;
use crate::process::Message as ProcMessage;
use crate::screen::Screen;
use crate::settings::Message as SettingsMessage;
use crate::startup::Message as StartupMessage;
use sm_app::PlatformCall;
use sm_core::models::MaintenanceResult;

/// 根消息。
#[derive(Debug, Clone)]
pub enum Message {
    /// 无副作用占位（键盘订阅未命中快捷键时返回）。
    Noop,
    /// 空闲调度周期检查（每分钟一次，PR-20）。
    Tick,
    /// 空闲触发的后台维护完成。
    IdleMaintenanceDone(PlatformCall<MaintenanceResult>),
    /// 键盘导航：+1 下一屏 / -1 上一屏（可见集合随界面模式变化）。
    Navigate(i32),
    /// 窗口事件（订阅仅转交 Opened / CloseRequested / Moved / Resized）。
    WindowEvent(iced::window::Id, iced::window::Event),
    /// 主窗口原始句柄（`raw_id` 异步返回；Windows 上为 HWND）。
    WindowRawId(u64),
    /// 托盘动作轮询（PR-02，150ms 一次；后台心脏消息，不重置空闲计时）。
    TrayPolled,
    DiagnosticsExported(Result<std::path::PathBuf, String>),
    ToggleTheme,
    Go(Screen),
    Dashboard(DashMessage),
    Startup(StartupMessage),
    Settings(SettingsMessage),
    DiskCleanup(DiskMessage),
    Memory(MemMessage),
    Optimize(OptMessage),
    Process(ProcMessage),
    Network(NetMessage),
    Logs(LogsMessage),
    Maintenance(MaintMessage),
}
