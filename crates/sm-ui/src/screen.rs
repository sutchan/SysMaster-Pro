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
            // 与屏内容器 `screen:disk_cleanup`、i18n key `screen.disk_cleanup` 对齐；
            // 旧值 `disk-cleanup` 会让 `nav:` / `screen-root:` 与 `screen:` 三套标识
            // 出现连字符/下划线分裂，UI 自动化按 id 定位时需两套规则。
            Screen::DiskCleanup => "disk_cleanup",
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

    /// 由稳定 id 反解屏位（`--screen=<id>` 深链启动用，如 `sm-ui.exe --screen=logs`）。
    ///
    /// 与 [`Screen::id`] 严格互逆；未知 id 返回 `None`，由调用方 fail-closed（不静默落到概览，
    /// 否则「指定了屏却看到概览」会被误读成该屏渲染正常）。
    pub fn from_id(id: &str) -> Option<Screen> {
        match id.trim() {
            "dashboard" => Some(Screen::Dashboard),
            "startup" => Some(Screen::Startup),
            "settings" => Some(Screen::Settings),
            "disk_cleanup" => Some(Screen::DiskCleanup),
            "memory" => Some(Screen::Memory),
            "optimize" => Some(Screen::Optimize),
            "process" => Some(Screen::Process),
            "network" => Some(Screen::Network),
            "logs" => Some(Screen::Logs),
            "maintenance" => Some(Screen::Maintenance),
            _ => None,
        }
    }
}

#[cfg(test)]
mod tests;
