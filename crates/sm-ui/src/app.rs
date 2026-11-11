//! crates/sm-ui/src/app.rs v1.8.211 — 应用根 Model（Elm 架构）：根状态、消息枚举、update / view
//!
//! 从 `main.rs` 拆分而来（保持单文件 ≤200 行）。偏好（模式 / 主题 / 语言）在此持有、
//! 屏内不自持：F-1 经 `prefs.rs` 落盘，F-4 语言载入后即设全局并随偏好持久化；
//! 专家版专属屏（`Screen::is_expert()`）在简单版下不可达（切回自动回概览）；各屏自行 update / view。

use iced::widget::{button, column, container, row, scrollable, text, Space};
use iced::{Element, Length, Task};

mod message;

pub use message::Message;

use crate::dashboard::State as DashState;
use crate::disk_cleanup::State as DiskState;
use crate::i18n::{self, t, tf, Lang};
use crate::logs::State as LogsState;
use crate::maintenance::State as MaintState;
use crate::memory::State as MemState;
use crate::network::State as NetState;
use crate::optimize::State as OptState;
use crate::prefs::{Prefs, PrefsService};
use crate::process::State as ProcState;
use crate::screen::Screen;
use crate::settings::{AppMode, Message as SettingsMessage};
use crate::startup::State as StartupState;
use crate::theme::AppTheme;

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
    prefs: PrefsService,
    /// 偏好持久化结果提示（写入失败时如实呈现原因）。
    prefs_notice: Option<String>,
}

impl App {
    /// 构造根 Model：读取已持久化偏好（缺失/损坏 ⇒ 默认偏好，读失败原因如实提示）。
    pub fn new() -> Self {
        let prefs = PrefsService::new();
        let (loaded, prefs_notice) = match prefs.default_path() {
            Some(path) => match prefs.load_from(&path) {
                Ok(Some(p)) => (Some(p), None),
                Ok(None) => (None, None),
                Err(e) => (
                    None,
                    Some(tf("app.prefs_load_failed", &[("msg", &e.to_string())])),
                ),
            },
            None => (None, Some(t("app.prefs_no_userdir").to_string())),
        };
        let d = loaded.unwrap_or_default();
        // F-4：先设置全局语言，再构建任何文案（提示语按已载入语言呈现）。
        i18n::set_lang(d.language);

        Self {
            theme: d.theme,
            mode: d.mode,
            language: d.language,
            screen: Screen::Dashboard,
            dashboard: DashState::new(),
            startup: StartupState::new(),
            disk_cleanup: DiskState::new(),
            memory: MemState::new(),
            optimize: OptState::new(),
            process: ProcState::new(),
            network: NetState::new(),
            logs: LogsState::new(),
            maintenance: MaintState::new(),
            prefs,
            prefs_notice,
        }
    }

    /// 根消息处理（Elm `update`）。
    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::ToggleTheme => {
                self.theme = self.theme.toggle();
                self.persist_prefs();
            }
            Message::Go(s) => {
                // 专家专属屏在简单版下不可达：把校验下沉到屏位的唯一写入点，
                // 避免未来任何非侧栏导航入口绕过约束。
                let next = if self.mode == AppMode::Simple && s.is_expert() {
                    Screen::Dashboard
                } else {
                    s
                };
                if next != self.screen {
                    // 离开当前屏即丢弃瞬态，防止陈旧二次确认/旧语言提示跨屏残留。
                    self.clear_transient_states();
                }
                self.screen = next;
            }
            Message::Settings(m) => match m {
                SettingsMessage::SetMode(mode) => {
                    self.mode = mode;
                    // 专家专属屏在切回简单版时回到概览，避免停留在不可见屏。
                    if mode == AppMode::Simple && self.screen.is_expert() {
                        self.screen = Screen::Dashboard;
                    }
                    self.persist_prefs();
                }
                SettingsMessage::SetTheme(t) => {
                    self.theme = t;
                    self.persist_prefs();
                }
                SettingsMessage::SetLanguage(l) => {
                    self.language = l;
                    i18n::set_lang(l);
                    // 各屏提示是操作时按旧语言生成的成品字符串，静态文案会随
                    // t() 即时更新但缓存不会 ⇒ 必须一并失效，否则界面语言混杂。
                    self.clear_transient_states();
                    self.persist_prefs();
                }
            },
            Message::Dashboard(m) => self.dashboard.update(m),
            Message::Startup(m) => self.startup.update(m),
            Message::DiskCleanup(m) => self.disk_cleanup.update(m),
            Message::Memory(m) => self.memory.update(m),
            Message::Optimize(m) => self.optimize.update(m),
            Message::Process(m) => self.process.update(m),
            Message::Network(m) => self.network.update(m),
            Message::Logs(m) => self.logs.update(m),
            Message::Maintenance(m) => self.maintenance.update(m),
        }
        Task::none()
    }
    /// 根视图：侧栏 + 顶栏 + 屏内容。
    pub fn view(&self) -> Element<'_, Message> {
        let sidebar = crate::nav::sidebar(self.mode, self.theme, self.screen).map(Message::Go);

        let topbar = row![
            text(self.screen.title()).size(18.0),
            Space::with_width(Length::Fill),
            button(t("app.toggle_theme")).on_press(Message::ToggleTheme),
        ]
        .align_y(iced::Alignment::Center)
        .padding(10.0)
        .spacing(10.0);

        let body: Element<'_, Message> = match self.screen {
            Screen::Dashboard => scrollable(self.dashboard.view().map(Message::Dashboard)),
            Screen::Startup => scrollable(self.startup.view().map(Message::Startup)),
            Screen::Settings => scrollable(
                crate::settings::view(self.mode, self.theme, self.language).map(Message::Settings),
            ),
            Screen::DiskCleanup => scrollable(self.disk_cleanup.view().map(Message::DiskCleanup)),
            Screen::Memory => scrollable(self.memory.view().map(Message::Memory)),
            Screen::Optimize => scrollable(self.optimize.view().map(Message::Optimize)),
            Screen::Process => scrollable(self.process.view().map(Message::Process)),
            Screen::Network => scrollable(self.network.view().map(Message::Network)),
            Screen::Logs => scrollable(self.logs.view().map(Message::Logs)),
            Screen::Maintenance => scrollable(self.maintenance.view().map(Message::Maintenance)),
        };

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

    /// 清理各屏缓存的瞬态（已翻译提示、二次确认、测速/维护结果）。
    /// 切屏与切换语言时调用，保证状态不携带过期上下文。
    fn clear_transient_states(&mut self) {
        self.startup.clear_transient();
        self.process.clear_transient();
        self.network.clear_transient();
        self.maintenance.clear_transient();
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
