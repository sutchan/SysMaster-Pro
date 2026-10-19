//! crates/sm-sys/src/startup/folder.rs v1.8.185
//!
//! 自启项 · 启动文件夹源（从 `startup.rs` 拆分，200 行门禁）：
//! 枚举用户/全局启动文件夹的 `.lnk`；`lnk:` 开关在启动文件夹与同级
//! `Disabled` 子目录间移动文件（软禁用，保留可恢复）。

use sm_core::models::StartupItem;

/// 枚举用户 + 全局启动文件夹中的 `.lnk` 自启项。
pub(super) fn startup_folder_items() -> Vec<StartupItem> {
    let mut out = Vec::new();
    let folders = vec![user_startup_dir(), allusers_startup_dir()];
    for dir in folders.into_iter().flatten() {
        if let Ok(entries) = std::fs::read_dir(&dir) {
            for e in entries.flatten() {
                let p = e.path();
                if p.extension().and_then(|s| s.to_str()) == Some("lnk") {
                    let name = p
                        .file_stem()
                        .and_then(|s| s.to_str())
                        .unwrap_or("")
                        .to_string();
                    out.push(StartupItem {
                        id: format!("lnk:{name}"),
                        name,
                        publisher: String::new(),
                        path: p.to_string_lossy().to_string(),
                        item_type: "folder".into(),
                        impact: "低".into(),
                        boot_delay_seconds: 0.0,
                        is_enabled: true,
                    });
                }
            }
        }
    }
    out
}

/// `lnk:` 开关：禁用=移入同级 `Disabled` 子目录；启用=移回启动文件夹。
pub(super) fn toggle_folder_item(name: &str, enabled: bool) -> Result<String, String> {
    let dir = user_startup_dir().ok_or("找不到用户启动文件夹")?;
    let active = format!("{dir}\\{name}.lnk");
    let disabled_dir = format!("{dir}\\Disabled");
    let disabled = format!("{disabled_dir}\\{name}.lnk");
    if enabled {
        if std::path::Path::new(&disabled).exists() {
            std::fs::create_dir_all(&disabled_dir).ok();
            std::fs::rename(&disabled, &active).map_err(|e| format!("还原失败：{e}"))?;
        }
    } else {
        std::fs::create_dir_all(&disabled_dir).map_err(|e| format!("创建备份目录失败：{e}"))?;
        if std::path::Path::new(&active).exists() {
            std::fs::rename(&active, &disabled).map_err(|e| format!("禁用失败：{e}"))?;
        }
    }
    Ok("ok".into())
}

/// 用户启动文件夹（`%APPDATA%\...\Startup`）。
fn user_startup_dir() -> Option<String> {
    std::env::var("APPDATA")
        .ok()
        .map(|p| format!("{p}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup"))
}

/// 全局启动文件夹（`%ALLUSERSPROFILE%\...\Startup`）。
fn allusers_startup_dir() -> Option<String> {
    std::env::var("ALLUSERSPROFILE")
        .ok()
        .map(|p| format!("{p}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup"))
}
