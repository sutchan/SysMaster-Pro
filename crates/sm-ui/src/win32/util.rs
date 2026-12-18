//! crates/sm-ui/src/win32/util.rs — Win32 句柄与字符串转换辅助（PR-02）

use std::ffi::c_void;

use windows::Win32::Foundation::HWND;

/// `u64` 原始句柄 → `HWND`（iced `raw_id` 返回的窗口句柄数值）。
pub(super) fn hwnd_from_raw(raw: u64) -> HWND {
    HWND(raw as usize as *mut c_void)
}

/// UTF-16 宽字符串（以 NUL 结尾），供 Win32 `...W` API 使用。
pub(super) fn wide_string(text: &str) -> Vec<u16> {
    text.encode_utf16().chain(std::iter::once(0)).collect()
}

/// 浮点像素坐标 → `i32`（先四舍五入再饱和钳制，避免溢出）。
pub(super) fn clamp_i32(value: f64) -> i32 {
    value.round().clamp(i32::MIN as f64, i32::MAX as f64) as i32
}
