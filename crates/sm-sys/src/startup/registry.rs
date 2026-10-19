//! crates/sm-sys/src/startup/registry.rs v1.8.185
//!
//! 自启项 · 注册表 Run 键源（从 `startup.rs` 拆分，200 行门禁）：
//! HKCU/HKLM（含 Wow6432Node）Run 值枚举、字符串/DWORD 读写、`reg:` 开关
//! （禁用=迁移到备份键 `SOFTWARE\SysMaster\DisabledStartup`，启用=还原）。

use sm_core::models::StartupItem;

use super::{utf16_to_string, wide};
use crate::hardware::reg_string_in;
use std::os::windows::ffi::OsStrExt;
use windows::core::{PCWSTR, PWSTR};
use windows::Win32::System::Registry::{
    RegCloseKey, RegDeleteValueW, RegEnumValueW, RegOpenKeyExW, RegQueryValueExW, RegSetValueExW,
    HKEY, HKEY_CURRENT_USER, HKEY_LOCAL_MACHINE, KEY_READ, KEY_WRITE, REG_DWORD, REG_SZ,
    REG_VALUE_TYPE,
};

/// 枚举三处 Run 键的字符串值自启项。
pub(super) fn registry_run_items() -> Vec<StartupItem> {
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

/// 读 DWORD 值（如服务 `Start`）。
pub(super) fn read_dword(key: HKEY, value: &str) -> Option<u32> {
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

/// 读字符串值（如服务 `ImagePath`）。
pub(super) fn read_string(key: HKEY, value: &str) -> Option<String> {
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

/// `reg:` 开关：启用=从备份键还原到 HKCU Run；禁用=备份后清三处 Run。
pub(super) fn toggle_registry_run(name: &str, enabled: bool) -> Result<String, String> {
    const BACKUP: &str = "SOFTWARE\\SysMaster\\DisabledStartup";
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
}

/// 依次读三处 Run 键取首个非空值。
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

/// 写字符串值（REG_SZ）。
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

/// 写 DWORD 值（如服务 `Start`）。
pub(super) fn set_dword_value(hive: HKEY, sub: &str, value: &str, data: u32) -> bool {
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

/// 删除注册表值。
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
