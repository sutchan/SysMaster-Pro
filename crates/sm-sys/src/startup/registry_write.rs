//! crates/sm-sys/src/startup/registry_write.rs v1.8.185
//!
//! 自启项 · 注册表 Run 键**写侧**（从 `startup/registry.rs` 二拆，200 行门禁）：
//! `reg:` 开关（禁用=迁移到备份键 `SOFTWARE\SysMaster\DisabledStartup`，启用=还原）
//! 与字符串/DWORD 读写原语。读侧见 `registry.rs`。

use super::registry::read_reg_run_value;
use super::wide;
use crate::hardware::reg_string_in;
use std::os::windows::ffi::OsStrExt;
use windows::core::PCWSTR;
use windows::Win32::System::Registry::{
    RegCloseKey, RegDeleteValueW, RegOpenKeyExW, RegSetValueExW, HKEY, HKEY_CURRENT_USER,
    HKEY_LOCAL_MACHINE, KEY_WRITE, REG_DWORD, REG_SZ,
};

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
