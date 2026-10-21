// src-tauri/src/main.rs v1.8.184
// SysMaster-Pro Tauri 2 宿主入口（M-02）：
// - 单实例锁（二次启动聚焦既有窗口）；
// - 关闭主窗口 → 隐藏到系统托盘（真实接线，托盘菜单含「打开 / 退出」）；
// - M-05 窗口状态：启动恢复、移动/缩放防抖 500ms 落盘、最大化保留正常态边界。
//
// ⚠️ v1.8.168（第 11 轮审查）：窗口状态逻辑拆至 `window_state_host.rs`
// （状态与快照）+ `window_state_io.rs`（恢复/防抖/事件），
// 本文件只保留宿主装配（原先 240 行，超 200 行门禁且职责混杂）。
//
// ⚠️ v1.8.184（Tauri 2.12 本机编译修复）：
// - `WebviewWindow` 无 `Deref<Target=Window>` 且 `App` 无 `get_window`，窗口状态函数
//   经 `WindowGeometry` trait 同时接受 `&Window`（事件回调）与 `&WebviewWindow`
//   （`get_webview_window`），故此处仍取 `WebviewWindow` 直传；
// - 托盘菜单事件 `event.id()` 为 `&MenuId`，匹配前经 `.as_ref()` 转 `&str`。
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

mod commands;
mod window_state_host;
mod window_state_io;

use tauri::menu::{Menu, MenuItem};
use tauri::tray::{MouseButton, MouseButtonState, TrayIconBuilder, TrayIconEvent};
use tauri::{AppHandle, Manager, WindowEvent};

use window_state_host::WindowStateHost;
use window_state_io::{attach_channel, focus_main, on_window_event, restore_window, save_now};

/// 构造托盘菜单（打开 / 退出）。
fn tray_menu(app: &AppHandle) -> Menu<tauri::Wry> {
    let open =
        MenuItem::with_id(app, "open", "打开", true, None::<&str>).expect("托盘菜单项创建失败");
    let quit =
        MenuItem::with_id(app, "quit", "退出", true, None::<&str>).expect("托盘菜单项创建失败");
    Menu::with_items(app, &[&open, &quit]).expect("托盘菜单创建失败")
}

fn main() {
    tauri::Builder::default()
        // 宿主状态：必须先于任何 `app.state::<WindowStateHost>()` 注册，
        // 否则未 manage 时 `state()` 会 panic。
        .manage(WindowStateHost::default())
        // 单实例锁：二次启动聚焦既有窗口而非新开（须在 setup 前注册）。
        .plugin(tauri_plugin_single_instance::init(|app, _args, _cwd| {
            focus_main(app);
        }))
        .setup(|app| {
            let handle = app.handle().clone();
            let host = app.state::<WindowStateHost>();

            // 先装配落盘通道，再恢复窗口（顺序保证恢复期抑制标志已就位）。
            attach_channel(&host).map_err(std::io::Error::other)?;

            // M-05：启动恢复窗口状态。
            if let Some(w) = app.get_webview_window("main") {
                restore_window(&host, &w);
            }

            // 系统托盘：真实接线（菜单驱动，非死开关）。
            let menu = tray_menu(&handle);
            let mut builder = TrayIconBuilder::with_id("main")
                .menu(&menu)
                .show_menu_on_left_click(false)
                .on_menu_event(|app, event| match event.id().as_ref() {
                    "open" => focus_main(app),
                    "quit" => {
                        // 退出前同步落盘（防抖线程可能有未落盘的尾部状态）。
                        let host = app.state::<WindowStateHost>();
                        if let Some(w) = app.get_webview_window("main") {
                            save_now(&host, &w);
                        }
                        app.exit(0);
                    }
                    _ => {}
                })
                .on_tray_icon_event(|tray, event| {
                    if let TrayIconEvent::Click {
                        button: MouseButton::Left,
                        button_state: MouseButtonState::Up,
                        ..
                    } = event
                    {
                        focus_main(tray.app_handle());
                    }
                });
            if let Some(icon) = app.default_window_icon() {
                builder = builder.icon(icon.clone());
            }
            builder.build(app)?;
            Ok(())
        })
        .on_window_event(|window, event| {
            let host = window.app_handle().state::<WindowStateHost>();
            match event {
                // 关闭主窗口 → 隐藏到托盘（契约：非销毁）。
                WindowEvent::CloseRequested { api, .. } => {
                    // 隐藏前先落盘：隐藏后 outer_size 在部分平台返回 0。
                    save_now(&host, window);
                    api.prevent_close();
                    let _ = window.hide();
                }
                // 移动/缩放 → 防抖落盘（最小化在 snapshot 内被排除）。
                WindowEvent::Moved(_) | WindowEvent::Resized(_) => {
                    on_window_event(&host, window, event);
                }
                _ => {}
            }
        })
        // M-06~M-14：注册 12 个采集/维护命令（实现见 `commands` 模块）。
        .invoke_handler(tauri::generate_handler![
            commands::collect_metrics,
            commands::list_processes,
            commands::query_process_name,
            commands::list_connections,
            commands::list_startup_items,
            commands::toggle_startup_item,
            commands::clean_junk,
            commands::trim_memory,
            commands::list_large_files,
            commands::probe_network_latency,
            commands::collect_hardware,
            commands::run_maintenance,
            commands::end_process,
        ])
        .run(tauri::generate_context!())
        .expect("SysMaster-Pro 宿主启动失败");
}
