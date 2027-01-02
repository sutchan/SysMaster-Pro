//! crates/sm-ui/src/app/update.rs — 根消息分发（自 `app.rs` 拆分，保持单文件 ≤200 行）
//!
//! 各屏 `update` 可能返回 `Task`（把系统枚举 / 测速移出主循环）；本模块负责把屏内
//! 任务映射回根消息。尚未异步化的屏（纯本地状态或无重度 IO）以 `Task::none()` 收口，
//! 保持根 `update` 返回类型统一。

use iced::Task;

use super::{navigation, scheduler, App, Message};
use crate::screen::Screen;
use crate::settings::{AppMode, Message as SettingsMessage};
use crate::window_host;

/// 根 `update`：先改根状态 / 屏内状态，再返回需要调度到后台的任务。
pub(super) fn handle(app: &mut App, message: Message) -> Task<Message> {
    // 任何用户/界面消息都重置空闲基准；Tick、后台完成与窗口/托盘后台事件不是「用户活动」。
    if !matches!(
        &message,
        Message::Tick
            | Message::IdleMaintenanceDone(_)
            | Message::WindowEvent(..)
            | Message::WindowRawId(_)
            | Message::TrayPolled
    ) {
        app.idle.note_activity(scheduler::now_ms());
    }
    match message {
        // 空闲调度：每分钟检查一次，满足阈值时派发内存整理。
        Message::Tick => scheduler::on_tick(app),
        Message::IdleMaintenanceDone(call) => {
            app.idle_running = false;
            let detail = call
                .value
                .as_ref()
                .map(|r| format!("空闲维护完成：ok={} {}", r.ok, r.detail))
                .unwrap_or_else(|| format!("空闲维护失败：{}", call.message));
            scheduler::log(&detail);
            app.maintenance.apply_result(call);
            Task::none()
        }
        // 键盘订阅未命中快捷键 / 无可执行动作时的空消息。
        Message::Noop => Task::none(),
        // 键盘导航：与侧栏共用 `navigation::navigate`，专家屏在简单版下被钳制。
        Message::Navigate(delta) => {
            navigation::cycle(app, delta);
            Task::none()
        }
        Message::DiagnosticsExported(result) => {
            match result {
                Ok(path) => {
                    app.prefs_notice = Some(crate::i18n::tf(
                        "app.diagnostics_exported",
                        &[("path", &path.display().to_string())],
                    ));
                    #[cfg(windows)]
                    let _ = std::process::Command::new("explorer.exe")
                        .arg(&path)
                        .spawn();
                }
                Err(e) => {
                    app.prefs_notice =
                        Some(crate::i18n::tf("app.diagnostics_failed", &[("msg", &e)]))
                }
            }
            Task::none()
        }
        Message::ToggleTheme => {
            app.theme = app.theme.toggle();
            app.persist_prefs();
            Task::none()
        }
        Message::Go(target) => {
            navigation::navigate(app, target);
            Task::none()
        }
        Message::Settings(m) => {
            match m {
                SettingsMessage::SetMode(mode) => {
                    app.mode = mode;
                    // 专家专属屏在切回简单版时回到概览，避免停留在不可见屏。
                    if mode == AppMode::Simple && app.screen.is_expert() {
                        app.screen = Screen::Dashboard;
                    }
                    app.persist_prefs();
                }
                SettingsMessage::SetTheme(t) => {
                    app.theme = t;
                    app.persist_prefs();
                }
                SettingsMessage::ExportDiagnostics => {
                    return Task::perform(
                        async {
                            let source =
                                sm_core::diagnostics::default_dir().ok_or("未找到 LOCALAPPDATA")?;
                            let documents = std::env::var_os("USERPROFILE")
                                .map(std::path::PathBuf::from)
                                .map(|p| p.join("Documents"))
                                .ok_or("未找到 USERPROFILE")?;
                            sm_core::diagnostics::export_diagnostics(&source, &documents)
                                .map_err(|e| e.to_string())
                        },
                        Message::DiagnosticsExported,
                    );
                }
                SettingsMessage::SetLanguage(l) => {
                    app.language = l;
                    crate::i18n::set_lang(l);
                    // 各屏提示是操作时按旧语言生成的成品字符串，静态文案会随
                    // t() 即时更新但缓存不会 ⇒ 必须一并失效，否则界面语言混杂。
                    navigation::clear_transient(app);
                    window_host::refresh_tray_labels();
                    app.persist_prefs();
                }
            }
            Task::none()
        }
        // 各屏 update 统一返回 Task：系统枚举 / 写入 / 测速在后台线程执行，
        // 不在 Iced 主循环内阻塞（ui-component-spec.md §5.2）。
        Message::Dashboard(m) => app.dashboard.update(m).map(Message::Dashboard),
        Message::Startup(m) => app.startup.update(m).map(Message::Startup),
        Message::DiskCleanup(m) => app.disk_cleanup.update(m).map(Message::DiskCleanup),
        Message::Memory(m) => app.memory.update(m).map(Message::Memory),
        Message::Optimize(m) => app.optimize.update(m).map(Message::Optimize),
        Message::Process(m) => app.process.update(m).map(Message::Process),
        Message::Network(m) => app.network.update(m).map(Message::Network),
        Message::Logs(m) => {
            app.logs.update(m);
            Task::none()
        }
        Message::Maintenance(m) => app.maintenance.update(m).map(Message::Maintenance),
        // PR-02 宿主窗口能力：窗口事件 / 原始句柄绑定 / 托盘动作轮询。
        Message::WindowEvent(id, event) => window_host::on_window_event(id, &event),
        Message::WindowRawId(raw) => {
            window_host::attach_main_window(raw);
            Task::none()
        }
        Message::TrayPolled => window_host::on_tray_poll(),
    }
}

#[cfg(test)]
mod tests;
