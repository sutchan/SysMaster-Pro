//! crates/sm-sys/src/hardware/registry.rs v1.8.186
//!
//! 硬件采集的注册表读取辅助（从 `hardware.rs` 拆分，200 行门禁）。
//!
//! ⚠️ v1.8.186（第 28 轮审查 C-4）：`reg_string_in` 原有 `pub(crate)` 可见性，
//! 供 `startup` 模块读取 Run 键备份复用。但该读取**恒定读 HKLM**、不含 hive 参数，
//! 正是 C-4 数据丢失的成因之一；startup 侧已改为自带 hive 维度的
//! `read_run_value_with_hive`（见 `startup/registry.rs`），故此处降回模块私有，
//! 避免「无 hive 参数的读法」再次被跨模块复用。

#[cfg(all(test, feature = "native"))]
mod tests;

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
pub(super) fn reg_string_in(sub: &str, subsub: &str, value: &str) -> Option<String> {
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
    // RegQueryValueExW 的 lpcbData 以**字节**计；buf 是 u16 数组，须乘 2。
    let mut len = (buf.len() * 2) as u32;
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
    Some(
        String::from_utf16_lossy(&buf[..chars])
            .trim_end_matches('\0')
            .to_string(),
    )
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
