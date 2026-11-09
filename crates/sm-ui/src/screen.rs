//! crates/sm-ui/src/screen.rs v1.8.204 — 屏位枚举（Elm 架构的导航目标）
//!
//! P2（v1.8.203）：新增 4 个专家版屏（进程管理 / 网络连接 / 日志查看 / 定时维护）。
//! `is_expert()` 决定屏位在简单版下是否可见（隐藏即不可达，避免空屏）。
//! F-4（v1.8.204）：`title()` 经 `i18n::t()` 按当前语言取文案。

/// 当前屏幕。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Screen {
    Dashboard,
    Startup,
    Settings,
    DiskCleanup,
    Memory,
    Optimize,
    Process,
    Network,
    Logs,
    Maintenance,
}

impl Screen {
    /// 屏标题（顶栏与导航共用；F-4：按当前语言取文案）。
    pub fn title(self) -> &'static str {
        let key = match self {
            Screen::Dashboard => "screen.dashboard",
            Screen::Startup => "screen.startup",
            Screen::Settings => "screen.settings",
            Screen::DiskCleanup => "screen.disk_cleanup",
            Screen::Memory => "screen.memory",
            Screen::Optimize => "screen.optimize",
            Screen::Process => "screen.process",
            Screen::Network => "screen.network",
            Screen::Logs => "screen.logs",
            Screen::Maintenance => "screen.maintenance",
        };
        crate::i18n::t(key)
    }

    /// 稳定元素标识（`nav:<id>` / `screen:<id>`），供 UI 测试与无障碍定位。
    pub fn id(self) -> &'static str {
        match self {
            Screen::Dashboard => "dashboard",
            Screen::Startup => "startup",
            Screen::Settings => "settings",
            Screen::DiskCleanup => "disk-cleanup",
            Screen::Memory => "memory",
            Screen::Optimize => "optimize",
            Screen::Process => "process",
            Screen::Network => "network",
            Screen::Logs => "logs",
            Screen::Maintenance => "maintenance",
        }
    }

    /// 是否为专家版专属屏（仅专家模式可见 / 可达）。
    pub fn is_expert(self) -> bool {
        matches!(
            self,
            Screen::Process | Screen::Network | Screen::Logs | Screen::Maintenance
        )
    }
}
