//! 注册表只读辅助单测（Windows 上恒可用；不写任何键值）。

use super::{reg_string, reg_string_in, subkey_names};

#[test]
fn reg_string_reads_cpu_name_from_hklm() {
    let cpu = reg_string(
        "HARDWARE\\DESCRIPTION\\System\\CentralProcessor\\0",
        "ProcessorNameString",
    );
    let cpu = cpu.expect("HKLM 处理器注册表应可读");
    assert!(!cpu.trim().is_empty(), "CPU 名称不应为空");
}

#[test]
fn reg_string_in_missing_key_returns_none() {
    assert!(reg_string("SOFTWARE\\SysMaster-Pro\\__absent__", "X").is_none());
    assert!(reg_string_in("SOFTWARE\\SysMaster-Pro\\__absent__", "", "X").is_none());
    assert!(reg_string_in("SOFTWARE\\SysMaster-Pro\\__absent__", "deeper", "X").is_none());
}

#[test]
fn subkey_names_lists_processor_instances() {
    let names = subkey_names("HARDWARE\\DESCRIPTION\\System\\CentralProcessor")
        .expect("处理器子键应可枚举");
    assert!(names.iter().any(|n| n == "0"), "应含 0 号实例：{names:?}");
}

#[test]
fn subkey_names_missing_key_returns_none() {
    assert!(subkey_names("SOFTWARE\\SysMaster-Pro\\__absent__").is_none());
}
