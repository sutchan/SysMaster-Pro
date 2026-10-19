//! crates/sm-sys/src/metrics/disk.rs v1.8.182
//!
//! 磁盘容量采样（GetDiskFreeSpaceExW，默认 C:\）。从 `metrics.rs` 拆分（v1.8.182）。`native` 门控。

#[cfg(feature = "native")]
pub(crate) fn sample_disk(root: &str) -> (Option<f64>, Option<f64>) {
    use std::os::windows::ffi::OsStrExt;
    // v1.8.182：GetDiskFreeSpaceExW 在 0.62 位于 Storage::FileSystem（非 System::IO）。
    use windows::Win32::Storage::FileSystem::GetDiskFreeSpaceExW;

    let mut free = 0u64;
    let mut total = 0u64;
    let w: Vec<u16> = std::ffi::OsStr::new(root)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect();
    let path = windows::core::PCWSTR::from_raw(w.as_ptr());
    // v1.8.182：0.62 首参为 P0=PCWSTR（直接传 path，非 Some(path)）；返回 Result<()>。
    let r = unsafe { GetDiskFreeSpaceExW(path, Some(&mut free), Some(&mut total), None) };
    if r.is_err() {
        return (None, None);
    }
    let total_gb = total as f64 / (1024.0 * 1024.0 * 1024.0);
    let free_gb = free as f64 / (1024.0 * 1024.0 * 1024.0);
    (Some(total_gb - free_gb), Some(total_gb))
}
