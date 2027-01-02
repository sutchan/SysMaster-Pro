//! crates/sm-sys/src/startup/scheduled.rs v1.8.194
//!
//! M-08 · 计划任务（Scheduled Task）自启源枚举——第四源，经 COM `ITaskService` 读取
//! 根文件夹 `\` 下的已注册任务。从 `startup/mod.rs` 拆分（200 行门禁）。
//!
//! ⚠️ **运行时行为未经本机验证**（COM + Task Scheduler 服务，仅编译验证）。策略：
//! **优雅降级 + 每源成败如实**——COM 任一环节失败即返回 `Err`，由调用方在汇总 message 中
//! 标注「枚举失败（原因）」，**绝不把失败伪装成「0 条」**（对齐缺测不造假红线）。
//! 计划任务**开关（写回）已接入**（`toggle_scheduled_task`，见 `toggle_native` 的 `task:` 分支；⚠️运行时未验证）。
//!
//! `native` feature 门控。

#[cfg(feature = "native")]
use sm_core::models::StartupItem;

/// 在独立线程（自带 COM MTA 初始化）执行 `f`。
///
/// COM 的 `CoInitializeEx(MTA)` 会**绑定在调用线程上**：若在 UI 主线程执行，winit 创建
/// 窗口时的 `OleInitialize`（STA）会以 `RPC_E_CHANGED_MODE` 失败并 panic（CI 实机已复现
/// `exit -1073740791`）。故所有 Task Scheduler COM 调用都隔离到工作线程，主线程保持
/// 未初始化 COM。
#[cfg(feature = "native")]
fn with_com_thread<T, F>(f: F) -> Result<T, String>
where
    T: Send + 'static,
    F: FnOnce() -> Result<T, String> + Send + 'static,
{
    let handle = std::thread::Builder::new()
        .name("sm-com".into())
        .spawn(f)
        .map_err(|e| format!("COM 工作线程启动失败：{e}"))?;
    handle
        .join()
        .map_err(|_| "COM 工作线程异常终止".to_string())?
}

/// 枚举计划任务（只读，第四源）。
///
/// - `Ok(tasks)`：枚举成功（可为空——确无任务）。
/// - `Err(reason)`：COM 初始化/连接/取夹/枚举任一环节失败；调用方须如实呈现，不得当作 0 条。
#[cfg(feature = "native")]
pub(super) fn scheduled_task_items() -> Result<Vec<StartupItem>, String> {
    with_com_thread(enumerate_tasks)
}

#[cfg(feature = "native")]
fn enumerate_tasks() -> Result<Vec<StartupItem>, String> {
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
    // COM IRegisteredTaskCollection 为 1-based：索引 0 非法、索引 == count 取不到，
    // 故枚举区间必须为 1..=count，否则最后一个计划任务被静默丢弃。
    for i in 1..=count {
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

/// 启用/禁用计划任务（写回，`task:` 开关）。经 COM `ITaskService` 导航到该任务路径的
/// 父文件夹 → `GetTask` → `SetEnabled`。`path` 形如 `\Folder\Sub\TaskName`（取枚举侧 `Path`）。
///
/// ⚠️ 运行时未验证（COM）；任一环节失败返回 `Err`（调用方如实透传为失败），不谎报成功。
#[cfg(feature = "native")]
pub(super) fn toggle_scheduled_task(path: &str, enabled: bool) -> Result<String, String> {
    // 路径与开关量需移入工作线程（`'static`）：先转成 owned。
    let path = path.to_string();
    with_com_thread(move || toggle_inner(&path, enabled))
}

#[cfg(feature = "native")]
fn toggle_inner(path: &str, enabled: bool) -> Result<String, String> {
    use windows::Win32::Foundation::VARIANT_BOOL;
    use windows::Win32::System::Com::{
        CoCreateInstance, CoInitializeEx, CLSCTX_INPROC_SERVER, COINIT_MULTITHREADED,
    };
    use windows::Win32::System::TaskScheduler::{ITaskService, TaskScheduler};
    use windows::Win32::System::Variant::VARIANT;

    // 拆分为（父文件夹, 任务名）：按最后一个反斜杠；根下任务（\Task）父夹取 "\"。
    let (folder_path, task_name) = match path.rsplit_once('\\') {
        Some((f, n)) if !n.is_empty() => (if f.is_empty() { "\\" } else { f }, n),
        _ => return Err(format!("无效计划任务路径：{path}")),
    };

    unsafe {
        let _ = CoInitializeEx(None, COINIT_MULTITHREADED);
    }
    let service: ITaskService =
        unsafe { CoCreateInstance(&TaskScheduler, None, CLSCTX_INPROC_SERVER) }
            .map_err(|e| format!("CoCreateInstance(TaskScheduler)：{e}"))?;
    let empty = VARIANT::default();
    unsafe { service.Connect(&empty, &empty, &empty, &empty) }
        .map_err(|e| format!("ITaskService::Connect：{e}"))?;
    let folder = unsafe { service.GetFolder(&windows::core::BSTR::from(folder_path)) }
        .map_err(|e| format!("GetFolder({folder_path})：{e}"))?;
    let task = unsafe { folder.GetTask(&windows::core::BSTR::from(task_name)) }
        .map_err(|e| format!("GetTask({task_name})：{e}"))?;
    // 写回前读当前启用态，便于如实回报（幂等）。
    let before = unsafe { task.Enabled() }.ok().map(|b| b.0 != 0);
    unsafe { task.SetEnabled(VARIANT_BOOL::from(enabled)) }
        .map_err(|e| format!("SetEnabled({enabled})：{e}"))?;
    let verb = if enabled { "启用" } else { "禁用" };
    let before_s = match before {
        Some(true) => "已启用",
        Some(false) => "已禁用",
        None => "未知",
    };
    Ok(format!(
        "已{verb}计划任务「{task_name}」（原状态：{before_s}）"
    ))
}
