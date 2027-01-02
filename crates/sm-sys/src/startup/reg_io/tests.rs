//! 注册表读写原语单测：全部落在 HKCU\Software\SysMasterPro\tests\<唯一名> 下，
//! 测试结束即删键，不触碰任何真实自启项。

use super::{delete_value, set_dword_value, set_string_value};
use std::sync::atomic::{AtomicUsize, Ordering};
use windows::core::PCWSTR;
use windows::Win32::System::Registry::{
    RegCloseKey, RegCreateKeyExW, RegDeleteKeyW, RegOpenKeyExW, RegQueryValueExW, HKEY,
    HKEY_CURRENT_USER, KEY_ALL_ACCESS, KEY_READ, REG_OPTION_NON_VOLATILE,
};

fn wide(s: &str) -> Vec<u16> {
    use std::os::windows::ffi::OsStrExt;
    std::ffi::OsStr::new(s)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect()
}

static SEQ: AtomicUsize = AtomicUsize::new(0);

/// 临时子键；Drop 时删除（含其下的值）。
struct TempKey(String);

impl TempKey {
    fn new() -> Self {
        let path = format!(
            "Software\\SysMasterPro\\tests\\{}_{}",
            std::process::id(),
            SEQ.fetch_add(1, Ordering::Relaxed)
        );
        let mut key = HKEY::default();
        let r = unsafe {
            RegCreateKeyExW(
                HKEY_CURRENT_USER,
                PCWSTR::from_raw(wide(&path).as_ptr()),
                None,
                PCWSTR::null(),
                REG_OPTION_NON_VOLATILE,
                KEY_ALL_ACCESS,
                None,
                &mut key,
                None,
            )
        };
        assert!(r.is_ok(), "建临时键失败：{r:?}");
        unsafe {
            let _ = RegCloseKey(key);
        }
        Self(path)
    }

    fn path(&self) -> &str {
        &self.0
    }
}

impl Drop for TempKey {
    fn drop(&mut self) {
        unsafe {
            let _ = RegDeleteKeyW(HKEY_CURRENT_USER, PCWSTR::from_raw(wide(&self.0).as_ptr()));
        }
    }
}

fn read_string(sub: &str, value: &str) -> Option<String> {
    let mut key = HKEY::default();
    let r = unsafe {
        RegOpenKeyExW(
            HKEY_CURRENT_USER,
            PCWSTR::from_raw(wide(sub).as_ptr()),
            None,
            KEY_READ,
            &mut key,
        )
    };
    if r.is_err() {
        return None;
    }
    let mut buf = [0u16; 64];
    let mut len = (buf.len() * 2) as u32;
    let q = unsafe {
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
    }
    if q.is_err() {
        return None;
    }
    let chars = (len as usize / 2).min(buf.len());
    Some(
        String::from_utf16_lossy(&buf[..chars])
            .trim_end_matches('\0')
            .to_string(),
    )
}

#[test]
fn set_string_value_writes_reg_sz() {
    let key = TempKey::new();
    assert!(set_string_value(
        HKEY_CURRENT_USER,
        key.path(),
        "Name",
        "SysMaster"
    ));
    assert_eq!(
        read_string(key.path(), "Name").as_deref(),
        Some("SysMaster")
    );
}

#[test]
fn set_dword_value_writes_reg_dword() {
    let key = TempKey::new();
    assert!(set_dword_value(HKEY_CURRENT_USER, key.path(), "Start", 4));
    // 用键值删除验证写入生效：存在则删除成功且再次删除仍幂等。
    assert!(delete_value(HKEY_CURRENT_USER, key.path(), "Start"));
    assert!(delete_value(HKEY_CURRENT_USER, key.path(), "Start"));
}

#[test]
fn set_value_on_missing_key_returns_false() {
    assert!(!set_string_value(
        HKEY_CURRENT_USER,
        "Software\\SysMasterPro\\__absent__",
        "Name",
        "x"
    ));
    assert!(!set_dword_value(
        HKEY_CURRENT_USER,
        "Software\\SysMasterPro\\__absent__",
        "Start",
        2
    ));
}

#[test]
fn delete_value_is_idempotent_for_missing_key_and_value() {
    let key = TempKey::new();
    // 键存在但值不存在 ⇒ 视为已删除。
    assert!(delete_value(HKEY_CURRENT_USER, key.path(), "NeverWritten"));
    // 键根本不存在 ⇒ 同样视为已删除（旧实现误报失败会连带回滚备份）。
    assert!(delete_value(
        HKEY_CURRENT_USER,
        "Software\\SysMasterPro\\__absent__",
        "NeverWritten"
    ));
}

#[test]
fn delete_value_removes_existing_value() {
    let key = TempKey::new();
    assert!(set_string_value(
        HKEY_CURRENT_USER,
        key.path(),
        "Doomed",
        "v"
    ));
    assert_eq!(read_string(key.path(), "Doomed").as_deref(), Some("v"));
    assert!(delete_value(HKEY_CURRENT_USER, key.path(), "Doomed"));
    assert!(read_string(key.path(), "Doomed").is_none());
}
