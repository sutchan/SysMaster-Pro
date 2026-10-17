//! crates/sm-app/src/collection.rs v1.8.170
//!
//! 采集用例门面（M-06~M-14 命令的业务编排）：把 `sm-sys` 原生采集结果映射为
//! `PlatformCall<T>` 三态，供 Tauri 宿主 `#[tauri::command]` 直接返回。
//!
//! 红线：缺测/失败必须如实透传为 `Failed`/`Fallback`，禁止在边界把 `None` 退化成默认值
//! （见 `ipc.rs` §13.3）。本门面不依赖 Tauri，可独立单测。

use sm_app::PlatformCall;
use sm_core::list_result::CollectList;
use sm_core::models::{
    CleanResult, HardwareInfo, LargeFileItem, LatencyResult, MaintenanceResult, NetworkConnection,
    ProcessInfo, ProcessNameQuery, StartupItem, StartupToggleResult, SystemMetric, TrimResult,
};

/// 实时指标（M-06）。
pub fn collect_metrics() -> PlatformCall<SystemMetric> {
    match sm_sys::collect_metrics() {
        Ok(m) => PlatformCall::ok(m),
        Err(e) => PlatformCall::failed(e),
    }
}

/// 进程列表（M-07）。
pub fn list_processes() -> PlatformCall<CollectList<ProcessInfo>> {
    map_collect(sm_sys::list_processes())
}

/// PID→名称复核（M-07）。
pub fn query_process_name(pid: i64) -> PlatformCall<ProcessNameQuery> {
    PlatformCall::ok(sm_sys::query_process_name(pid))
}

/// 连接列表（M-10）。
pub fn list_connections() -> PlatformCall<CollectList<NetworkConnection>> {
    map_collect(sm_sys::list_connections())
}

/// 自启项列表（M-08）。
pub fn list_startup_items() -> PlatformCall<CollectList<StartupItem>> {
    map_collect(sm_sys::list_startup_items())
}

/// 自启项开关（M-08 写回）。
pub fn toggle_startup_item(id: String, enabled: bool) -> PlatformCall<StartupToggleResult> {
    PlatformCall::ok(sm_sys::toggle_startup_item(&id, enabled))
}

/// 垃圾清理（M-09）。
pub fn clean_junk() -> PlatformCall<CleanResult> {
    match sm_sys::clean_junk() {
        Ok(r) => PlatformCall::ok(r),
        Err(e) => PlatformCall::failed(e),
    }
}

/// 内存整理（M-09）。
pub fn trim_memory() -> PlatformCall<TrimResult> {
    match sm_sys::trim_memory() {
        Ok(r) => PlatformCall::ok(r),
        Err(e) => PlatformCall::failed(e),
    }
}

/// 大文件列表（M-11）。`progress` 每扫若干文件回调一次，供宿主发 `largefile:progress` 事件。
pub fn list_large_files(progress: Option<&dyn Fn(usize)>) -> PlatformCall<CollectList<LargeFileItem>> {
    map_collect(sm_sys::list_large_files(progress))
}

/// 网络延迟测速（M-06/M-10 补充）。
pub fn probe_network_latency(target: String) -> PlatformCall<LatencyResult> {
    match sm_sys::probe_network_latency(target) {
        Ok(r) => PlatformCall::ok(r),
        Err(e) => PlatformCall::failed(e),
    }
}

/// 硬件透视（M-13）。
pub fn collect_hardware() -> PlatformCall<HardwareInfo> {
    match sm_sys::collect_hardware() {
        Ok(r) => PlatformCall::ok(r),
        Err(e) => PlatformCall::failed(e),
    }
}

/// 维护动作（M-14，业务编排：聚合 clean_junk / trim_memory）。
pub fn run_maintenance(action: String) -> PlatformCall<MaintenanceResult> {
    let inner = match action.as_str() {
        "clean_junk" => match sm_sys::clean_junk() {
            Ok(c) => MaintenanceResult {
                action: action.clone(),
                ok: true,
                detail: c.message,
                freed_ram_gb: 0.0,
                freed_disk_gb: c.cleaned_bytes as f64 / 1e9,
            },
        },
        "trim_memory" => match sm_sys::trim_memory() {
            Ok(t) => MaintenanceResult {
                action: action.clone(),
                ok: true,
                detail: t.message,
                freed_ram_gb: t.freed_mb / 1024.0,
                freed_disk_gb: 0.0,
            },
        },
        _ => MaintenanceResult {
            action: action.clone(),
            ok: false,
            detail: format!("未知维护动作：{action}"),
            freed_ram_gb: 0.0,
            freed_disk_gb: 0.0,
        },
    };
    PlatformCall::ok(inner)
}

/// CollectList → PlatformCall：成功透传，失败转为 `Failed`（不把空列表当数据）。
fn map_collect<T>(cl: CollectList<T>) -> PlatformCall<CollectList<T>> {
    if cl.ok {
        PlatformCall::ok(cl)
    } else {
        PlatformCall::failed(cl.message)
    }
}
