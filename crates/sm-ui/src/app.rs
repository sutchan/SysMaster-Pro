//! crates/sm-ui/src/app.rs v1.8.225 — 应用根 Model（Elm 架构）：根状态、消息枚举、update / view
//!
//! 从 `main.rs` 拆分而来（保持单文件 ≤200 行）。偏好（模式 / 主题 / 语言）在此持有、
//! 屏内不自持：F-1 经 `prefs.rs` 落盘，F-4 语言载入后即设全局并随偏好持久化；
//! 专家版专属屏（`Screen::is_expert()`）在简单版下不可达（切回自动回概览）；各屏自行 update / view。

use iced::widget::{button, column, container, row, scrollable, text, Space};
use iced::{Element, Length, Task};

mod boot;
mod keyboard;
mod message;
mod navigation;
mod scheduler;
mod update;

#[cfg(test)]
mod tests;

pub use message::Message;

use crate::dashboard::State as DashState;
use crate::disk_cleanup::State as DiskState;
use crate::i18n::{t, tf, Lang};
use crate::logs::State as LogsState;
use crate::maintenance::State as MaintState;
use crate::memory::State as MemState;
use crate::network::State as NetState;
use crate::optimize::State as OptState;
use crate::prefs::{Prefs, PrefsService};
use crate::process::State as ProcState;
use crate::screen::Screen;
use crate::settings::AppMode;
use crate::startup::State as StartupState;
use crate::theme::AppTheme;

use sm_core::maintenance::IdleTrigger;

/// 应用根 Model。
pub struct App {
    /// 亮 / 暗主题。
    pub theme: AppTheme,
    /// 界面模式（简单版 / 专家版）。
    pub mode: AppMode,
    /// 界面语言（F-4）。
    pub language: Lang,
    /// 当前屏位。
    pub screen: Screen,
    dashboard: DashState,
    startup: StartupState,
    disk_cleanup: DiskState,
    memory: MemState,
    optimize: OptState,
    process: ProcState,
    network: NetState,
    logs: LogsState,
    maintenance: MaintState,
    /// 空闲触发基准（PR-20）：每条用户消息重置。
    idle: IdleTrigger,
    /// 空闲维护是否在跑：防止后台任务未完成时重复派发。
    idle_running: bool,
    prefs: PrefsService,
    /// 偏好持久化结果提示（写入失败时如实呈现原因）。
    prefs_notice: Option<String>,
}

impl App {
    /// 构造根 Model（仅测试用；产品入口走 [`App::new_with_screen`]）：读取已持久化偏好
    /// （缺失/损坏 ⇒ 默认偏好，读失败原因如实提示）。
    #[cfg(test)]
    pub fn new() -> Self {
        Self::new_with_screen(None)
    }

    /// 深链启动：`--screen=<id>` 指定的初始屏位（`None` = 概览屏，与 `new()` 等价）。
    ///
    /// 指定专家屏时强制切到专家模式——简单版下专家屏不可达，否则会渲染出「侧栏没有该项、
    /// 内容却是专家屏」的自相矛盾界面，且让人误以为该屏在简单版下可达。
    pub fn new_with_screen(initial: Option<Screen>) -> Self {
        let boot = boot::load();
        let app = Self {
            theme: boot.theme,
            // 深链到专家屏时模式必须跟着切，否则屏不可达（见 new_with_screen 文档）。
            mode: match initial {
                Some(s) if s.is_expert() => AppMode::Expert,
                _ => boot.mode,
            },
            language: boot.language,
            screen: initial.unwrap_or(Screen::Dashboard),
            dashboard: DashState::new(),
            startup: StartupState::new(),
            disk_cleanup: DiskState::new(),
            memory: MemState::new(),
            optimize: OptState::new(),
            process: ProcState::new(),
            network: NetState::new(),
            logs: LogsState::new(),
            maintenance: MaintState::new(),
            idle: scheduler::new_trigger(),
            idle_running: false,
            prefs: boot.service,
            prefs_notice: boot.notice,
        };
        scheduler::log("应用启动");
        // PR-02：主线程装配窗口状态防抖落盘通道并创建系统托盘（失败写入日志）。
        crate::window_host::init();
        app
    }

    /// 根消息处理（Elm `update`）：分发逻辑见 `app/update.rs`（拆分以守住 200 行门禁）。
    pub fn update(&mut self, message: Message) -> Task<Message> {
        update::handle(self, message)
    }

    /// 根订阅：键盘导航（PR-30）+ 空闲调度周期检查（PR-20，每分钟）+ 宿主窗口事件 / 托盘轮询（PR-02）。
    pub fn subscription(&self) -> iced::Subscription<Message> {
        iced::Subscription::batch([
            keyboard::subscription(),
            scheduler::subscription(),
            crate::window_host::subscription(),
        ])
    }
    /// 根视图：侧栏 + 顶栏 + 屏内容。
    pub fn view(&self) -> Element<'_, Message> {
        let sidebar = crate::nav::sidebar(self.mode, self.theme, self.screen).map(Message::Go);

        let topbar = container(
            row![
                text(self.screen.title()).size(18.0),
                Space::new().width(Length::Fill),
                button(t("app.toggle_theme")).on_press(Message::ToggleTheme),
            ]
            .align_y(iced::Alignment::Center)
            .padding(10.0)
            .spacing(10.0),
        )
        .id("topbar");

        // 各屏 view 统一映射到全局 Message 后由单个 scrollable 承载（等价于逐臂包裹，少 7 行）。
        let body: Element<'_, Message> = scrollable(match self.screen {
            Screen::Dashboard => self.dashboard.view().map(Message::Dashboard),
            Screen::Startup => self.startup.view().map(Message::Startup),
            Screen::Settings => {
                crate::settings::view(self.mode, self.theme, self.language).map(Message::Settings)
            }
            Screen::DiskCleanup => self.disk_cleanup.view().map(Message::DiskCleanup),
            Screen::Memory => self.memory.view().map(Message::Memory),
            Screen::Optimize => self.optimize.view().map(Message::Optimize),
            Screen::Process => self.process.view().map(Message::Process),
            Screen::Network => self.network.view().map(Message::Network),
            Screen::Logs => self.logs.view().map(Message::Logs),
            Screen::Maintenance => self.maintenance.view().map(Message::Maintenance),
        })
        .into();

        // 语义化屏根：`screen-root:<id>`（与屏内 `screen:<id>` 区分，避免重复 Id）。
        // 供 UI 自动化 / 截图定位使用，覆盖全部 10 屏（含尚未单独声明 Id 的屏）。
        // iced 0.14 的 `Container::id` 收 `impl Into<widget::Id>`（`String` 已实现 `From`），
        // 故直接传字符串，`container::Id::new` 已不存在。
        let body = container(body).id(format!("screen-root:{}", self.screen.id()));

        let mut content_col = column![topbar];
        if let Some(n) = &self.prefs_notice {
            content_col = content_col.push(text(n.as_str()).size(12.0));
        }
        let content = container(content_col.push(body))
            .width(Length::Fill)
            .height(Length::Fill)
            .padding(16.0);

        row![sidebar, content].into()
    }

    /// F-1/F-4：落盘当前偏好（含语言）；失败时如实提示（不静默吞）。
    fn persist_prefs(&mut self) {
        let Some(path) = self.prefs.default_path() else {
            self.prefs_notice = Some(t("app.prefs_no_userdir").to_string());
            return;
        };
        let snapshot = Prefs {
            mode: self.mode,
            theme: self.theme,
            language: self.language,
        };
        match self.prefs.save_to(&path, &snapshot) {
            Ok(()) => self.prefs_notice = None,
            Err(e) => {
                self.prefs_notice = Some(tf("app.prefs_save_failed", &[("msg", &e.to_string())]))
            }
        }
    }
}
