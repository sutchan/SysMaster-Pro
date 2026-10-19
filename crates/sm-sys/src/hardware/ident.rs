//! crates/sm-sys/src/hardware/ident.rs v1.8.185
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
