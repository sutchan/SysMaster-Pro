//! 读侧单测：Run 键枚举的 id 形态与 hive 精确读取、服务值读取（全部只读或临时值）。

use super::{read_dword, read_run_value_in_hive, read_string, registry_run_items};
use crate::startup::reg_io::{delete_value, set_string_value};
use crate::startup::run_hive::RunHive;
use windows::core::PCWSTR;
use windows::Win32::System::Registry::{
    RegCloseKey, RegOpenKeyExW, RegSetValueExW, HKEY, HKEY_CURRENT_USER, HKEY_LOCAL_MACHINE,
    KEY_READ, KEY_WRITE, REG_SZ,
};

fn open(root: HKEY, sub: &str) -> Option<HKEY> {
    let mut key = HKEY::default();
    let wide: Vec<u16> = sub.encode_utf16().chain(Some(0)).collect();
    unsafe {
        RegOpenKeyExW(
            root,
            PCWSTR::from_raw(wide.as_ptr()),
            None,
            KEY_READ,
            &mut key,
        )
    }
    .is_ok()
    .then_some(key)
}

#[test]
fn run_items_carry_hive_scoped_ids() {
    let items = registry_run_items();
    for it in &items {
        assert_eq!(it.item_type, "registry");
        assert!(it.id.starts_with("reg:"), "id 必须带 reg: 前缀：{}", it.id);
        let (tag, name) = it.id["reg:".len()..]
            .split_once('\\')
            .expect("id 必须含 hive\\name");
        assert!(
            matches!(tag, "HKCU" | "HKLM" | "HKLM64"),
            "未知 hive：{tag}"
        );
        assert_eq!(name, it.name);
        assert!(it.is_enabled);
    }
    let mut ids: Vec<_> = items.iter().map(|i| i.id.clone()).collect();
    let n = ids.len();
    ids.sort();
    ids.dedup();
    assert_eq!(ids.len(), n, "id 必须全局唯一（跨 hive 同名不得吞条）");
}

/// 与 `reg_io::set_string_value` 同路径写值，但把 Win32 错误码带出来（仅测试诊断用）。
/// 共享的 `HKCU\...\Run` 会被同 crate 多个用例并发增删值，偶发失败时必须有错误码，
/// 否则只剩一句「写不进去」无法判断是实现缺陷还是并发竞争。
fn write_probe(sub: &str, name: &str, data: &str) -> windows::Win32::Foundation::WIN32_ERROR {
    let mut key = HKEY::default();
    let sub_w: Vec<u16> = sub.encode_utf16().chain(Some(0)).collect();
    let r = unsafe {
        RegOpenKeyExW(
            HKEY_CURRENT_USER,
            PCWSTR::from_raw(sub_w.as_ptr()),
            None,
            KEY_WRITE,
            &mut key,
        )
    };
    if r.is_err() {
        return r;
    }
    let name_w: Vec<u16> = name.encode_utf16().chain(Some(0)).collect();
    let data_w: Vec<u16> = data.encode_utf16().chain(Some(0)).collect();
    let bytes: &[u8] =
        unsafe { std::slice::from_raw_parts(data_w.as_ptr() as *const u8, data_w.len() * 2) };
    let r = unsafe {
        RegSetValueExW(
            key,
            PCWSTR::from_raw(name_w.as_ptr()),
            None,
            REG_SZ,
            Some(bytes),
        )
    };
    unsafe {
        let _ = RegCloseKey(key);
    };
    r
}

#[test]
fn read_run_value_in_hive_is_hive_exact() {
    let name = format!("SysMasterTestCoverage-{}-hive", std::process::id());
    let run = RunHive::CurrentUser.run_subkey().to_string();
    delete_value(HKEY_CURRENT_USER, &run, &name);
    assert!(read_run_value_in_hive(RunHive::CurrentUser, &name).is_none());
    // 并发用例会同时增删 Run 下的其他值，写入偶发失败 ⇒ 重试 5 次；仍失败再带错误码断言。
    let mut ok = set_string_value(HKEY_CURRENT_USER, &run, &name, "C:\\fake.exe");
    for _ in 0..4 {
        if ok {
            break;
        }
        std::thread::sleep(std::time::Duration::from_millis(120));
        ok = set_string_value(HKEY_CURRENT_USER, &run, &name, "C:\\fake.exe");
    }
    assert!(
        ok,
        "前置：需能写入 HKCU Run（重试 5 次仍失败，末次错误码 {:#x}）",
        write_probe(&run, &name, "C:\\fake.exe").0
    );
    assert_eq!(
        read_run_value_in_hive(RunHive::CurrentUser, &name).as_deref(),
        Some("C:\\fake.exe")
    );
    // 同名值只存在于 HKCU ⇒ 从 HKLM 读必须落空（这正是 v1.8.186 修的跨 hive 误判）。
    assert!(read_run_value_in_hive(RunHive::LocalMachine, &name).is_none());
    delete_value(HKEY_CURRENT_USER, &run, &name);
}

#[test]
fn service_value_readers_handle_real_and_absent_values() {
    let sub = "SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion";
    let key = open(HKEY_LOCAL_MACHINE, sub).expect("应能只读打开 CurrentVersion");
    let dword = read_dword(key, "CurrentMajorVersionNumber");
    assert!(dword.is_some(), "系统版本 DWORD 应可读");
    assert!(read_string(key, "ProductName").is_some_and(|s| !s.is_empty()));
    assert!(read_dword(key, "NoSuchValue-9f3c").is_none());
    assert!(read_string(key, "NoSuchValue-9f3c").is_none());
    unsafe {
        let _ = RegCloseKey(key);
    };
}
