//! crates/sm-app/src/collection.rs v1.8.201
//!
//! 采集用例门面（M-06~M-14 命令的业务编排）：把 `sm-sys` 原生采集结果映射为
//! `PlatformCall<T>` 三态，供纯 Rust 宿主 `sm-ui`（`iced::application`）调用。
//!
//! 红线：缺测/失败必须如实透传为 `Failed`/`Fallback`，禁止在边界把 `None` 退化成默认值
//! （见 `ipc.rs` §13.3）。本门面不依赖 Tauri，可独立单测。

use std::sync::{Mutex, OnceLock, TryLockError};

use crate::PlatformCall;
use sm_core::list_result::CollectList;
use sm_core::maintenance::{MaintenanceAction, MaintenanceExecutor};
use sm_core::models::{
    CleanResult, HardwareInfo, LargeFileItem, LatencyResult, MaintenanceResult, NetworkConnection,
    ProcessInfo, ProcessNameQuery, ProcessTerminateResult, StartupItem, StartupToggleResult,
    SystemMetric, TrimResult,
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

/// 结束进程（M-07）。受保护进程在 sm-sys 侧拒绝，`Ok{ok:false}` 透传；采集失败转 failed。
/// `expected_name`：前端传来的预期进程名，用于宿主侧进程身份复核（消弭 PID 复用竞态）。
pub fn end_process(
    pid: i64,
    expected_name: Option<String>,
) -> PlatformCall<ProcessTerminateResult> {
    // 身份复核是防 PID 复用误杀的唯一屏障：省略或空白名称会让下层整个
    // 复核分支被跳过（fail-open），必须在门面层强制要求。
    let Some(name) = expected_name else {
        return PlatformCall::failed("结束进程必须提供预期进程名（PID 身份复核）");
    };
    if name.trim().is_empty() {
        return PlatformCall::failed("预期进程名为空，已拒绝结束进程");
    }
    match sm_sys::end_process(pid, Some(name)) {
        Ok(r) => PlatformCall::ok(r),
        Err(e) => PlatformCall::failed(e),
    }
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
pub fn list_large_files(
    progress: Option<&dyn Fn(usize)>,
) -> PlatformCall<CollectList<LargeFileItem>> {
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

/// 维护执行器单例：重入守卫必须跨调用共享。
///
/// v1.8.225：旧实现每次 `run_maintenance` 都 `MaintenanceExecutor::new()`，
/// 守卫状态随即丢弃，手动维护与空闲调度可并发执行同一类清理（重入守卫形同虚设）。
static MAINTENANCE_EXECUTOR: OnceLock<Mutex<MaintenanceExecutor>> = OnceLock::new();

/// 维护动作（M-14）：经 `MaintenanceExecutor` + 注入探针编排，修正「计数 0 恒 ok」口径，
/// 并带进程内重入守卫。执行器逻辑在 sm-core 可单测（假探针），本层只负责注入原生探针。
pub fn run_maintenance(action: String) -> PlatformCall<MaintenanceResult> {
    let Some(act) = MaintenanceAction::parse(&action) else {
        return PlatformCall::ok(MaintenanceResult {
            action,
            ok: false,
            detail: "未知维护动作（仅支持 clean_junk / trim_memory）".to_string(),
            freed_ram_gb: 0.0,
            freed_disk_gb: 0.0,
        });
    };
    let executor = MAINTENANCE_EXECUTOR.get_or_init(|| Mutex::new(MaintenanceExecutor::new()));
    // 不阻塞等待：已有维护在跑时立即如实返回「进行中」，避免 UI 后台线程排队。
    let mut guard = match executor.try_lock() {
        Ok(guard) => guard,
        Err(TryLockError::WouldBlock) => {
            return PlatformCall::ok(MaintenanceResult {
                action: act.as_str().to_string(),
                ok: false,
                detail: "维护任务进行中，已拒绝重入".to_string(),
                freed_ram_gb: 0.0,
                freed_disk_gb: 0.0,
            });
        }
        // 上一次执行 panic 污染了锁：取回内部值继续用，守卫本身在 panic 展开时已复位。
        Err(TryLockError::Poisoned(poisoned)) => poisoned.into_inner(),
    };
    let mut probe = sm_sys::maintenance_probe::NativeMaintenanceProbe;
    PlatformCall::ok(guard.run(act, &mut probe))
}

/// CollectList → PlatformCall：成功透传，失败转为 `Failed`（不把空列表当数据）。
fn map_collect<T>(cl: CollectList<T>) -> PlatformCall<CollectList<T>> {
    if cl.ok {
        PlatformCall::ok(cl)
    } else {
        PlatformCall::failed(cl.message)
    }
}

#[cfg(test)]
mod tests;
