//! 进程模块单测：真实只读枚举 + 非法/受保护 PID 的拒绝路径。
//! ⚠️ 禁止用「本进程 PID」验证终止（会自杀），一律用不存在或受保护的 PID。

use super::{end_process, is_protected_pid, list_processes, query_process_name};

#[test]
fn list_processes_returns_real_snapshot() {
    let r = list_processes();
    assert!(r.ok, "进程枚举应成功：{}", r.message);
    assert!(!r.items.is_empty(), "真实机器至少有若干进程");
    assert!(r.message.starts_with("本机真实进程：共 "));
    assert!(r.items.iter().any(|p| !p.name.is_empty()));
}

#[test]
fn query_process_name_rejects_out_of_range_pid() {
    for pid in [0, -1, u32::MAX as i64 + 1, i64::MAX] {
        let q = query_process_name(pid);
        assert_eq!(q.pid, pid);
        assert!(q.name.is_empty(), "越界 PID 不得返回名称：{pid}");
    }
}

#[test]
fn query_process_name_resolves_self_and_misses_absent_pid() {
    let me = std::process::id() as i64;
    let selfq = query_process_name(me);
    assert_eq!(selfq.pid, me);
    assert!(!selfq.name.is_empty(), "本进程必须能解析出镜像名");

    let absent = query_process_name(4_294_967_294);
    assert!(
        absent.name.is_empty(),
        "不存在的 PID 应返回空名（fail-closed）"
    );
}

#[test]
fn end_process_rejects_invalid_and_protected_pids() {
    let invalid = end_process(0, None).expect("非法 PID 以 Ok{ok:false} 回报");
    assert!(!invalid.ok);
    assert!(invalid.message.contains("非法 PID"));

    let overflow = end_process(u32::MAX as i64 + 1, None).expect("越界 PID 以 Ok{ok:false} 回报");
    assert!(!overflow.ok);

    let protected = end_process(4, Some("System".into())).expect("受保护进程以 Ok{ok:false} 回报");
    assert!(!protected.ok, "系统进程必须被拒绝");
}

#[test]
fn end_process_on_absent_pid_fails_instead_of_lying() {
    let r = end_process(4_294_967_294, None).expect("不存在的 PID 不应 panic");
    assert!(!r.ok);
    assert!(!r.message.is_empty(), "必须给出失败原因");
}

#[test]
fn protected_pid_rules_cover_system_range_and_lookup() {
    assert!(is_protected_pid(0).unwrap(), "PID 0 受保护");
    assert!(is_protected_pid(4).unwrap(), "系统进程受保护");
    // 任意高位 PID：要么命中白名单，要么查无此进程 ⇒ 均为 false。
    assert!(!is_protected_pid(u32::MAX - 1).unwrap_or(false));
}
