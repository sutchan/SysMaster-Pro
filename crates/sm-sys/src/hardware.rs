//! crates/sm-sys/src/hardware.rs v1.8.170
//!
//! M-13 · 硬件透视 + S.M.A.R.T.（对齐 `lib/services/hardware_service.dart`）。
//!
//! 来源：注册表（CPU 名 / GPU DriverDesc / 主板 BIOS）+ `GetSystemInfo` /
//! `GetLogicalProcessorInformation`（核心数）+ `GlobalMemoryStatusEx`（内存）。
//!
//! ⚠️ **已知缺口（如实未接入）**：
//! - 磁盘型号/容量清单（`HardwareInfo.disks`）未枚举 —— 仅指标层 M-06 提供 C: 容量；
//!   全盘磁盘清单需 SetupAPI，本模块暂留空。
//! - S.M.A.R.T. 温度/健康（`HardwareInfo.smart`）无可靠跨厂商原生来源，恒为 `None`。
//!   UI 不得把 `disks` 空数组误标为「已采集」。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `Err`。
//! 未经本机编译，API 签名以 CI 为准（tasks.md §0.3）。

use sm_core::models::HardwareInfo;
#[cfg(feature = "native")]
use sm_core::models::{DiskInfo, SmartInfo};

/// 采集硬件信息。
pub fn collect_hardware() -> Result<HardwareInfo, String> {
    #[cfg(feature = "native")]
    {
        collect_hardware_native()
    }
    #[cfg(not(feature = "native"))]
    {
        Err("native 硬件采集未启用（feature=native 未开启）".into())
    }
}

#[cfg(feature = "native")]
fn collect_hardware_native() -> Result<HardwareInfo, String> {
    use windows::Win32::System::SystemInformation::{
        GetLogicalProcessorInformation, GetSystemInfo, LOGICAL_PROCESSOR_RELATIONSHIP, SYSTEM_INFO,
    };

    let cpu_name = reg_string(
        "HARDWARE\\DESCRIPTION\\System\\CentralProcessor\\0",
        "ProcessorNameString",
    )
    .unwrap_or_default();

    let (physical, logical) = cpu_cores();
    let ram_total_gb = ram_total_gb();
    let gpu_name = gpu_name().unwrap_or_default();
    let motherboard = motherboard().unwrap_or_default();

    Ok(HardwareInfo {
        cpu_name,
        cpu_physical_cores: physical,
        cpu_logical_cores: logical,
        ram_total_gb,
        gpu_name,
        motherboard,
        disks: Vec::<DiskInfo>::new(), // 缺口：全盘磁盘清单未枚举
        smart: Some(SmartInfo {
            nvme_health_percent: None,
            temperature_c: None,
            status: "未接入".into(),
        }),
    })
}

#[cfg(feature = "native")]
fn cpu_cores() -> (u32, u32) {
    use windows::Win32::System::SystemInformation::{
        GetLogicalProcessorInformation, SYSTEM_LOGICAL_PROCESSOR_INFORMATION,
    };
    // 先看逻辑总数。
    let mut si = SYSTEM_INFO::default();
    unsafe { GetSystemInfo(&mut si) };
    let logical_total = si.dwNumberOfProcessors as u32;

    // 逐核心：RelationProcessorCore 条目数 = 物理核；各条目掩码置位数 = 该核逻辑线程。
    let mut size = 0u32;
    unsafe {
        GetLogicalProcessorInformation(None, &mut size);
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
        if info.Relationship == LOGICAL_PROCESSOR_RELATIONSHIP::RelationProcessorCore {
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

#[cfg(feature = "native")]
fn ram_total_gb() -> f64 {
    use windows::Win32::System::Memory::{GlobalMemoryStatusEx, MEMORYSTATUSEX};
    let mut mem = MEMORYSTATUSEX::default();
    mem.dwLength = std::mem::size_of::<MEMORYSTATUSEX>() as u32;
    if unsafe { GlobalMemoryStatusEx(&mut mem).is_err() } {
        return 0.0;
    }
    mem.ullTotalPhys as f64 / (1024.0 * 1024.0 * 1024.0)
}

#[cfg(feature = "native")]
fn gpu_name() -> Option<String> {
    // 显示适配器类 GUID 子键 0000/0001/... 的 DriverDesc。
    const KEY: &str =
        "SYSTEM\\ControlSet001\\Control\\Class\\{4d36e968-e325-11ce-bfc1-08002be10318}";
    let names = subkey_names(KEY)?;
    let mut gpus = Vec::new();
    for sub in names {
        if let Some(desc) = reg_string_in(KEY, &sub, "DriverDesc") {
            if !desc.is_empty() {
                gpus.push(desc);
            }
        }
    }
    if gpus.is_empty() {
        None
    } else {
        Some(gpus.join("; "))
    }
}

#[cfg(feature = "native")]
fn motherboard() -> Option<String> {
    let manu = reg_string(
        "HARDWARE\\DESCRIPTION\\System\\BIOS",
        "BaseBoardManufacturer",
    )
    .unwrap_or_default();
    let prod =
        reg_string("HARDWARE\\DESCRIPTION\\System\\BIOS", "BaseBoardProduct").unwrap_or_default();
    if manu.is_empty() && prod.is_empty() {
        None
    } else {
        Some(format!("{manu} {prod}").trim().to_string())
    }
}

// —— 注册表辅助 ——

#[cfg(feature = "native")]
fn wide(s: &str) -> Vec<u16> {
    use std::os::windows::ffi::OsStrExt;
    std::ffi::OsStr::new(s)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect()
}

#[cfg(feature = "native")]
fn reg_string(sub: &str, value: &str) -> Option<String> {
    reg_string_in(sub, "", value)
}

#[cfg(feature = "native")]
fn reg_string_in(sub: &str, subsub: &str, value: &str) -> Option<String> {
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
            0,
            KEY_READ,
            &mut key,
        )
        .is_err()
    } {
        return None;
    }
    let mut buf = [0u16; 1024];
    let mut len = buf.len() as u32;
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
    if r.is_err() {
        return None;
    }
    let chars = (len as usize / 2).min(buf.len());
    Some(String::from_utf16_lossy(&buf[..chars]))
}

#[cfg(feature = "native")]
fn subkey_names(sub: &str) -> Option<Vec<String>> {
    use windows::core::PCWSTR;
    use windows::Win32::Foundation::PWSTR;
    use windows::Win32::System::Registry::{
        RegCloseKey, RegEnumKeyExW, RegOpenKeyExW, HKEY_LOCAL_MACHINE, KEY_READ,
    };

    let mut key = windows::Win32::System::Registry::HKEY::default();
    if unsafe {
        RegOpenKeyExW(
            HKEY_LOCAL_MACHINE,
            PCWSTR::from_raw(wide(sub).as_ptr()),
            0,
            KEY_READ,
            &mut key,
        )
        .is_err()
    } {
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
                PWSTR(name_buf.as_mut_ptr()),
                &mut name_len,
                None,
                None,
                None,
                None,
            )
        };
        if r.is_err() {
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
