//! crates/sm-sys/src/hardware/cores.rs v1.8.185
//!
//! CPU 核心数（物理/逻辑）与内存总量采集（从 `hardware.rs` 拆分，200 行门禁）。
//! 核心数：`GetSystemInfo` 取逻辑总数；`GetLogicalProcessorInformation` 逐核计数。

/// 返回 `(物理核心数, 逻辑核心数)`；采集失败时两者都回退逻辑总数（如实标注能力边界）。
#[cfg(feature = "native")]
pub(super) fn cpu_cores() -> (u32, u32) {
    use windows::Win32::System::SystemInformation::{
        GetLogicalProcessorInformation, GetSystemInfo, LOGICAL_PROCESSOR_RELATIONSHIP, SYSTEM_INFO,
        SYSTEM_LOGICAL_PROCESSOR_INFORMATION,
    };
    // 先看逻辑总数。
    let mut si = SYSTEM_INFO::default();
    unsafe { GetSystemInfo(&mut si) };
    let logical_total = si.dwNumberOfProcessors;

    // 逐核心：RelationProcessorCore 条目数 = 物理核；各条目掩码置位数 = 该核逻辑线程。
    let mut size = 0u32;
    unsafe {
        let _ = GetLogicalProcessorInformation(None, &mut size);
    }
    if size == 0 {
        return (logical_total, logical_total);
    }
    let count = size as usize / std::mem::size_of::<SYSTEM_LOGICAL_PROCESSOR_INFORMATION>();
    let mut buf: Vec<SYSTEM_LOGICAL_PROCESSOR_INFORMATION> =
        vec![SYSTEM_LOGICAL_PROCESSOR_INFORMATION::default(); count];
    if unsafe { GetLogicalProcessorInformation(Some(buf.as_mut_ptr()), &mut size).is_err() } {
        return (logical_total, logical_total);
    }
    let mut physical = 0u32;
    let mut logical = 0u32;
    for info in &buf {
        if info.Relationship == LOGICAL_PROCESSOR_RELATIONSHIP(0) {
            physical += 1;
            logical += info.ProcessorMask.count_ones();
        }
    }
    (
        if physical == 0 {
            logical_total
        } else {
            physical
        },
        if logical == 0 { logical_total } else { logical },
    )
}

/// 物理内存总量（GB）；`GlobalMemoryStatusEx` 失败时如实返回 0.0。
#[cfg(feature = "native")]
pub(super) fn ram_total_gb() -> f64 {
    use windows::Win32::System::SystemInformation::{GlobalMemoryStatusEx, MEMORYSTATUSEX};
    let mut mem = MEMORYSTATUSEX::default();
    mem.dwLength = std::mem::size_of::<MEMORYSTATUSEX>() as u32;
    if unsafe { GlobalMemoryStatusEx(&mut mem).is_err() } {
        return 0.0;
    }
    mem.ullTotalPhys as f64 / (1024.0 * 1024.0 * 1024.0)
}
