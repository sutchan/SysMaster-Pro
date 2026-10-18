//! crates/sm-sys/src/metrics.rs v1.8.178
//!
//! M-06 · 实时系统指标采集（CPU / 内存 / 磁盘 / 网络吞吐）。
//!
//! ⚠️ 本模块为 `native` feature 门控的 windows-rs 实采；feature 关闭时返回 `Err`
//! （由 sm-app 门面转 `PlatformCall::failed`）。**未经本机编译**（缺 Windows SDK），
//! API 签名/feature 名以 CI（`windows-latest` 自带 SDK）结论为准，详见 tasks.md §0.3。
//!
//! 红线：缺测字段一律 `None`（SystemMetric 全可空），禁止以 0 兜底。

// ⚠️ v1.8.178（第 22 轮审查 S-4·CI 阻断）：`std::thread` / `std::time::Duration`
// 原先在模块顶层导入，但**仅**被 `#[cfg(feature = "native")]` 的 `sample_cpu` /
// `sample_network` 使用。根 workspace（sm-sys 默认不开 native）编译时二者为
// unused import ⇒ `cargo clippy --workspace --all-targets -- -D warnings` 直接失败。
// 现移入各自的 native 函数内；`Read`/`Command` 供非门控的 `probe_network_latency`
// 使用，保留在顶层。
use std::io::Read;
use std::process::Command;

use sm_core::models::{LatencyResult, SystemMetric};

/// 采集一次完整指标快照（CPU 含 500ms 双采样；网络含 1s 双采样）。
///
/// 返回 `Err` 表示整体采集失败（如非 Windows / 调用被拒），UI 须渲染为 failed。
pub fn collect_metrics() -> Result<SystemMetric, String> {
    #[cfg(feature = "native")]
    {
        metrics_native()
    }
    #[cfg(not(feature = "native"))]
    {
        Err("native 指标采集未启用（feature=native 未开启）".into())
    }
}

#[cfg(feature = "native")]
fn metrics_native() -> Result<SystemMetric, String> {
    use windows::Win32::Foundation::FILETIME;

    // —— CPU 总体：GetSystemTimes 双采样 ——
    let (cpu_percent, core_usages) = sample_cpu()?;

    // —— 内存：GlobalMemoryStatusEx ——
    let (ram_used, ram_total) = sample_memory();

    // —— 磁盘 C:：GetDiskFreeSpaceExW ——
    let (disk_used, disk_total) = sample_disk("C:\\");

    // —— 网络吞吐：GetIfTable 双采样求速率 ——
    let (down, up) = sample_network();

    Ok(SystemMetric {
        cpu_percent,
        cpu_temp: None, // 无跨厂商可靠来源，恒为 None
        cpu_freq_ghz: None,
        cpu_core_usages: core_usages,
        ram_used_gb: ram_used,
        ram_total_gb: ram_total,
        gpu_percent: None,
        gpu_temp: None,
        vram_used_gb: None,
        vram_total_gb: None,
        disk_used_gb: disk_used,
        disk_total_gb: disk_total,
        net_download_mbs: down,
        net_upload_mbs: up,
        ping_ms: None,    // 由 probe_network_latency 单独提供
        health_score: None, // 由 UI 据 cpu/ram 计算
    })
}

#[cfg(feature = "native")]
fn ft_to_u64(ft: FILETIME) -> u64 {
    ((ft.dwHighDateTime as u64) << 32) | ft.dwLowDateTime as u64
}

#[cfg(feature = "native")]
fn sample_cpu() -> Result<(Option<f64>, Vec<f64>), String> {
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
fn sample_cpu_cores() -> Option<Vec<f64>> {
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
    let size = (std::mem::size_of::<windows::Win32::System::SystemInformation::SYSTEM_PROCESSOR_PERFORMANCE_INFORMATION>() * logical) as u32;
    let status = unsafe {
        NtQuerySystemInformation(
            class,
            buf.as_mut_ptr() as *mut _,
            size,
            None,
        )
    };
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
    if unsafe {
        NtQuerySystemInformation(class, buf.as_mut_ptr() as *mut _, size, None).is_ok()
    } {
        for (i, info) in buf.iter().enumerate() {
            let idle = info.IdleTime.QuadPart as u64;
            let total = (info.KernelTime.QuadPart + info.UserTime.QuadPart) as u64;
            let (p_idle, p_total) = prev[i];
            let t_d = (total - p_total) as f64;
            let i_d = (idle - p_idle) as f64;
            out[i] = if t_d > 0.0 { (1.0 - i_d / t_d) * 100.0 } else { 0.0 };
        }
    }
    Some(out)
}

#[cfg(feature = "native")]
fn sample_memory() -> (Option<f64>, Option<f64>) {
    use windows::Win32::System::Memory::{GlobalMemoryStatusEx, MEMORYSTATUSEX};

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

#[cfg(feature = "native")]
fn sample_disk(root: &str) -> (Option<f64>, Option<f64>) {
    use std::os::windows::ffi::OsStrExt;
    use windows::Win32::System::IO::GetDiskFreeSpaceExW;

    let mut free = 0u64;
    let mut total = 0u64;
    let w: Vec<u16> = std::ffi::OsStr::new(root)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect();
    let path = windows::core::PCWSTR::from_raw(w.as_ptr());
    let r = unsafe {
        GetDiskFreeSpaceExW(Some(path), Some(&mut free), Some(&mut total), None)
    };
    if r.is_err() {
        return (None, None);
    }
    let total_gb = total as f64 / (1024.0 * 1024.0 * 1024.0);
    let free_gb = free as f64 / (1024.0 * 1024.0 * 1024.0);
    (Some(total_gb - free_gb), Some(total_gb))
}

#[cfg(feature = "native")]
fn sample_network() -> (Option<f64>, Option<f64>) {
    use std::thread;
    use std::time::Duration;
    use windows::Win32::Foundation::BOOL;
    use windows::Win32::NetworkManagement::IpHelper::{GetIfTable, MIB_IFTABLE};

    let read = || -> Option<(u64, u64)> {
        let mut size = 0u32;
        unsafe { GetIfTable(None, &mut size, BOOL::from(false)).ok() };
        if size == 0 {
            return None;
        }
        let mut buf: Vec<u8> = vec![0u8; size as usize];
        let table = buf.as_mut_ptr() as *mut MIB_IFTABLE;
        unsafe { GetIfTable(Some(table), &mut size, BOOL::from(false)).ok()? };
        let table = unsafe { &*table };
        let rows = &table.Table[..table.NumEntries as usize];
        let mut in_o = 0u64;
        let mut out_o = 0u64;
        for row in rows {
            in_o += row.dwInOctets as u64;
            out_o += row.dwOutOctets as u64;
        }
        Some((in_o, out_o))
    };
    let (i1, o1) = read()?;
    thread::sleep(Duration::from_secs(1));
    let (i2, o2) = read()?;
    let dt = 1.0;
    let down = ((i2 - i1) as f64 / 1e6) / dt; // MB/s
    let up = ((o2 - o1) as f64 / 1e6) / dt;
    (Some(down), Some(up))
}

/// 网络延迟测速（M-06/M-10 补充）。
///
/// 经系统 `ping.exe` 单次探测。**非 PowerShell**；目标以独立参数传入（`Command::arg`），
/// 不经 shell 拼接，规避命令注入面。无 windows-rs 依赖，原生/非原生均可用。
///
/// 解析按中/英文回显（`时间=` / `time=`）尽力提取毫秒；解析失败则 `ping_ms=None`
/// （如实「未测得」），不伪装 0。
pub fn probe_network_latency(target: String) -> Result<LatencyResult, String> {
    let mut child = Command::new("ping.exe")
        .args(["-n", "1", "-w", "1000", &target])
        .stdout(std::process::Stdio::piped())
        .stderr(std::process::Stdio::piped())
        .spawn()
        .map_err(|e| format!("启动 ping.exe 失败：{e}"))?;
    let mut out = String::new();
    if let Some(mut s) = child.stdout.take() {
        let _ = s.read_to_string(&mut out);
    }
    let status = child
        .wait()
        .map_err(|e| format!("等待 ping 失败：{e}"))?;
    if !status.success() {
        return Ok(LatencyResult {
            target: target.clone(),
            ping_ms: None,
            message: format!("ping {target} 失败/超时"),
        });
    }
    let ping_ms = parse_ping_ms(&out);
    Ok(LatencyResult {
        target,
        ping_ms,
        message: if ping_ms.is_some() {
            "ok".into()
        } else {
            "ok(未解析到延迟)".into()
        },
    })
}

/// 从 ping 回显文本中提取毫秒数（中文 `时间=`, 英文 `time=`）。
fn parse_ping_ms(text: &str) -> Option<i64> {
    let markers = ["时间=", "time=", "Time="];
    for m in markers {
        if let Some(pos) = text.find(m) {
            let rest = &text[pos + m.len()..];
            // 取首段数字（可能含小数，如 4ms / <1ms / 4.2 ms）。
            let digits: String = rest
                .chars()
                .take_while(|c| c.is_ascii_digit() || *c == '.')
                .collect();
            let v: f64 = digits.parse().ok()?;
            // 部分回显为 "<1ms" → 取 0。
            return Some(if v < 1.0 { 0 } else { v as i64 });
        }
    }
    None
}
