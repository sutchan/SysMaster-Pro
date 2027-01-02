//! 采集门面单测：三态透传、身份复核红线、维护重入守卫（真实只读/可回滚动作）。

use super::*;
use crate::PlatformCallStatus;
use sm_core::list_result::CollectList;
use sm_core::models::ProcessInfo;

#[test]
fn read_only_use_cases_pass_through_as_ok() {
    assert!(matches!(collect_metrics().status, PlatformCallStatus::Ok));
    let procs = list_processes();
    assert!(matches!(procs.status, PlatformCallStatus::Ok));
    assert!(procs.value.as_ref().is_some_and(|l| !l.items.is_empty()));

    let hw = collect_hardware();
    assert!(matches!(hw.status, PlatformCallStatus::Ok));
    assert!(hw.value.is_some());

    let files = list_large_files(None);
    assert!(matches!(files.status, PlatformCallStatus::Ok));

    let name = query_process_name(4);
    assert!(name.value.as_ref().is_some_and(|q| !q.name.is_empty()));
}

#[test]
fn end_process_requires_expected_name() {
    let missing = end_process(4, None);
    assert!(matches!(missing.status, PlatformCallStatus::Failed));
    assert!(missing.message.contains("必须提供预期进程名"));

    let blank = end_process(4, Some("   ".into()));
    assert!(matches!(blank.status, PlatformCallStatus::Failed));
    assert!(blank.message.contains("预期进程名为空"));

    // 系统进程：sm-sys 拒绝并以 Ok{ok:false} 如实回报，门面不得改写成成功。
    let protected = end_process(4, Some("System".into()));
    assert!(matches!(protected.status, PlatformCallStatus::Ok));
    assert!(protected.value.is_some_and(|r| !r.ok));
}

#[test]
fn map_collect_turns_failure_into_failed() {
    let failed = map_collect(CollectList::<ProcessInfo>::unavailable("采集不可用"));
    assert!(matches!(failed.status, PlatformCallStatus::Failed));
    assert_eq!(failed.message, "采集不可用");
    assert!(failed.value.is_none(), "failed 不得携带数据");
}

#[test]
fn maintenance_rejects_unknown_action_without_running() {
    let r = run_maintenance("bogus".into());
    let res = r.value.expect("未知动作也要给出结构化结果");
    assert!(!res.ok);
    assert!(res.detail.contains("未知维护动作"));
    assert_eq!(res.freed_ram_gb, 0.0);
}

#[test]
fn maintenance_refuses_reentrance_while_locked() {
    let executor = MAINTENANCE_EXECUTOR.get_or_init(|| Mutex::new(MaintenanceExecutor::new()));
    let _held = executor.lock().expect("前置：应能持锁");
    let r = run_maintenance("trim_memory".into());
    let res = r.value.expect("重入也要给出结构化结果");
    assert!(!res.ok);
    assert!(res.detail.contains("进行中"));
}

#[test]
fn maintenance_runs_real_action_and_recovers_from_poison() {
    // 先污染锁：持锁线程 panic ⇒ 后续 run_maintenance 走 Poisoned 分支取回内部值。
    let _ = std::thread::spawn(|| {
        let _g = MAINTENANCE_EXECUTOR
            .get_or_init(|| Mutex::new(MaintenanceExecutor::new()))
            .lock()
            .expect("前置：应能持锁");
        panic!("poison");
    })
    .join();
    let r = run_maintenance("clean_junk".into());
    let res = r.value.expect("应返回维护结果");
    assert_eq!(res.action, "clean_junk");
    assert!(res.freed_disk_gb >= 0.0);
}
