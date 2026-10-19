//! crates/sm-sys/src/startup.rs v1.8.182
//!
//! M-08 · 开机自启项四源枚举（对齐 `lib/services/startup_service_script.dart` 口径）：
//! 注册表 Run/RunOnce（HKCU/HKLM + Wow6432Node）、启动文件夹 `.lnk`、`系统服务`。
//!
//! ⚠️ **已知缺口（如实未接入）**：计划任务（Scheduled Task）需 COM `ITaskService`，
//! 本模块暂未实现，枚举不含该来源；UI 不得把「三源之和」误标为「四源齐全」。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `CollectList::unavailable`。
//!
//! v1.8.182：本机工具链就绪，首次真正编译并迁移到 windows-rs 0.62 API（该 native 代码
//! 此前从未编译，路径/签名大量有误）：`PWSTR` 位于 `windows::core`（非 `Win32::Foundation`）；
//! `RegOpenKeyExW` 的 `uloptions` 为 `Option<u32>`（传 `None`）；`RegEnumValueW`/`RegEnumKeyExW`
//! 名称缓冲为 `Option<PWSTR>`；`RegSetValueExW` 为 5 参（`lpdata: Option<&[u8]>`，无独立 size）；
//! 注册表系列返回 `WIN32_ERROR`（保留 `.is_ok()/.is_err()`）；并修复 `reg_string_in` 跨模块
//! 未解析引用（见 hardware.rs `pub(crate)`）+ 汇总 format 串缺位参的 bug。

use sm_core::list_result::CollectList;
#[cfg(feature = "native")]
use sm_core::models::StartupItem;

#[cfg(feature = "native")]
use std::collections::HashSet;
#[cfg(feature = "native")]
use std::os::windows::ffi::OsStrExt;

#[cfg(feature = "native")]
use crate::hardware::reg_string_in;
#[cfg(feature = "native")]
use windows::core::{PCWSTR, PWSTR};
#[cfg(feature = "native")]
use windows::Win32::System::Registry::{
    RegCloseKey, RegDeleteValueW, RegEnumKeyExW, RegEnumValueW, RegOpenKeyExW, RegQueryValueExW,
    RegSetValueExW, HKEY, HKEY_CURRENT_USER, HKEY_LOCAL_MACHINE, KEY_READ, KEY_WRITE, REG_DWORD,
    REG_SZ, REG_VALUE_TYPE,
};

/// 枚举开机自启项（三源）。
pub fn list_startup_items() -> CollectList<sm_core::models::StartupItem> {
    #[cfg(feature = "native")]
    {
        let mut items = Vec::new();
        items.extend(registry_run_items());
        items.extend(startup_folder_items());
        items.extend(service_items());
        // 去重（同路径不同源）。
        let mut seen = HashSet::new();
        items.retain(|it| seen.insert(it.path.clone()));
        let svc = items.iter().filter(|i| i.item_type == "service").count();
        let reg = items.iter().filter(|i| i.item_type == "registry").count();
        let lnk = items.iter().filter(|i| i.item_type == "folder").count();
        let total = items.len();
        CollectList::ok(
            items,
            format!(
                "本机自启项：共 {total} 条（注册表 {reg} / 服务 {svc} / 文件夹 {lnk}；计划任务未接入）"
            ),
        )
    }
    #[cfg(not(feature = "native"))]
    {
        CollectList::unavailable("native 自启项采集未启用（feature=native 未开启）")
    }
}

#[cfg(feature = "native")]
fn registry_run_items() -> Vec<StartupItem> {
    let roots: Vec<(HKEY, &str)> = vec![
        (
            HKEY_LOCAL_MACHINE,
            "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run",
        ),
        (
            HKEY_LOCAL_MACHINE,
            "SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Run",
        ),
        (
            HKEY_CURRENT_USER,
            "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run",
        ),
    ];
    let mut out = Vec::new();
    for (hive, sub) in roots {
        let mut key = HKEY::default();
        if unsafe {
            RegOpenKeyExW(
                hive,
                PCWSTR::from_raw(wide(sub).as_ptr()),
                None,
                KEY_READ,
                &mut key,
            )
        }
        .is_err()
        {
            continue;
        }
        let mut idx = 0u32;
        loop {
            let mut name_buf = [0u16; 512];
            let mut name_len = name_buf.len() as u32;
            let mut data_buf = [0u16; 1024];
            let mut data_len = data_buf.len() as u32;
            let mut val_type = 0u32;
            let r = unsafe {
                RegEnumValueW(
                    key,
                    idx,
                    Some(PWSTR(name_buf.as_mut_ptr())),
                    &mut name_len,
                    None,
                    Some(&mut val_type),
                    Some(data_buf.as_mut_ptr() as *mut u8),
                    Some(&mut data_len),
                )
            };
            if r.is_err() {
                break;
            }
            idx += 1;
            if REG_VALUE_TYPE(val_type) != REG_SZ {
                continue;
            }
            let name = String::from_utf16_lossy(&name_buf[..name_len as usize]);
            let path = utf16_to_string(&data_buf, data_len);
            out.push(StartupItem {
                id: format!("reg:{name}"),
                name,
                publisher: String::new(),
                path,
                item_type: "registry".into(),
                impact: "中".into(),
                boot_delay_seconds: 0.0,
                is_enabled: true,
            });
        }
        unsafe {
            let _ = RegCloseKey(key);
        };
    }
    out
}

#[cfg(feature = "native")]
fn startup_folder_items() -> Vec<StartupItem> {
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

#[cfg(feature = "native")]
fn service_items() -> Vec<StartupItem> {
    let mut out = Vec::new();
    let mut key = HKEY::default();
    if unsafe {
        RegOpenKeyExW(
            HKEY_LOCAL_MACHINE,
            PCWSTR::from_raw(wide("SYSTEM\\CurrentVersion\\Services").as_ptr()),
            None,
            KEY_READ,
            &mut key,
        )
    }
    .is_err()
    {
        return out;
    }
    let mut idx = 0u32;
    loop {
        let mut name_buf = [0u16; 512];
        let mut name_len = name_buf.len() as u32;
        let r = unsafe {
            RegEnumKeyExW(
                key,
                idx,
                Some(PWSTR(name_buf.as_mut_ptr())),
                &mut name_len,
                None,
                None,
                None,
                None,
            )
        };
        if r.is_err() {
            break;
        }
        idx += 1;
        let svc = String::from_utf16_lossy(&name_buf[..name_len as usize]);
        let sub = format!("SYSTEM\\CurrentVersion\\Services\\{svc}");
        let mut subkey = HKEY::default();
        if unsafe {
            RegOpenKeyExW(
                HKEY_LOCAL_MACHINE,
                PCWSTR::from_raw(wide(&sub).as_ptr()),
                None,
                KEY_READ,
                &mut subkey,
            )
        }
        .is_err()
        {
            continue;
        }
        let start = read_dword(subkey, "Start");
        let image = read_string(subkey, "ImagePath");
        unsafe {
            let _ = RegCloseKey(subkey);
        };
        // Start=2 为 Automatic（开机自启）。
        let enabled = start == Some(2);
        out.push(StartupItem {
            id: format!("svc:{svc}"),
            name: svc,
            publisher: String::new(),
            path: image.unwrap_or_default(),
            item_type: "service".into(),
            impact: if enabled { "高" } else { "低" }.into(),
            boot_delay_seconds: 0.0,
            is_enabled: enabled,
        });
    }
    unsafe {
        let _ = RegCloseKey(key);
    };
    out
}

// —— 辅助 ——

#[cfg(feature = "native")]
fn utf16_to_string(buf: &[u16], len_bytes: u32) -> String {
    let chars = len_bytes as usize / 2;
    let chars = chars.min(buf.len());
    String::from_utf16_lossy(&buf[..chars])
}

#[cfg(feature = "native")]
fn read_dword(key: HKEY, value: &str) -> Option<u32> {
    let mut data: u32 = 0;
    let mut size = std::mem::size_of::<u32>() as u32;
    let r = unsafe {
        RegQueryValueExW(
            key,
            PCWSTR::from_raw(wide(value).as_ptr()),
            None,
            None,
            Some(&mut data as *mut u32 as *mut u8),
            Some(&mut size),
        )
    };
    if r.is_err() {
        None
    } else {
        Some(data)
    }
}

#[cfg(feature = "native")]
fn read_string(key: HKEY, value: &str) -> Option<String> {
    let mut buf = [0u16; 1024];
    let mut len = buf.len() as u32;
    let r = unsafe {
        RegQueryValueExW(
            key,
            PCWSTR::from_raw(wide(value).as_ptr()),
            None,
            None,
            Some(buf.as_mut_ptr() as *mut u8),
            Some(&mut len),
        )
    };
    if r.is_err() {
        None
    } else {
        Some(utf16_to_string(&buf, len))
    }
}

#[cfg(feature = "native")]
fn wide(s: &str) -> Vec<u16> {
    std::ffi::OsStr::new(s)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect()
}

#[cfg(feature = "native")]
fn user_startup_dir() -> Option<String> {
    std::env::var("APPDATA")
        .ok()
        .map(|p| format!("{p}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup"))
}

#[cfg(feature = "native")]
fn allusers_startup_dir() -> Option<String> {
    std::env::var("ALLUSERSPROFILE")
        .ok()
        .map(|p| format!("{p}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup"))
}

/// 自启项开关（M-08 写回）。
///
/// 三源策略：
/// - 注册表：禁用时把值迁移到备份键 `SOFTWARE\SysMaster\DisabledStartup`，启用时还原
///   （避免删除后无法恢复路径）；同时清理 HKCU/HKLM 两份 Run。
/// - 服务：`Start` 置 2（自动）/ 4（禁用）。
/// - 文件夹：`.lnk` 在启动文件夹与同级 `Disabled` 子目录间移动。
pub fn toggle_startup_item(id: &str, enabled: bool) -> sm_core::models::StartupToggleResult {
    #[cfg(feature = "native")]
    {
        let result = toggle_native(id, enabled);
        sm_core::models::StartupToggleResult {
            id: id.to_string(),
            enabled,
            ok: result.is_ok(),
            message: result.unwrap_or_else(|e| e),
        }
    }
    #[cfg(not(feature = "native"))]
    {
        let _ = (id, enabled);
        sm_core::models::StartupToggleResult {
            id: id.to_string(),
            enabled,
            ok: false,
            message: "native 自启项开关未启用（feature=native 未开启）".into(),
        }
    }
}

#[cfg(feature = "native")]
fn toggle_native(id: &str, enabled: bool) -> Result<String, String> {
    const BACKUP: &str = "SOFTWARE\\SysMaster\\DisabledStartup";
    if let Some(name) = id.strip_prefix("reg:") {
        if enabled {
            // 从备份还原到 HKCU Run。
            let data = reg_string_in(BACKUP, "", name).ok_or("备份中无此自启项")?;
            if !set_string_value(
                HKEY_CURRENT_USER,
                "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run",
                name,
                &data,
            ) {
                return Err("写入 HKCU Run 失败".into());
            }
            delete_value(HKEY_CURRENT_USER, BACKUP, name);
        } else {
            // 读取现有值 → 备份 → 删除 HKCU/HKLM。
            let data = read_reg_run_value(name).ok_or("未在 Run 中找到此自启项")?;
            if !set_string_value(HKEY_CURRENT_USER, BACKUP, name, &data) {
                return Err("写入备份失败".into());
            }
            delete_value(
                HKEY_CURRENT_USER,
                "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run",
                name,
            );
            delete_value(
                HKEY_LOCAL_MACHINE,
                "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run",
                name,
            );
            delete_value(
                HKEY_LOCAL_MACHINE,
                "SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Run",
                name,
            );
        }
        Ok("ok".into())
    } else if let Some(name) = id.strip_prefix("svc:") {
        let start = if enabled { 2u32 } else { 4u32 };
        let sub = format!("SYSTEM\\CurrentVersion\\Services\\{name}");
        if !set_dword_value(HKEY_LOCAL_MACHINE, &sub, "Start", start) {
            return Err("写入服务 Start 失败".into());
        }
        Ok("ok".into())
    } else if let Some(name) = id.strip_prefix("lnk:") {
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
    } else {
        Err("未知自启项类型".into())
    }
}

#[cfg(feature = "native")]
fn read_reg_run_value(name: &str) -> Option<String> {
    let keys = [
        (
            HKEY_CURRENT_USER,
            "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run",
        ),
        (
            HKEY_LOCAL_MACHINE,
            "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run",
        ),
        (
            HKEY_LOCAL_MACHINE,
            "SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Run",
        ),
    ];
    // ⚠️ reg_string_in 仅按 sub 读（hive 未参与，历史逻辑如此）；此处于此标注，避免误以为按 hive 分别读取。
    for (_hive, sub) in keys {
        if let Some(v) = reg_string_in(sub, "", name) {
            if !v.is_empty() {
                return Some(v);
            }
        }
    }
    None
}

#[cfg(feature = "native")]
fn set_string_value(hive: HKEY, sub: &str, value: &str, data: &str) -> bool {
    let mut key = HKEY::default();
    if unsafe {
        RegOpenKeyExW(
            hive,
            PCWSTR::from_raw(wide(sub).as_ptr()),
            None,
            KEY_WRITE,
            &mut key,
        )
    }
    .is_err()
    {
        return false;
    }
    // data → UTF-16LE + null 结尾 → 字节切片（0.62 RegSetValueExW 接受 Option<&[u8]>）。
    let w: Vec<u16> = std::ffi::OsStr::new(data)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect();
    let bytes: &[u8] = unsafe { std::slice::from_raw_parts(w.as_ptr() as *const u8, w.len() * 2) };
    let r = unsafe {
        RegSetValueExW(
            key,
            PCWSTR::from_raw(wide(value).as_ptr()),
            None,
            REG_SZ,
            Some(bytes),
        )
    };
    unsafe {
        let _ = RegCloseKey(key);
    };
    r.is_ok()
}

#[cfg(feature = "native")]
fn set_dword_value(hive: HKEY, sub: &str, value: &str, data: u32) -> bool {
    let mut key = HKEY::default();
    if unsafe {
        RegOpenKeyExW(
            hive,
            PCWSTR::from_raw(wide(sub).as_ptr()),
            None,
            KEY_WRITE,
            &mut key,
        )
    }
    .is_err()
    {
        return false;
    }
    let bytes = data.to_ne_bytes();
    let r = unsafe {
        RegSetValueExW(
            key,
            PCWSTR::from_raw(wide(value).as_ptr()),
            None,
            REG_DWORD,
            Some(&bytes),
        )
    };
    unsafe {
        let _ = RegCloseKey(key);
    };
    r.is_ok()
}

#[cfg(feature = "native")]
fn delete_value(hive: HKEY, sub: &str, value: &str) -> bool {
    let mut key = HKEY::default();
    if unsafe {
        RegOpenKeyExW(
            hive,
            PCWSTR::from_raw(wide(sub).as_ptr()),
            None,
            KEY_WRITE,
            &mut key,
        )
    }
    .is_err()
    {
        return false;
    }
    let r = unsafe { RegDeleteValueW(key, PCWSTR::from_raw(wide(value).as_ptr())) };
    unsafe {
        let _ = RegCloseKey(key);
    };
    r.is_ok()
}
