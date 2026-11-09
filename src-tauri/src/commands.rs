//! src-tauri/src/commands.rs v1.8.178
//!
//! M-06~M-14 · IPC 命令实现：13 个 `#[tauri::command]` 对应 `INVOKE_COMMANDS`。
//! 全部委托 `sm_app::collection` 门面（已映射为 `PlatformCall<T>` 三态），本身不含业务逻辑。
//!
//! 进度事件：长任务（大文件枚举 / 清理）经回调向前端发 `largefile:progress` / `clean:progress`，
//! 杜绝伪进度动画（对齐「真实进度」红线）。

use tauri::{AppHandle, Emitter};

use sm_app::PlatformCall;
use sm_core::list_result::CollectList;
use sm_core::models::{
    CleanResult, HardwareInfo, LargeFileItem, LatencyResult, MaintenanceResult, NetworkConnection,
    ProcessInfo, ProcessNameQuery, ProcessTerminateResult, StartupItem, StartupToggleResult,
    SystemMetric, TrimResult,
};

/// 实时指标（M-06）。
#[tauri::command]
pub fn collect_metrics() -> PlatformCall<SystemMetric> {
    sm_app::collection::collect_metrics()
}

/// 进程列表（M-07）。
#[tauri::command]
pub fn list_processes() -> PlatformCall<CollectList<ProcessInfo>> {
    sm_app::collection::list_processes()
}

/// PID→名称复核（M-07）。
#[tauri::command]
pub fn query_process_name(pid: i64) -> PlatformCall<ProcessNameQuery> {
    sm_app::collection::query_process_name(pid)
}

/// 结束进程（M-07）。受保护进程在 sm-sys 侧拒绝（防御性纵深）；宿主侧再按 `expected_name`
/// 复核 PID 当前进程身份，消弭 PID 复用竞态（TOCTOU）。
#[tauri::command]
pub fn end_process(
    pid: i64,
    expected_name: Option<String>,
) -> PlatformCall<ProcessTerminateResult> {
    sm_app::collection::end_process(pid, expected_name)
}

/// 连接列表（M-10）。
#[tauri::command]
pub fn list_connections() -> PlatformCall<CollectList<NetworkConnection>> {
    sm_app::collection::list_connections()
}

/// 自启项列表（M-08）。
#[tauri::command]
pub fn list_startup_items() -> PlatformCall<CollectList<StartupItem>> {
    sm_app::collection::list_startup_items()
}

/// 自启项开关（M-08 写回）。
#[tauri::command]
pub fn toggle_startup_item(id: String, enabled: bool) -> PlatformCall<StartupToggleResult> {
    sm_app::collection::toggle_startup_item(id, enabled)
}

/// 垃圾清理（M-09）。清理前/后发 `clean:progress`（真实进度，无伪动画）。
#[tauri::command]
pub fn clean_junk(app: AppHandle) -> PlatformCall<CleanResult> {
    let r = sm_app::collection::clean_junk();
    let _ = app.emit(
        "clean:progress",
        serde_json::json!({
            "phase": "done",
            "ok": r.status == sm_app::PlatformCallStatus::Ok,
            "bytes": r.value.as_ref().map(|v| v.cleaned_bytes).unwrap_or(0),
        }),
    );
    r
}

/// 内存整理（M-09）。
#[tauri::command]
pub fn trim_memory() -> PlatformCall<TrimResult> {
    sm_app::collection::trim_memory()
}

/// 大文件列表（M-11）。长任务经回调发 `largefile:progress`（每扫 1000 文件）。
#[tauri::command]
pub fn list_large_files(app: AppHandle) -> PlatformCall<CollectList<LargeFileItem>> {
    sm_app::collection::list_large_files(Some(&|scanned: usize| {
        let _ = app.emit(
            "largefile:progress",
            serde_json::json!({ "phase": "scanning", "scanned": scanned }),
        );
    }))
}

/// 网络延迟测速（M-06/M-10 补充）。
#[tauri::command]
pub fn probe_network_latency(target: String) -> PlatformCall<LatencyResult> {
    sm_app::collection::probe_network_latency(target)
}

/// 硬件透视（M-13）。
#[tauri::command]
pub fn collect_hardware() -> PlatformCall<HardwareInfo> {
    sm_app::collection::collect_hardware()
}

/// 维护动作（M-14，业务编排）。
#[tauri::command]
pub fn run_maintenance(action: String) -> PlatformCall<MaintenanceResult> {
    sm_app::collection::run_maintenance(action)
}
