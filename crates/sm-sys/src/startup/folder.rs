//! crates/sm-sys/src/startup/folder.rs v1.8.201
//!
//! 自启项 · 启动文件夹源（从 `startup.rs` 拆分，200 行门禁）：
//! 枚举用户/全局启动文件夹的 `.lnk`；`lnk:` 开关在启动文件夹与同级
//! `Disabled` 子目录间移动文件（软禁用，保留可恢复）。

use sm_core::models::StartupItem;

#[cfg(test)]
mod tests;

/// 枚举用户 + 全局启动文件夹中的 `.lnk` 自启项。
///
/// ⚠️ id 必须带来源作用域（`lnk:user:` / `lnk:all:`），否则 `toggle_folder_item`
/// 无法区分来源、会对全局项误操作用户目录（fail-open 假成功）。见 v1.8.201 修复。
pub(super) fn startup_folder_items() -> Vec<StartupItem> {
    let mut out = Vec::new();
    if let Some(dir) = user_startup_dir() {
        out.extend(folder_items_in(&dir, "user"));
    }
    if let Some(dir) = allusers_startup_dir() {
        out.extend(folder_items_in(&dir, "all"));
    }
    out
}

/// 枚举单个启动文件夹内的 `.lnk` 自启项，`scope` 写入 id 以区分来源。
fn folder_items_in(dir: &str, scope: &str) -> Vec<StartupItem> {
    let mut out = Vec::new();
    if let Ok(entries) = std::fs::read_dir(dir) {
        for e in entries.flatten() {
            let p = e.path();
            if p.extension().and_then(|s| s.to_str()) == Some("lnk") {
                let name = p
                    .file_stem()
                    .and_then(|s| s.to_str())
                    .unwrap_or("")
                    .to_string();
                out.push(StartupItem {
                    id: format!("lnk:{scope}:{name}"),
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
    out
}

/// `lnk:` 开关：禁用=移入同级 `Disabled` 子目录；启用=移回启动文件夹。
///
/// `scope` 决定操作哪一个启动文件夹（`user`=当前用户，`all`=全局），
/// 与 [`startup_folder_items`] 写入 id 的来源作用域一致。
pub(super) fn toggle_folder_item(scope: &str, name: &str, enabled: bool) -> Result<String, String> {
    let dir = match scope {
        "all" => allusers_startup_dir().ok_or("找不到全局启动文件夹")?,
        _ => user_startup_dir().ok_or("找不到用户启动文件夹")?,
    };
    toggle_in_dir(&dir, name, enabled)
}

/// `lnk:` 开关的实际动作（目录由调用方给定，便于用临时目录单测）。
fn toggle_in_dir(dir: &str, name: &str, enabled: bool) -> Result<String, String> {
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
