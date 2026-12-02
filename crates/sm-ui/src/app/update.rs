//! crates/sm-ui/src/app/update.rs — 根消息分发（自 `app.rs` 拆分，保持单文件 ≤200 行）
//!
//! 各屏 `update` 可能返回 `Task`（把系统枚举 / 测速移出主循环）；本模块负责把屏内
//! 任务映射回根消息。尚未异步化的屏（纯本地状态或无重度 IO）以 `Task::none()` 收口，
//! 保持根 `update` 返回类型统一。

use iced::Task;

use super::{navigation, scheduler, App, Message};
use crate::screen::Screen;
use crate::settings::{AppMode, Message as SettingsMessage};

/// 根 `update`：先改根状态 / 屏内状态，再返回需要调度到后台的任务。
pub(super) fn handle(app: &mut App, message: Message) -> Task<Message> {
    // 任何用户/界面消息都重置空闲基准；Tick 与后台完成不是「用户活动」。
    if !matches!(&message, Message::Tick | Message::IdleMaintenanceDone(_)) {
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
                SettingsMessage::SetLanguage(l) => {
                    app.language = l;
                    crate::i18n::set_lang(l);
                    // 各屏提示是操作时按旧语言生成的成品字符串，静态文案会随
                    // t() 即时更新但缓存不会 ⇒ 必须一并失效，否则界面语言混杂。
                    navigation::clear_transient(app);
                    app.persist_prefs();
                }
            }
            Task::none()
        }
        Message::Dashboard(m) => app.dashboard.update(m).map(Message::Dashboard),
        Message::Network(m) => app.network.update(m).map(Message::Network),
        // 以下屏尚未异步化（`update` 无返回值）：保持原同步语义，待后续轮次迁移。
        Message::Startup(m) => {
            app.startup.update(m);
            Task::none()
        }
        Message::DiskCleanup(m) => {
            app.disk_cleanup.update(m);
            Task::none()
        }
        Message::Memory(m) => {
            app.memory.update(m);
            Task::none()
        }
        Message::Optimize(m) => {
            app.optimize.update(m);
            Task::none()
        }
        Message::Process(m) => {
            app.process.update(m);
            Task::none()
        }
        Message::Logs(m) => {
            app.logs.update(m);
            Task::none()
        }
        Message::Maintenance(m) => {
            app.maintenance.update(m);
            Task::none()
        }
    }
}
