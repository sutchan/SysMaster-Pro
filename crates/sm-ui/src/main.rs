//! crates/sm-ui/src/main.rs v1.8.225 — SysMaster-Pro 纯 Rust 桌面 UI（Iced）入口
//!
//! P0：可运行原生窗口 + 侧导/顶栏 + 亮暗主题 + 系统概览接真实 metrics。
//! P1：启动项管理、设置、C盘清理、内存清理、系统优化。
//! P2（v1.8.203）：新增 4 个专家屏——进程管理 / 网络连接 / 日志查看 / 定时维护，
//!   侧栏在专家模式下可达；简单版切回时若停留在专家屏则回到概览（避免空屏）。
//! F-1：界面偏好（模式 / 主题）经 `prefs.rs` 跨重启持久化（写入失败如实提示）。
//! F-3：导航当前屏改用主题令牌强调色（`theme.rs`），不再以 `> ` 文本前缀表达状态。
//! F-4（v1.8.204）：界面多语言（`i18n/` 目录：`mod.rs` + `table.rs`，简体中文默认 → 繁体中文 → English）；
//!   语言偏好随 F-1 一并持久化，所有用户可见文案经 `i18n::t()` / `i18n::tf()` 取得。
//! PR-02（v1.8.225）：宿主能力——单实例互斥锁、系统托盘、窗口状态持久化（`window_host.rs` /
//!   `tray.rs` / `win32.rs`）与 exe 图标 / 版本资源（`build.rs`），窗口标题含工作区版本号。
//!
//! iced 0.14：`iced::application(boot, update, view)` 构建器；根 `update` 须返回 `Task`
//! （无副作用时 `Task::none()`）。所有尺寸/间距/内边距参数为 f32。
//!
//! 根 Model 与消息枚举见 `app.rs`（自本文件拆分，保持单文件 ≤200 行）。

#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

mod app;
mod dashboard;
mod disk_cleanup;
mod elevated_entry;
mod i18n;
mod icons;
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
mod window_host;

#[cfg(windows)]
mod tray;
#[cfg(windows)]
mod win32;

use app::App;

fn main() -> iced::Result {
    // 提权子进程必须在单实例锁 / UI 初始化之前退出，避免误唤回普通实例。
    if let Some(code) = elevated_entry::run_if_elevated(std::env::args()) {
        std::process::exit(code);
    }
    // PR-27：panic 落盘后仍交给默认 hook，保留原始诊断输出。
    sm_core::diagnostics::install_panic_hook(env!("CARGO_PKG_VERSION"));
    // PR-02：单实例——已有实例运行时唤回其主窗口并退出当前进程；
    // 首个实例的互斥锁句柄保活到 main 结束（随进程退出由系统回收）。
    #[cfg(windows)]
    let _instance_lock = window_host::acquire_single_instance();

    // 深链启动：`--screen=<id>` 直接落在指定屏（CI 用它逐屏抓图，验证各屏真的渲染出不同内容）。
    // 未知 id 一律 fail-closed 退出 2：静默回落到概览屏会让「指定屏却看到概览」被误读成该屏正常。
    let boot_screen = match screen_arg_from(std::env::args()) {
        Ok(s) => s,
        Err(bad) => {
            eprintln!("--screen 取值无效：{bad}（可选：dashboard / startup / settings / disk_cleanup / memory / optimize / process / network / logs / maintenance）");
            std::process::exit(2);
        }
    };

    let settings = iced::window::Settings {
        size: iced::Size::new(1280.0, 800.0),
        min_size: Some(iced::Size::new(640.0, 400.0)),
        icon: icons::window_icon(),
        // 关闭主窗口由 window_host 接管：落盘后隐藏到托盘，不直接退出。
        exit_on_close_request: false,
        ..Default::default()
    };

    iced::application(
        move || App::new_with_screen(boot_screen),
        App::update,
        App::view,
    )
    .title(|_app: &App| window_host::window_title())
    .window(settings)
    .theme(|app: &App| app.theme.to_iced())
    // PR-30 键盘导航 + PR-20 空闲调度 + PR-02 窗口事件 / 托盘轮询。
    .subscription(|app: &App| app.subscription())
    .run()
}

/// 解析 `--screen=<id>`（也接受 `--screen <id>`）：`None` = 未指定，`Some(None)`-风格用
/// `Ok(None)` 表达；`Err(原文)` 表示给了但取值非法（调用方 fail-closed）。
fn screen_arg_from<I: Iterator<Item = String>>(args: I) -> Result<Option<screen::Screen>, String> {
    let mut args = args.skip(1).peekable();
    while let Some(arg) = args.next() {
        let raw = if let Some(v) = arg.strip_prefix("--screen=") {
            Some(v.to_string())
        } else if arg == "--screen" {
            args.next()
        } else {
            None
        };
        if let Some(v) = raw {
            return match screen::Screen::from_id(&v) {
                Some(s) => Ok(Some(s)),
                None => Err(v),
            };
        }
    }
    Ok(None)
}
