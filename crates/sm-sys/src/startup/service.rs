//! crates/sm-sys/src/startup/service.rs v1.8.185
//!
//! 自启项 · 系统服务源（从 `startup.rs` 拆分，200 行门禁）：
//! 枚举 `SYSTEM\CurrentVersion\Services` 子键，`Start=2`（Automatic）记为开机自启；
//! `svc:` 开关写回 `Start`（2=自动 / 4=禁用）。

use sm_core::models::StartupItem;

use super::reg_io::set_dword_value;
use super::registry::{read_dword, read_string};
use super::wide;
use windows::core::{PCWSTR, PWSTR};
use windows::Win32::System::Registry::{
    RegCloseKey, RegEnumKeyExW, RegOpenKeyExW, HKEY, HKEY_LOCAL_MACHINE, KEY_READ,
};

/// 枚举系统服务（Start=2 记为启用的开机自启项）。
pub(super) fn service_items() -> Vec<StartupItem> {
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

/// `svc:` 开关：写服务 `Start`（2=自动 / 4=禁用）。
pub(super) fn toggle_service_item(name: &str, enabled: bool) -> Result<String, String> {
    let start = if enabled { 2u32 } else { 4u32 };
    let sub = format!("SYSTEM\\CurrentVersion\\Services\\{name}");
    if !set_dword_value(HKEY_LOCAL_MACHINE, &sub, "Start", start) {
        return Err("写入服务 Start 失败".into());
    }
    Ok("ok".into())
}

#[cfg(all(test, feature = "native"))]
mod tests;
