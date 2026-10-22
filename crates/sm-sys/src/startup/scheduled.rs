//! crates/sm-sys/src/startup/scheduled.rs v1.8.191
//!
//! M-08 · 计划任务（Scheduled Task）自启源枚举——第四源，经 COM `ITaskService` 读取
//! 根文件夹 `\` 下的已注册任务。从 `startup/mod.rs` 拆分（200 行门禁）。
//!
//! ⚠️ **运行时行为未经本机验证**（COM + Task Scheduler 服务，仅编译验证）。策略：
//! **优雅降级 + 每源成败如实**——COM 任一环节失败即返回 `Err`，由调用方在汇总 message 中
//! 标注「枚举失败（原因）」，**绝不把失败伪装成「0 条」**（对齐缺测不造假红线）。
//! 计划任务**开关（写回）暂未接入**，见 `toggle_native` 的 `task:` 分支。
//!
//! `native` feature 门控。

#[cfg(feature = "native")]
use sm_core::models::StartupItem;

/// 枚举计划任务（只读，第四源）。
///
/// - `Ok(tasks)`：枚举成功（可为空——确无任务）。
/// - `Err(reason)`：COM 初始化/连接/取夹/枚举任一环节失败；调用方须如实呈现，不得当作 0 条。
#[cfg(feature = "native")]
pub(super) fn scheduled_task_items() -> Result<Vec<StartupItem>, String> {
    use windows::Win32::System::Com::{
        CoCreateInstance, CoInitializeEx, CLSCTX_INPROC_SERVER, COINIT_MULTITHREADED,
    };
    use windows::Win32::System::TaskScheduler::{ITaskService, TaskScheduler, TASK_STATE_DISABLED};
    use windows::Win32::System::Variant::VARIANT;

    // COM 初始化（多线程单元）。已初始化返回 RPC_E_CHANGED_MODE，忽略即可继续。
    unsafe {
        let _ = CoInitializeEx(None, COINIT_MULTITHREADED);
    }
    let service: ITaskService =
        unsafe { CoCreateInstance(&TaskScheduler, None, CLSCTX_INPROC_SERVER) }
            .map_err(|e| format!("CoCreateInstance(TaskScheduler)：{e}"))?;
    // 本地连接：server/user/domain/password 四个 VARIANT 均空。
    let empty = VARIANT::default();
    unsafe { service.Connect(&empty, &empty, &empty, &empty) }
        .map_err(|e| format!("ITaskService::Connect：{e}"))?;
    let folder = unsafe { service.GetFolder(&windows::core::BSTR::from("\\")) }
        .map_err(|e| format!("GetFolder(\\)：{e}"))?;
    let tasks = unsafe { folder.GetTasks(0) }.map_err(|e| format!("GetTasks：{e}"))?;
    let count =
        unsafe { tasks.Count() }.map_err(|e| format!("IRegisteredTaskCollection::Count：{e}"))?;

    let mut out = Vec::new();
    for i in 0..count {
        // get_Item 以 VARIANT 作索引；单项失败仅跳过该任务，不中断整体枚举。
        let idx = VARIANT::from(i);
        let task = match unsafe { tasks.get_Item(&idx) } {
            Ok(t) => t,
            Err(_) => continue,
        };
        let name = unsafe { task.Name() }
            .ok()
            .map(|b| b.to_string())
            .unwrap_or_default();
        let path = unsafe { task.Path() }
            .ok()
            .map(|b| b.to_string())
            .unwrap_or_default();
        // State 读取失败 ⇒ 保守视为「未启用」，不谎报已启用。
        let enabled = unsafe { task.State() }
            .map(|s| s != TASK_STATE_DISABLED)
            .unwrap_or(false);
        out.push(StartupItem {
            id: format!("task:{path}"),
            name,
            publisher: String::new(),
            path,
            item_type: "task".into(),
            impact: "中".into(),
            boot_delay_seconds: 0.0,
            is_enabled: enabled,
        });
    }
    Ok(out)
}
