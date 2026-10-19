//! crates/sm-sys/src/metrics/memory.rs v1.8.182
//!
//! 内存指标采样（GlobalMemoryStatusEx）。从 `metrics.rs` 拆分（v1.8.182）。`native` 门控。

#[cfg(feature = "native")]
pub(crate) fn sample_memory() -> (Option<f64>, Option<f64>) {
    // v1.8.182：GlobalMemoryStatusEx/MEMORYSTATUSEX 在 0.62 位于 SystemInformation（非 Memory）。
    use windows::Win32::System::SystemInformation::{GlobalMemoryStatusEx, MEMORYSTATUSEX};

    let mut mem = MEMORYSTATUSEX::default();
    mem.dwLength = std::mem::size_of::<MEMORYSTATUSEX>() as u32;
    if unsafe { GlobalMemoryStatusEx(&mut mem).is_err() } {
        return (None, None);
    }
    let total = mem.ullTotalPhys as f64 / (1024.0 * 1024.0 * 1024.0);
    let avail = mem.ullAvailPhys as f64 / (1024.0 * 1024.0 * 1024.0);
    let used = total - avail;
    (Some(used), Some(total))
}
