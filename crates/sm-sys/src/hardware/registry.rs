//! crates/sm-sys/src/hardware/registry.rs v1.8.185
//!
//! 硬件采集的注册表读取辅助（从 `hardware.rs` 拆分，200 行门禁）。
//! `reg_string_in` 为 `pub(crate)`：`startup` 模块的 Run 键备份读取复用同一入口。

/// 字符串 → UTF-16LE + null 结尾（windows-rs 宽字符 API 入参）。
#[cfg(feature = "native")]
fn wide(s: &str) -> Vec<u16> {
    use std::os::windows::ffi::OsStrExt;
    std::ffi::OsStr::new(s)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect()
}

/// 读 HKLM 默认子键下的字符串值。
#[cfg(feature = "native")]
pub(super) fn reg_string(sub: &str, value: &str) -> Option<String> {
    reg_string_in(sub, "", value)
}

/// 读 HKLM `sub\subsub` 下的字符串值（subsub 为空时即 sub 本身）。
#[cfg(feature = "native")]
pub(crate) fn reg_string_in(sub: &str, subsub: &str, value: &str) -> Option<String> {
    use windows::core::PCWSTR;
    use windows::Win32::System::Registry::{
        RegCloseKey, RegOpenKeyExW, RegQueryValueExW, HKEY_LOCAL_MACHINE, KEY_READ,
    };

    let full = if subsub.is_empty() {
        sub.to_string()
    } else {
        format!("{sub}\\{subsub}")
    };
    let mut key = windows::Win32::System::Registry::HKEY::default();
    if unsafe {
        RegOpenKeyExW(
            HKEY_LOCAL_MACHINE,
            PCWSTR::from_raw(wide(&full).as_ptr()),
            None,
            KEY_READ,
            &mut key,
        )
    }
    .0 != 0
    {
        return None;
    }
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
    unsafe {
        let _ = RegCloseKey(key);
    };
    if r.0 != 0 {
        return None;
    }
    let chars = (len as usize / 2).min(buf.len());
    Some(String::from_utf16_lossy(&buf[..chars]))
}

/// 枚举 HKLM 子键名（如显示适配器类下的 0000/0001）。
#[cfg(feature = "native")]
pub(super) fn subkey_names(sub: &str) -> Option<Vec<String>> {
    use windows::core::PCWSTR;
    use windows::core::PWSTR;
    use windows::Win32::System::Registry::{
        RegCloseKey, RegEnumKeyExW, RegOpenKeyExW, HKEY_LOCAL_MACHINE, KEY_READ,
    };

    let mut key = windows::Win32::System::Registry::HKEY::default();
    if unsafe {
        RegOpenKeyExW(
            HKEY_LOCAL_MACHINE,
            PCWSTR::from_raw(wide(sub).as_ptr()),
            None,
            KEY_READ,
            &mut key,
        )
    }
    .0 != 0
    {
        return None;
    }
    let mut out = Vec::new();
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
        if r.0 != 0 {
            break;
        }
        idx += 1;
        out.push(String::from_utf16_lossy(&name_buf[..name_len as usize]));
    }
    unsafe {
        let _ = RegCloseKey(key);
    };
    Some(out)
}
