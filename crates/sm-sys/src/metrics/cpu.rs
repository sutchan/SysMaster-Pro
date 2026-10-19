//! crates/sm-sys/src/metrics/cpu.rs v1.8.182
//!
//! CPU 指标采样（总体 GetSystemTimes 双采样）。从 `metrics.rs` 拆分（v1.8.182）。
//! `native` feature 门控。
//!
//! v1.8.182 修正 windows-rs 0.62 API：`GetSystemTimes` 位于 `Win32::System::Threading`
//! （原代码写作 `SystemInformation`，该 native 代码此前从未编译，路径有误）。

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
    use windows::Win32::System::Threading::GetSystemTimes;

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

    // 逐核心负载：见 sample_cpu_cores（当前如实未接入）。
    let cores = sample_cpu_cores().unwrap_or_default();
    Ok((cpu, cores))
}

/// 逐核心 CPU 负载。
///
/// 原计划经 `NtQuerySystemInformation(SystemProcessorPerformanceInformation)` 实现，但该接口
/// 位于 **WDK 命名空间**、属未文档化 API，且这段 native 代码从未编译验证过。现**如实降级为
/// 「未接入」**：返回 `None`（调用方 `unwrap_or_default` → 逐核留空），**不以虚假数据兜底**
/// （符合红线：缺测 None）。总体 CPU 占用不受影响；待有稳定原生来源再实现。
#[cfg(feature = "native")]
pub(crate) fn sample_cpu_cores() -> Option<Vec<f64>> {
    None
}
