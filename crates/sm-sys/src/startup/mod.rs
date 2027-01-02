//! crates/sm-sys/src/startup/mod.rs v1.8.201
//!
//! M-08 · 开机自启项四源枚举（对齐 `lib/services/startup_service_script.dart` 口径）：
//! 注册表 Run/RunOnce（HKCU/HKLM + Wow6432Node）、启动文件夹 `.lnk`、`系统服务`。
//!
//! 第四源计划任务（Scheduled Task）经 COM `ITaskService` **只读枚举 + 开关写回**（见 `scheduled.rs`；
//! `toggle_native` 的 `task:` 分支经 `SetEnabled` 落地，⚠️运行时未验证）。
//! ⚠️ 计划任务枚举的**运行时行为未经本机验证**（COM + Task Scheduler 服务，仅编译验证）；
//! 枚举失败会在汇总 message 如实标注「枚举失败」，绝不伪装「0 条」。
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
mod reg_io;
#[cfg(feature = "native")]
mod registry;
#[cfg(feature = "native")]
mod registry_write;
#[cfg(feature = "native")]
mod run_hive;
#[cfg(feature = "native")]
mod scheduled;
#[cfg(feature = "native")]
mod service;

/// 枚举开机自启项（四源：注册表 / 启动文件夹 / 服务 / 计划任务）。
pub fn list_startup_items() -> CollectList<sm_core::models::StartupItem> {
    #[cfg(feature = "native")]
    {
        let mut items = Vec::new();
        items.extend(registry::registry_run_items());
        items.extend(folder::startup_folder_items());
        items.extend(service::service_items());
        // 第四源：计划任务（COM ITaskService，只读）。枚举失败如实标注，绝不伪装「0 条」。
        let task_note = match scheduled::scheduled_task_items() {
            Ok(tasks) => {
                items.extend(tasks);
                String::new()
            }
            Err(e) => format!("（枚举失败：{e}）"),
        };
        // 去重（同一路径 + 同一类型视为同一项）。
        // ⚠️ v1.8.186（C-5）：旧实现仅按 `path` 去重，而**服务项常无 ImagePath**
        // （`path` 为空串）⇒ 所有读不到 ImagePath 的服务共享同一个空串键，
        // `retain` 只留下第一条 ⇒ **其余服务项被静默丢弃**，UI 上服务数远少于实际。
        // 现改为「类型 + 路径 + id」联合键：路径为空时仍按 id 区分，
        // 不会因同为空串而互相吞并；路径非空时保持原有的同路径跨源合并行为。
        let mut seen = HashSet::new();
        items.retain(|it| {
            seen.insert((
                it.item_type.clone(),
                it.path.clone(),
                if it.path.is_empty() {
                    it.id.clone()
                } else {
                    String::new()
                },
            ))
        });
        let svc = items.iter().filter(|i| i.item_type == "service").count();
        let reg = items.iter().filter(|i| i.item_type == "registry").count();
        let lnk = items.iter().filter(|i| i.item_type == "folder").count();
        let tsk = items.iter().filter(|i| i.item_type == "task").count();
        let total = items.len();
        CollectList::ok(
            items,
            format!(
                "本机自启项：共 {total} 条（注册表 {reg} / 服务 {svc} / 文件夹 {lnk} / 计划任务 {tsk}{task_note}）"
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
///   （避免删除后无法恢复路径）。
///   ⚠️ v1.8.186（C-4）：备份键值名带**来源 hive 前缀**（`TAG\原始名`），
///   且只删除该 hive 的那一个值——旧实现三处 Run 齐删且备份取错 hive，会连带
///   删掉其他 hive 的同名项、并在还原时写入错误程序的路径。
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
    // 安全边界：拒绝路径遍历与非法分隔符，防止越权写/删（对齐 sm-elevate validate 的 SEC 铁律）。
    // reg/svc/lnk 名不允许出现 `..` `\` `/` `:`；task 路径合法含 `\`（层级），仅拒绝 `..`。
    if let Some(name) = id.strip_prefix("reg:") {
        // 枚举侧生成的 id 形如 `reg:HKCU\AppName`：反斜杠是 hive TAG 与值名的
        // 合法分隔符，写侧 `split_run_id` 也要求它存在。旧实现把 `\` 一律拒绝，
        // 导致所有注册表自启项的启用/禁用 100% 失败。
        let (tag, value_name) = name
            .split_once('\\')
            .ok_or_else(|| format!("自启项 id 缺少 hive 前缀：{id}"))?;
        if tag.is_empty()
            || value_name.is_empty()
            || value_name.contains("..")
            || value_name.contains('\\')
            || value_name.contains('/')
            || value_name.contains(':')
        {
            return Err(format!("非法自启项名：{name}"));
        }
        registry_write::toggle_registry_run(name, enabled)
    } else if let Some(name) = id.strip_prefix("svc:") {
        if name.contains("..") || name.contains('\\') || name.contains('/') || name.contains(':') {
            return Err(format!("非法服务名：{name}"));
        }
        service::toggle_service_item(name, enabled)
    } else if let Some(rest) = id.strip_prefix("lnk:") {
        // id 形态 `lnk:{scope}:{name}`（scope ∈ {user, all}）；先校验、再按 `:` 拆出 scope。
        if rest.contains("..") || rest.contains('\\') || rest.contains('/') {
            return Err(format!("非法启动项名：{rest}"));
        }
        let (scope, name) = match rest.split_once(':') {
            Some((scope, name)) if !scope.is_empty() && !name.is_empty() => (scope, name),
            _ => return Err(format!("非法启动项 id（缺少来源作用域）：{id}")),
        };
        folder::toggle_folder_item(scope, name, enabled)
    } else if let Some(path) = id.strip_prefix("task:") {
        // 计划任务路径合法含 `\`（文件夹层级），仅拒绝遍历片段。
        if path.contains("..") {
            return Err(format!("非法计划任务路径：{path}"));
        }
        scheduled::toggle_scheduled_task(path, enabled)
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
    // REG_SZ 的字节长度含结尾 NUL，不剥离会让启动项 path 带 '\0'（UI 显示
    // 垃圾字符，且作为去重键/备份值参与比较时失配）。
    String::from_utf16_lossy(&buf[..chars])
        .trim_end_matches('\0')
        .to_string()
}

#[cfg(all(test, feature = "native"))]
mod tests;
