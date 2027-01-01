//! PR-15：系统层安全边界回归；测试不终止真实进程、不改注册表。

use sm_sys::probe_network_latency;

#[test]
fn sec001_ping_rejects_shell_metacharacters_and_options() {
    for target in ["", "-n", "host;whoami", "$(calc)", "a b", "host\n"] {
        assert!(
            probe_network_latency(target.into()).is_err(),
            "accepted {target:?}"
        );
    }
}

#[test]
fn sec006_missing_expected_name_is_rejected_without_termination() {
    let result = sm_sys::end_process(0, None).expect("invalid PID is a business rejection");
    assert!(!result.ok);
}

#[cfg(feature = "native")]
#[test]
fn sec006_invalid_and_protected_pids_never_terminate() {
    for pid in [0, -1, 4] {
        let result = sm_sys::end_process(pid, Some("explorer.exe".into())).expect("rejection");
        assert!(!result.ok);
    }
}
