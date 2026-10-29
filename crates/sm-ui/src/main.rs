//! crates/sm-ui/src/main.rs — SysMaster-Pro 纯 Rust 桌面 UI（Iced）
//!
//! P0：可运行原生窗口 + 侧导/顶栏 + 亮暗主题 + 系统概览接真实 collect_metrics。
//! P1：启动项管理、设置、C盘清理、内存清理、系统优化（概览完善已并入 Dashboard）。
//!
//! iced 0.14：以 `iced::application(boot, update, view)` 构建器取代旧 `Sandbox` trait；
//! `update` 须返回 `Task`（无副作用时用 `Task::none()`）。所有尺寸/间距/内边距参数为 f32。

mod dashboard;
mod disk_cleanup;
mod memory;
mod optimize;
mod settings;
mod startup;
mod theme;

use iced::widget::{button, column, container, row, scrollable, text, Space};
use iced::{Element, Length, Task};

use dashboard::{Message as DashMessage, State as DashState};
use disk_cleanup::{Message as DiskMessage, State as DiskState};
use memory::{Message as MemMessage, State as MemState};
use optimize::{Message as OptMessage, State as OptState};
use settings::{AppMode, Message as SettingsMessage};
use startup::{Message as StartupMessage, State as StartupState};

fn main() -> iced::Result {
    iced::application(App::new, App::update, App::view)
        .title(|_app: &App| "SysMaster-Pro".to_string())
        .theme(|app: &App| app.theme.to_iced())
        .run()
}

/// 当前屏幕（P1 起逐屏扩展）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Screen {
    Dashboard,
    Startup,
    Settings,
    DiskCleanup,
    Memory,
    Optimize,
}

impl Screen {
    fn title(self) -> &'static str {
        match self {
            Screen::Dashboard => "系统概览",
            Screen::Startup => "启动项管理",
            Screen::Settings => "设置",
            Screen::DiskCleanup => "C盘清理",
            Screen::Memory => "内存清理",
            Screen::Optimize => "系统优化",
        }
    }
}

/// 应用根 Model（Elm 架构）。偏好（模式/主题）在此持有，屏内不自持。
struct App {
    theme: theme::AppTheme,
    mode: AppMode,
    screen: Screen,
    dashboard: DashState,
    startup: StartupState,
    disk_cleanup: DiskState,
    memory: MemState,
    optimize: OptState,
}

impl App {
    pub fn new() -> Self {
        Self {
            theme: theme::AppTheme::default(),
            mode: AppMode::Simple,
            screen: Screen::Dashboard,
            dashboard: DashState::new(),
            startup: StartupState::new(),
            disk_cleanup: DiskState::new(),
            memory: MemState::new(),
            optimize: OptState::new(),
        }
    }

    pub fn update(&mut self, message: Message) -> Task<Message> {
        match message {
            Message::ToggleTheme => self.theme = self.theme.toggle(),
            Message::Go(s) => self.screen = s,
            Message::Dashboard(m) => self.dashboard.update(m),
            Message::Startup(m) => self.startup.update(m),
            Message::Settings(m) => match m {
                SettingsMessage::SetMode(mode) => self.mode = mode,
                SettingsMessage::SetTheme(t) => self.theme = t,
            },
            Message::DiskCleanup(m) => self.disk_cleanup.update(m),
            Message::Memory(m) => self.memory.update(m),
            Message::Optimize(m) => self.optimize.update(m),
        }
        Task::none()
    }

    pub fn view(&self) -> Element<'_, Message> {
        let sidebar = container(
            column![
                text("SysMaster-Pro").size(22.0),
                Space::with_height(16.0),
                nav_button("系统概览", Screen::Dashboard, self.screen),
                nav_button("启动项管理", Screen::Startup, self.screen),
                nav_button("设置", Screen::Settings, self.screen),
                nav_button("C盘清理", Screen::DiskCleanup, self.screen),
                nav_button("内存清理", Screen::Memory, self.screen),
                nav_button("系统优化", Screen::Optimize, self.screen),
                expert_section(self.mode),
            ]
            .spacing(8.0)
            .padding(12.0)
            .width(Length::Fixed(220.0)),
        )
        .height(Length::Fill);

        let topbar = row![
            text(self.screen.title()).size(18.0),
            Space::with_width(Length::Fill),
            button("切换主题").on_press(Message::ToggleTheme),
        ]
        .align_y(iced::Alignment::Center)
        .padding(10.0)
        .spacing(10.0);

        let body: Element<'_, Message> = match self.screen {
            Screen::Dashboard => scrollable(self.dashboard.view().map(Message::Dashboard)),
            Screen::Startup => scrollable(self.startup.view().map(Message::Startup)),
            Screen::Settings => {
                scrollable(settings::view(self.mode, self.theme).map(Message::Settings))
            }
            Screen::DiskCleanup => scrollable(self.disk_cleanup.view().map(Message::DiskCleanup)),
            Screen::Memory => scrollable(self.memory.view().map(Message::Memory)),
            Screen::Optimize => scrollable(self.optimize.view().map(Message::Optimize)),
        };

        let content = container(column![topbar, body])
            .width(Length::Fill)
            .height(Length::Fill)
            .padding(16.0);

        row![sidebar, content].into()
    }
}

/// 根消息。
#[derive(Debug, Clone)]
enum Message {
    ToggleTheme,
    Go(Screen),
    Dashboard(DashMessage),
    Startup(StartupMessage),
    Settings(SettingsMessage),
    DiskCleanup(DiskMessage),
    Memory(MemMessage),
    Optimize(OptMessage),
}

/// 侧边栏导航按钮：当前屏以 `>` 前缀标记（自定义令牌配色留待 P1 后续）。
fn nav_button(label: &'static str, target: Screen, current: Screen) -> Element<'static, Message> {
    let label = if current == target {
        format!("> {label}")
    } else {
        label.to_string()
    };
    button(label)
        .width(Length::Fill)
        .on_press(Message::Go(target))
        .into()
}

/// 专家版屏位：仅在专家模式显示；屏幕本体 P2 逐屏接入，当前标为待接入。
fn expert_section(mode: AppMode) -> Element<'static, Message> {
    if mode == AppMode::Expert {
        column![
            Space::with_height(12.0),
            text("专家版").size(12.0),
            text("· 进程管理（P2）").size(12.0),
            text("· 网络连接（P2）").size(12.0),
            text("· 日志查看（P2）").size(12.0),
            text("· 定时维护（P2）").size(12.0),
        ]
        .spacing(4.0)
        .into()
    } else {
        column![text("其余屏幕 P1/P2 接入").size(12.0)]
            .spacing(4.0)
            .into()
    }
}
