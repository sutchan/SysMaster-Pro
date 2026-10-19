//! crates/sm-sys/src/startup/registry.rs v1.8.185
//!
//! 自启项 · 注册表 Run 键**读侧**（从 `startup/registry.rs` 二拆，200 行门禁）：
//! HKCU/HKLM（含 Wow6432Node）Run 值枚举、字符串/DWORD 读取。
//! 写侧（`reg:` 开关与值写回）见 `registry_write.rs`。

use sm_core::models::StartupItem;

use super::{utf16_to_string, wide};
use windows::core::{PCWSTR, PWSTR};
use windows::Win32::System::Registry::{
    RegCloseKey, RegEnumValueW, RegOpenKeyExW, RegQueryValueExW, HKEY, HKEY_CURRENT_USER,
    HKEY_LOCAL_MACHINE, KEY_READ, REG_SZ, REG_VALUE_TYPE,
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

/// 依次读三处 Run 键取首个非空值。
pub(super) fn read_reg_run_value(name: &str) -> Option<String> {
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
        if let Some(v) = crate::hardware::reg_string_in(sub, "", name) {
            if !v.is_empty() {
                return Some(v);
            }
        }
    }
    None
}
