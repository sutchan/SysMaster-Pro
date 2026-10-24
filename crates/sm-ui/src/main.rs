//! crates/sm-ui/src/main.rs — SysMaster-Pro 纯 Rust 桌面 UI（Iced）· P0 骨架
//!
//! P0 目标：可运行原生窗口 + 侧导/顶栏 + 亮暗主题 + 系统概览接真实 collect_metrics。
//! 其余屏幕自 P1 起逐屏接入；2s 自动刷新 subscription、自定义令牌 palette 亦留待后续。

mod dashboard;
mod theme;

use iced::widget::{button, column, container, row, scrollable, text, Space};
use iced::{Element, Length, Sandbox, Settings};

use dashboard::{Message as DashMessage, State as DashState};

fn main() -> iced::Result {
    App::run(Settings::default())
}

/// 应用根 Model（Elm 架构）。
struct App {
    theme: theme::AppTheme,
    dashboard: DashState,
}

#[derive(Debug, Clone)]
enum Message {
    ToggleTheme,
    Dashboard(DashMessage),
}

impl Sandbox for App {
    type Message = Message;

    fn new() -> Self {
        Self {
            theme: theme::AppTheme::default(),
            dashboard: DashState::new(),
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
            Message::Dashboard(m) => self.dashboard.update(m),
        }
    }

    fn view(&self) -> Element<'_, Message> {
        let sidebar = container(
            column![
                text("SysMaster-Pro").size(22u16),
                Space::with_height(16u16),
                button("系统概览").width(Length::Fill),
                text("其余屏幕 P1 接入").size(12u16),
            ]
            .spacing(8u16)
            .padding(12u16)
            .width(Length::Fixed(220.0)),
        )
        .height(Length::Fill);

        let topbar = row![
            text("系统概览").size(18u16),
            Space::with_width(Length::Fill),
            button("切换主题").on_press(Message::ToggleTheme),
        ]
        .align_y(iced::Alignment::Center)
        .padding(10u16)
        .spacing(10u16);

        let body = column![
            topbar,
            scrollable(self.dashboard.view().map(Message::Dashboard))
        ];

        let content = container(body)
            .width(Length::Fill)
            .height(Length::Fill)
            .padding(16u16);

        row![sidebar, content].into()
    }
}
