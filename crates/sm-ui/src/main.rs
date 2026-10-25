//! crates/sm-ui/src/main.rs — SysMaster-Pro 纯 Rust 桌面 UI（Iced）
//!
//! P0：可运行原生窗口 + 侧导/顶栏 + 亮暗主题 + 系统概览接真实 collect_metrics。
//! P1：启动项管理（列表 + 二次确认 + 写回）、设置（模式 + 主题）。其余屏幕逐屏接入。

mod dashboard;
mod settings;
mod startup;
mod theme;

use iced::widget::{button, column, container, row, scrollable, text, Space};
use iced::{Element, Length, Sandbox, Settings};

use dashboard::{Message as DashMessage, State as DashState};
use settings::{AppMode, Message as SettingsMessage};
use startup::{Message as StartupMessage, State as StartupState};

fn main() -> iced::Result {
    App::run(Settings::default())
}

/// 当前屏幕（P1 起逐屏扩展）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Screen {
    Dashboard,
    Startup,
    Settings,
}

impl Screen {
    fn title(self) -> &'static str {
        match self {
            Screen::Dashboard => "系统概览",
            Screen::Startup => "启动项管理",
            Screen::Settings => "设置",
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
}

#[derive(Debug, Clone)]
enum Message {
    ToggleTheme,
    Go(Screen),
    Dashboard(DashMessage),
    Startup(StartupMessage),
    Settings(SettingsMessage),
}

impl Sandbox for App {
    type Message = Message;

    fn new() -> Self {
        Self {
            theme: theme::AppTheme::default(),
            mode: AppMode::Simple,
            screen: Screen::Dashboard,
            dashboard: DashState::new(),
            startup: StartupState::new(),
        }
    }

    fn title(&self) -> String {
        "SysMaster-Pro".to_string()
    }

    fn theme(&self) -> iced::Theme {
        self.theme.to_iced()
    }

    fn update(&mut self, message: Message) {
        match message {
            Message::ToggleTheme => self.theme = self.theme.toggle(),
            Message::Go(s) => self.screen = s,
            Message::Dashboard(m) => self.dashboard.update(m),
            Message::Startup(m) => self.startup.update(m),
            Message::Settings(m) => match m {
                SettingsMessage::SetMode(mode) => self.mode = mode,
                SettingsMessage::SetTheme(t) => self.theme = t,
            },
        }
    }

    fn view(&self) -> Element<'_, Message> {
        let sidebar = container(
            column![
                text("SysMaster-Pro").size(22u16),
                Space::with_height(16u16),
                nav_button("系统概览", Screen::Dashboard, self.screen),
                nav_button("启动项管理", Screen::Startup, self.screen),
                nav_button("设置", Screen::Settings, self.screen),
                expert_section(self.mode),
            ]
            .spacing(8u16)
            .padding(12u16)
            .width(Length::Fixed(220.0)),
        )
        .height(Length::Fill);

        let topbar = row![
            text(self.screen.title()).size(18u16),
            Space::with_width(Length::Fill),
            button("切换主题").on_press(Message::ToggleTheme),
        ]
        .align_y(iced::Alignment::Center)
        .padding(10u16)
        .spacing(10u16);

        let body: Element<'_, Message> = match self.screen {
            Screen::Dashboard => scrollable(self.dashboard.view().map(Message::Dashboard)),
            Screen::Startup => scrollable(self.startup.view().map(Message::Startup)),
            Screen::Settings => {
                scrollable(settings::view(self.mode, self.theme).map(Message::Settings))
            }
        };

        let content = container(column![topbar, body])
            .width(Length::Fill)
            .height(Length::Fill)
            .padding(16u16);

        row![sidebar, content].into()
    }
}

/// 侧边栏导航按钮：当前屏以 `>` 前缀标记（自定义令牌配色留待 P1 后续）。
fn nav_button(
    label: &'static str,
    target: Screen,
    current: Screen,
) -> iced::widget::Button<'static, Message> {
    let label = if current == target {
        format!("> {label}")
    } else {
        label.to_string()
    };
    button(label)
        .width(Length::Fill)
        .on_press(Message::Go(target))
}

/// 专家版屏位：仅在专家模式显示；屏幕本体 P2 逐屏接入，当前标为待接入。
fn expert_section(mode: AppMode) -> iced::widget::Column<'static, Message> {
    if mode == AppMode::Expert {
        column![
            Space::with_height(12u16),
            text("专家版").size(12u16),
            text("· 进程管理（P2）").size(12u16),
            text("· 网络连接（P2）").size(12u16),
            text("· 日志查看（P2）").size(12u16),
            text("· 定时维护（P2）").size(12u16),
        ]
        .spacing(4u16)
    } else {
        column![text("其余屏幕 P1/P2 接入").size(12u16)].spacing(4u16)
    }
}
