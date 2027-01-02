//! 写侧策略单测：id 解析 + 真实 HKCU Run 键上的禁用/启用往返。
//! 所有写入均落在 `SysMasterTestCoverage*` 前缀的临时值上，用例结束即删除。

use super::super::reg_io::{delete_value, set_string_value};
use super::super::run_hive::RunHive;
use super::super::wide;
use super::{backup_value_name, read_backup, split_run_id, toggle_registry_run};
use windows::core::PCWSTR;
use windows::Win32::System::Registry::{
    RegCloseKey, RegCreateKeyExW, RegOpenKeyExW, HKEY, HKEY_CURRENT_USER, KEY_ALL_ACCESS,
    KEY_SET_VALUE, REG_OPTION_NON_VOLATILE,
};

const RUN: &str = "Software\\Microsoft\\Windows\\CurrentVersion\\Run";

/// CI 上备份键可能从未被创建：写侧测试必须先把目录键建好（生产侧由首次禁用时创建）。
fn ensure_backup_key() {
    let mut key = HKEY::default();
    let sub = super::BACKUP_KEY;
    let r = unsafe {
        RegCreateKeyExW(
            HKEY_CURRENT_USER,
            PCWSTR::from_raw(wide(sub).as_ptr()),
            None,
            PCWSTR::null(),
            REG_OPTION_NON_VOLATILE,
            KEY_ALL_ACCESS,
            None,
            &mut key,
            None,
        )
    };
    assert!(r.is_ok(), "前置：需能创建备份键");
    unsafe {
        let _ = RegCloseKey(key);
    };
}

fn ensure_run_key() {
    let mut key = HKEY::default();
    let r = unsafe {
        RegOpenKeyExW(
            HKEY_CURRENT_USER,
            PCWSTR::from_raw(wide(RUN).as_ptr()),
            None,
            KEY_SET_VALUE,
            &mut key,
        )
    };
    if r.is_ok() {
        unsafe {
            let _ = RegCloseKey(key);
        };
        return;
    }
    let mut created = HKEY::default();
    let r = unsafe {
        RegCreateKeyExW(
            HKEY_CURRENT_USER,
            PCWSTR::from_raw(wide(RUN).as_ptr()),
            None,
            PCWSTR::null(),
            REG_OPTION_NON_VOLATILE,
            KEY_ALL_ACCESS,
            None,
            &mut created,
            None,
        )
    };
    assert!(r.is_ok(), "前置：需能创建 HKCU Run 键");
    unsafe {
        let _ = RegCloseKey(created);
    };
}

fn scratch(tag: &str) -> String {
    format!("SysMasterTestCoverage-{}-{tag}", std::process::id())
}

fn cleanup(hive: RunHive, name: &str) {
    let _ = delete_value(hive.root_key(), hive.run_subkey(), name);
    let _ = delete_value(
        HKEY_CURRENT_USER,
        super::BACKUP_KEY,
        &backup_value_name(hive, name),
    );
}

#[test]
fn splits_hive_prefixed_id() {
    let (hive, name) = split_run_id("HKCU\\SomeApp").unwrap();
    assert_eq!(hive, RunHive::CurrentUser);
    assert_eq!(name, "SomeApp");
    assert_eq!(
        split_run_id("HKLM64\\Other").unwrap(),
        (RunHive::LocalMachineWow6432, "Other".to_string())
    );
}

#[test]
fn keeps_backslashes_inside_value_name() {
    // 名称本身可能含 `\`（少见但合法）⇒ 只按第一个分隔符切分。
    let (hive, name) = split_run_id("HKLM\\Dir\\App.exe").unwrap();
    assert_eq!(hive, RunHive::LocalMachine);
    assert_eq!(name, "Dir\\App.exe");
}

#[test]
fn rejects_malformed_id() {
    assert!(split_run_id("NoPrefix").is_err());
    assert!(split_run_id("BOGUS\\App").is_err());
    assert!(split_run_id("HKCU\\").is_err());
}

#[test]
fn backup_value_name_is_hive_scoped() {
    assert_eq!(backup_value_name(RunHive::CurrentUser, "App"), "HKCU\\App");
    // 跨 hive 同名项的备份键值名必须不同，否则互相覆盖。
    assert_ne!(
        backup_value_name(RunHive::CurrentUser, "App"),
        backup_value_name(RunHive::LocalMachine, "App")
    );
}

#[test]
fn disable_then_enable_restores_same_hive_value() {
    ensure_backup_key();
    ensure_run_key();
    let name = scratch("roundtrip");
    cleanup(RunHive::CurrentUser, &name);
    let cmd = "C:\\Windows\\System32\\cmd.exe /c exit 0";
    assert!(
        set_string_value(HKEY_CURRENT_USER, RUN, &name, cmd),
        "前置：需能写入 HKCU Run"
    );

    let disabled = toggle_registry_run(&format!("HKCU\\{name}"), false).expect("禁用应成功");
    assert_eq!(disabled, "ok");
    assert_eq!(
        read_backup(RunHive::CurrentUser, &name).as_deref(),
        Some(cmd),
        "禁用必须把本 hive 的命令原样备份"
    );

    let enabled = toggle_registry_run(&format!("HKCU\\{name}"), true).expect("启用应成功");
    assert_eq!(enabled, "ok");
    assert!(
        read_backup(RunHive::CurrentUser, &name).is_none(),
        "还原后备份应清空"
    );
    cleanup(RunHive::CurrentUser, &name);
}

#[test]
fn disable_and_enable_report_missing_targets() {
    let name = scratch("missing");
    cleanup(RunHive::CurrentUser, &name);
    let err = toggle_registry_run(&format!("HKCU\\{name}"), false).unwrap_err();
    assert!(err.contains("未在该来源 Run 键中找到"), "实际：{err}");
    let err = toggle_registry_run(&format!("HKCU\\{name}"), true).unwrap_err();
    assert!(err.contains("备份中无此自启项"), "实际：{err}");
    assert!(toggle_registry_run("HKCU\\", false).is_err());
}

#[test]
fn read_backup_tolerates_absent_key_and_wrong_hive_prefix() {
    ensure_backup_key();
    ensure_run_key();
    assert!(read_backup(RunHive::CurrentUser, &scratch("none")).is_none());
    let name = scratch("wronghive");
    cleanup(RunHive::CurrentUser, &name);
    set_string_value(HKEY_CURRENT_USER, RUN, &name, "x.exe");
    // 备份落在 HKCU 前缀下 ⇒ 以 HKLM 归类去读必然落空。
    assert!(toggle_registry_run(&format!("HKCU\\{name}"), false).is_ok());
    assert!(read_backup(RunHive::LocalMachine, &name).is_none());
    cleanup(RunHive::CurrentUser, &name);
}
