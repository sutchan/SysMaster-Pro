//! crates/sm-ui/src/main.rs v1.8.205 — SysMaster-Pro 纯 Rust 桌面 UI（Iced）入口
//!
//! P0：可运行原生窗口 + 侧导/顶栏 + 亮暗主题 + 系统概览接真实 collect_metrics。
//! P1：启动项管理、设置、C盘清理、内存清理、系统优化。
//! P2（v1.8.203）：新增 4 个专家屏——进程管理 / 网络连接 / 日志查看 / 定时维护，
//!   侧栏在专家模式下可达；简单版切回时若停留在专家屏则回到概览（避免空屏）。
//! F-1：界面偏好（模式 / 主题）经 `prefs.rs` 跨重启持久化（写入失败如实提示）。
//! F-3：导航当前屏改用主题令牌强调色（`theme.rs`），不再以 `> ` 文本前缀表达状态。
//! F-4（v1.8.204）：界面多语言（`i18n/` 目录：`mod.rs` + `table.rs`，简体中文默认 → 繁体中文 → English）；
//!   语言偏好随 F-1 一并持久化，所有用户可见文案经 `i18n::t()` / `i18n::tf()` 取得。
//!
//! iced 0.14：`iced::application(boot, update, view)` 构建器；根 `update` 须返回 `Task`
//! （无副作用时 `Task::none()`）。所有尺寸/间距/内边距参数为 f32。
//!
//! 根 Model 与消息枚举见 `app.rs`（自本文件拆分，保持单文件 ≤200 行）。

mod app;
mod dashboard;
mod disk_cleanup;
mod i18n;
mod logs;
mod maintenance;
mod memory;
mod nav;
mod network;
mod optimize;
mod prefs;
mod process;
mod screen;
mod settings;
mod startup;
mod theme;

use app::App;

fn main() -> iced::Result {
    iced::application(App::new, App::update, App::view)
        .title(|_app: &App| "SysMaster-Pro".to_string())
        .theme(|app: &App| app.theme.to_iced())
        // PR-30：键盘导航（Ctrl+Tab / Ctrl+方向键）经根订阅接入。
        .subscription(|app: &App| app.subscription())
        .run()
}
