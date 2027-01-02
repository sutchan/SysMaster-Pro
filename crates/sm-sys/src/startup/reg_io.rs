//! crates/sm-sys/src/startup/reg_io.rs v1.8.187
//!
//! 注册表**读写原语**（字符串/ DWORD 写入、值删除）。从 `registry_write.rs`
//! 抽出（v1.8.186，200 行门禁）：本模块只做「打开键 → 写/删 → 关键」，
//! 不含任何自启项业务语义（备份键、来源 hive、开关策略均在上层）。
//!
//! ⚠️ v1.8.186（第 28 轮审查 C-4）修正 [`delete_value`] 的返回值语义：
//! 旧实现把「键打开失败」一律当失败，而调用方（禁用流程）据此判定
//! 「删除失败 ⇒ 回滚备份」⇒「Run 键本就不存在」这一正常情形会连带把刚写入的
//! 备份也删掉，**禁用静默失效**。现以「键/值不存在」视作已删除（幂等）。

use super::wide;
use std::os::windows::ffi::OsStrExt;
use windows::core::PCWSTR;
use windows::Win32::Foundation::{ERROR_FILE_NOT_FOUND, ERROR_PATH_NOT_FOUND};
use windows::Win32::System::Registry::{
    RegCloseKey, RegDeleteValueW, RegOpenKeyExW, RegSetValueExW, HKEY, KEY_WRITE, REG_DWORD, REG_SZ,
};

#[cfg(test)]
mod tests;

/// 写字符串值（REG_SZ）。
pub(super) fn set_string_value(hive: HKEY, sub: &str, value: &str, data: &str) -> bool {
    let mut key = HKEY::default();
    if open_key(hive, sub, &mut key).is_err() {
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
    if open_key(hive, sub, &mut key).is_err() {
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

/// 删除注册表值（**幂等**：键或值不存在视为已删除）。
pub(super) fn delete_value(hive: HKEY, sub: &str, value: &str) -> bool {
    let mut key = HKEY::default();
    if open_key(hive, sub, &mut key).is_err() {
        // 键不存在 ⇒ 目标值自然也不存在 ⇒ 视为已删除。
        return true;
    }
    let r = unsafe { RegDeleteValueW(key, PCWSTR::from_raw(wide(value).as_ptr())) };
    unsafe {
        let _ = RegCloseKey(key);
    };
    r.is_ok() || r == ERROR_FILE_NOT_FOUND || r == ERROR_PATH_NOT_FOUND
}

/// 以 `KEY_WRITE` 打开子键。
fn open_key(hive: HKEY, sub: &str, out: &mut HKEY) -> Result<(), ()> {
    // RegOpenKeyExW 返回 WIN32_ERROR（非 Result）；与同文件其他原语一致用 is_ok() 判定，
    // 不可对 WIN32_ERROR 调 Result 的 map_err（此前宿主 feature 构建报 E0599）。
    let r = unsafe {
        RegOpenKeyExW(
            hive,
            PCWSTR::from_raw(wide(sub).as_ptr()),
            None,
            KEY_WRITE,
            out,
        )
    };
    if r.is_ok() {
        Ok(())
    } else {
        Err(())
    }
}
