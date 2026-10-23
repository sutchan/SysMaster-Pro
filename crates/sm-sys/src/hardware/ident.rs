//! crates/sm-sys/src/hardware/ident.rs v1.8.194
//!
//! GPU 与主板标识采集（从 `hardware.rs` 拆分，200 行门禁）。
//! GPU：显示适配器类 GUID 子键 0000/0001/... 的 DriverDesc；
//! 主板：BIOS 键的 BaseBoardManufacturer/BaseBoardProduct。

#[cfg(feature = "native")]
use super::registry::{reg_string, reg_string_in, subkey_names};

/// GPU 名称（多卡以 `; ` 连接）；采集不到返回 `None`（不编造占位名）。
#[cfg(feature = "native")]
pub(super) fn gpu_name() -> Option<String> {
    // 显示适配器类 GUID 子键 0000/0001/... 的 DriverDesc。
    // 活动控制集可能是 ControlSet002 等（非恒为 ControlSet001），故枚举所有
    // ControlSet00N 子键逐一查询，避免大量机器上 gpu_name() 静默返回 None。
    const CLASS_GUID: &str = "{4d36e968-e325-11ce-bfc1-08002be10318}";
    let system = subkey_names("SYSTEM")?;
    let mut gpus = Vec::new();
    for cs in system {
        if !cs.starts_with("ControlSet00") {
            continue;
        }
        let key = format!("SYSTEM\\{cs}\\Control\\Class\\{CLASS_GUID}");
        if let Some(subs) = subkey_names(&key) {
            for sub in subs {
                if let Some(desc) = reg_string_in(&key, &sub, "DriverDesc") {
                    if !desc.is_empty() {
                        gpus.push(desc);
                    }
                }
            }
        }
    }
    if gpus.is_empty() {
        None
    } else {
        Some(gpus.join("; "))
    }
}

/// 主板厂商 + 型号；两者皆空返回 `None`。
#[cfg(feature = "native")]
pub(super) fn motherboard() -> Option<String> {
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
