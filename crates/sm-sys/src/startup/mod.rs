//! crates/sm-sys/src/startup/mod.rs v1.8.185
//!
//! M-08 · 开机自启项四源枚举（对齐 `lib/services/startup_service_script.dart` 口径）：
//! 注册表 Run/RunOnce（HKCU/HKLM + Wow6432Node）、启动文件夹 `.lnk`、`系统服务`。
//!
//! ⚠️ **已知缺口（如实未接入）**：计划任务（Scheduled Task）需 COM `ITaskService`，
//! 本模块暂未实现，枚举不含该来源；UI 不得把「三源之和」误标为「四源齐全」。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `CollectList::unavailable`。
//!
//! v1.8.185（200 行门禁拆分）：原单文件 540 行按来源拆为
//! `registry.rs`（Run 键枚举与读取）/ `registry_write.rs`（`reg:` 开关与写回）/
//! `folder.rs`（启动文件夹 + lnk: 开关）/ `service.rs`（服务枚举 + svc: 开关）；
//! 本文件保留公开 API 与编排，公开路径
//! `sm_sys::startup::{list_startup_items, toggle_startup_item}` 不变。

use sm_core::list_result::CollectList;

#[cfg(feature = "native")]
use std::collections::HashSet;
#[cfg(feature = "native")]
use std::os::windows::ffi::OsStrExt;

#[cfg(feature = "native")]
mod folder;
#[cfg(feature = "native")]
mod registry;
#[cfg(feature = "native")]
mod registry_write;
#[cfg(feature = "native")]
mod service;

/// 枚举开机自启项（三源）。
pub fn list_startup_items() -> CollectList<sm_core::models::StartupItem> {
    #[cfg(feature = "native")]
    {
        let mut items = Vec::new();
        items.extend(registry::registry_run_items());
        items.extend(folder::startup_folder_items());
        items.extend(service::service_items());
        // 去重（同路径不同源）。
        let mut seen = HashSet::new();
        items.retain(|it| seen.insert(it.path.clone()));
        let svc = items.iter().filter(|i| i.item_type == "service").count();
        let reg = items.iter().filter(|i| i.item_type == "registry").count();
        let lnk = items.iter().filter(|i| i.item_type == "folder").count();
        let total = items.len();
        CollectList::ok(
            items,
            format!(
                "本机自启项：共 {total} 条（注册表 {reg} / 服务 {svc} / 文件夹 {lnk}；计划任务未接入）"
            ),
        )
    }
    #[cfg(not(feature = "native"))]
    {
        CollectList::unavailable("native 自启项采集未启用（feature=native 未开启）")
    }
}

/// 自启项开关（M-08 写回）。
///
/// 三源策略：
/// - 注册表：禁用时把值迁移到备份键 `SOFTWARE\SysMaster\DisabledStartup`，启用时还原
///   （避免删除后无法恢复路径）；同时清理 HKCU/HKLM 两份 Run。
/// - 服务：`Start` 置 2（自动）/ 4（禁用）。
/// - 文件夹：`.lnk` 在启动文件夹与同级 `Disabled` 子目录间移动。
pub fn toggle_startup_item(id: &str, enabled: bool) -> sm_core::models::StartupToggleResult {
    #[cfg(feature = "native")]
    {
        let result = toggle_native(id, enabled);
        sm_core::models::StartupToggleResult {
            id: id.to_string(),
            enabled,
            ok: result.is_ok(),
            message: result.unwrap_or_else(|e| e),
        }
    }
    #[cfg(not(feature = "native"))]
    {
        let _ = (id, enabled);
        sm_core::models::StartupToggleResult {
            id: id.to_string(),
            enabled,
            ok: false,
            message: "native 自启项开关未启用（feature=native 未开启）".into(),
        }
    }
}

/// 按 id 前缀分发到三源开关实现（native）。
#[cfg(feature = "native")]
fn toggle_native(id: &str, enabled: bool) -> Result<String, String> {
    if let Some(name) = id.strip_prefix("reg:") {
        registry_write::toggle_registry_run(name, enabled)
    } else if let Some(name) = id.strip_prefix("svc:") {
        service::toggle_service_item(name, enabled)
    } else if let Some(name) = id.strip_prefix("lnk:") {
        folder::toggle_folder_item(name, enabled)
    } else {
        Err("未知自启项类型".into())
    }
}

// —— 共享辅助（native）——

/// 字符串 → UTF-16LE + null 结尾（windows-rs 宽字符 API 入参）。
#[cfg(feature = "native")]
pub(super) fn wide(s: &str) -> Vec<u16> {
    std::ffi::OsStr::new(s)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect()
}

/// 注册表字节缓冲（长度以字节计）→ String。
#[cfg(feature = "native")]
pub(super) fn utf16_to_string(buf: &[u16], len_bytes: u32) -> String {
    let chars = len_bytes as usize / 2;
    let chars = chars.min(buf.len());
    String::from_utf16_lossy(&buf[..chars])
}
