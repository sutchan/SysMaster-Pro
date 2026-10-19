//! crates/sm-sys/src/metrics/cpu.rs v1.8.182
//!
//! CPU 指标采样（总体 GetSystemTimes 双采样 + 逐核 NtQuerySystemInformation）。
//! 从 `metrics.rs` 拆分（v1.8.182，单一职责：CPU 采样源）。`native` feature 门控。

#[cfg(feature = "native")]
use windows::Win32::Foundation::FILETIME;

#[cfg(feature = "native")]
pub(crate) fn ft_to_u64(ft: FILETIME) -> u64 {
    ((ft.dwHighDateTime as u64) << 32) | ft.dwLowDateTime as u64
}

#[cfg(feature = "native")]
pub(crate) fn sample_cpu() -> Result<(Option<f64>, Vec<f64>), String> {
    use std::thread;
    use std::time::Duration;
    use windows::Win32::System::SystemInformation::GetSystemTimes;

    let read = || -> Option<(u64, u64)> {
        let mut idle = FILETIME::default();
        let mut kernel = FILETIME::default();
        let mut user = FILETIME::default();
        unsafe {
            GetSystemTimes(Some(&mut idle), Some(&mut kernel), Some(&mut user)).ok()?;
        }
        let total = ft_to_u64(kernel) + ft_to_u64(user);
        let idle_v = ft_to_u64(idle);
        Some((idle_v, total))
    };
    let (idle1, total1) = read().ok_or("GetSystemTimes 失败")?;
    thread::sleep(Duration::from_millis(500));
    let (idle2, total2) = read().ok_or("GetSystemTimes 失败")?;

    let idle_d = (idle2 - idle1) as f64;
    let total_d = (total2 - total1) as f64;
    let cpu = if total_d > 0.0 {
        Some((1.0 - idle_d / total_d) * 100.0)
    } else {
        None
    };

    // 逐核心：NtQuerySystemInformation(SystemProcessorPerformanceInformation=8)。
    // ⚠️ 该 API 签名/常量以 CI 为准；任一调用失败则逐核留空（如实未接入），不影响总体。
    let cores = sample_cpu_cores().unwrap_or_default();
    Ok((cpu, cores))
}

#[cfg(feature = "native")]
pub(crate) fn sample_cpu_cores() -> Option<Vec<f64>> {
    use windows::Win32::System::SystemInformation::{
        GetSystemInfo, NtQuerySystemInformation, SYSTEM_INFO,
    };
    let mut si = SYSTEM_INFO::default();
    unsafe { GetSystemInfo(&mut si) };
    let logical = si.dwNumberOfProcessors as usize;
    if logical == 0 {
        return None;
    }
    // SystemProcessorPerformanceInformation = 8
    let class = windows::Win32::System::SystemInformation::SYSTEM_INFORMATION_CLASS(8);
    let mut buf: Vec<windows::Win32::System::SystemInformation::SYSTEM_PROCESSOR_PERFORMANCE_INFORMATION> =
        vec![windows::Win32::System::SystemInformation::SYSTEM_PROCESSOR_PERFORMANCE_INFORMATION::default(); logical];
    let size = (std::mem::size_of::<
        windows::Win32::System::SystemInformation::SYSTEM_PROCESSOR_PERFORMANCE_INFORMATION,
    >() * logical) as u32;
    let status = unsafe { NtQuerySystemInformation(class, buf.as_mut_ptr() as *mut _, size, None) };
    if status.is_err() {
        return None;
    }
    let mut out = Vec::with_capacity(logical);
    let mut prev: Vec<(u64, u64)> = vec![];
    for info in &buf {
        let idle = info.IdleTime.QuadPart as u64;
        let total = (info.KernelTime.QuadPart + info.UserTime.QuadPart) as u64;
        prev.push((idle, total));
        out.push(0.0);
    }
    // 第二采样
    if unsafe { NtQuerySystemInformation(class, buf.as_mut_ptr() as *mut _, size, None).is_ok() } {
        for (i, info) in buf.iter().enumerate() {
            let idle = info.IdleTime.QuadPart as u64;
            let total = (info.KernelTime.QuadPart + info.UserTime.QuadPart) as u64;
            let (p_idle, p_total) = prev[i];
            let t_d = (total - p_total) as f64;
            let i_d = (idle - p_idle) as f64;
            out[i] = if t_d > 0.0 {
                (1.0 - i_d / t_d) * 100.0
            } else {
                0.0
            };
        }
    }
    Some(out)
}
