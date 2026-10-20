//! crates/sm-sys/src/hardware/mod.rs v1.8.185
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
//!
//! v1.8.185（200 行门禁拆分）：原单文件 264 行按职责拆为
//! `registry.rs`（注册表读取）/ `cores.rs`（核心数与内存）/ `ident.rs`（GPU 与主板标识）；
//! 公开路径 `sm_sys::hardware::collect_hardware` 不变。
//! v1.8.186（C-4）：`reg_string_in` 不再 `pub(crate)` 导出给 startup 复用
//! ——它恒读 HKLM、无 hive 参数，跨模块复用会掩盖来源（详见 `registry.rs` 文件头）。

mod cores;
mod ident;
mod registry;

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
    let cpu_name = registry::reg_string(
        "HARDWARE\\DESCRIPTION\\System\\CentralProcessor\\0",
        "ProcessorNameString",
    )
    .unwrap_or_default();

    let (physical, logical) = cores::cpu_cores();
    let ram_total_gb = cores::ram_total_gb();
    let gpu_name = ident::gpu_name().unwrap_or_default();
    let motherboard = ident::motherboard().unwrap_or_default();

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
