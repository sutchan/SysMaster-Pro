//! crates/sm-sys/src/startup/registry.rs v1.8.186
//!
//! 自启项 · 注册表 Run 键**读侧**（从 `startup/registry.rs` 二拆，200 行门禁）：
//! HKCU/HKLM（含 Wow6432Node）Run 值枚举、字符串/DWORD 读取。
//! 写侧（`reg:` 开关与值写回）见 `registry_write.rs`；来源 hive 定义见 `run_hive.rs`。
//!
//! ⚠️ v1.8.186（第 28 轮审查 C-4）修复**跨 hive 误删致数据丢失**：
//! 旧 `read_reg_run_value` 声明了三元组 `(hive, sub)` 却把 `hive` 丢弃
//! （写作 `for (_hive, sub) in keys`），而底层 `reg_string_in` 恒读 HKLM
//! ⇒「按 hive 区分来源」从未成立。写侧据此备份出错误路径后又三处齐删，
//! 禁用 HKCU 自启项会**永久删掉其真实启动命令、并在还原时写入另一个程序的路径**。
//! 现按 [`RunHive`] 精确读取；自启项 id 亦改为 `reg:<TAG>\<name>`，
//! 使同名项在三处 hive 下不再互相覆盖/去重吞条。

use sm_core::models::StartupItem;

use super::run_hive::{RunHive, RUN_HIVES};
use super::{utf16_to_string, wide};
use windows::core::{PCWSTR, PWSTR};
use windows::Win32::System::Registry::{
    RegCloseKey, RegEnumValueW, RegOpenKeyExW, RegQueryValueExW, HKEY, KEY_READ, REG_SZ,
    REG_VALUE_TYPE,
};

/// 枚举三处 Run 键的字符串值自启项。
pub(super) fn registry_run_items() -> Vec<StartupItem> {
    let mut out = Vec::new();
    for hive in RUN_HIVES {
        let mut key = HKEY::default();
        if unsafe {
            RegOpenKeyExW(
                hive.root_key(),
                PCWSTR::from_raw(wide(hive.run_subkey()).as_ptr()),
                None,
                KEY_READ,
                &mut key,
            )
        }
        .is_err()
        {
            continue;
        }
        let mut idx = 0u32;
        loop {
            let mut name_buf = [0u16; 512];
            let mut name_len = name_buf.len() as u32;
            let mut data_buf = [0u16; 1024];
            // RegEnumValueW 的 lpcbData 以**字节**计（lpcchValueName 才是字符数）。
            let mut data_len = (data_buf.len() * 2) as u32;
            let mut val_type = 0u32;
            let r = unsafe {
                RegEnumValueW(
                    key,
                    idx,
                    Some(PWSTR(name_buf.as_mut_ptr())),
                    &mut name_len,
                    None,
                    Some(&mut val_type),
                    Some(data_buf.as_mut_ptr() as *mut u8),
                    Some(&mut data_len),
                )
            };
            if r.is_err() {
                break;
            }
            idx += 1;
            if REG_VALUE_TYPE(val_type) != REG_SZ {
                continue;
            }
            let name = String::from_utf16_lossy(&name_buf[..name_len as usize]);
            let path = utf16_to_string(&data_buf, data_len);
            // ⚠️ v1.8.186（C-4）：id 必须**带 hive 前缀**，否则三处 Run 中的同名值
            // 会生成同一个 `reg:<name>` id ⇒ 列表去重时被吞掉一条，且开关无法定位来源 hive。
            out.push(StartupItem {
                id: format!("reg:{}\\{name}", hive.tag()),
                name,
                publisher: String::new(),
                path,
                item_type: "registry".into(),
                impact: "中".into(),
                boot_delay_seconds: 0.0,
                is_enabled: true,
            });
        }
        unsafe {
            let _ = RegCloseKey(key);
        };
    }
    out
}

/// 读 DWORD 值（如服务 `Start`）。
pub(super) fn read_dword(key: HKEY, value: &str) -> Option<u32> {
    let mut data: u32 = 0;
    let mut size = std::mem::size_of::<u32>() as u32;
    let r = unsafe {
        RegQueryValueExW(
            key,
            PCWSTR::from_raw(wide(value).as_ptr()),
            None,
            None,
            Some(&mut data as *mut u32 as *mut u8),
            Some(&mut size),
        )
    };
    if r.is_err() {
        None
    } else {
        Some(data)
    }
}

/// 读字符串值（如服务 `ImagePath`）。
pub(super) fn read_string(key: HKEY, value: &str) -> Option<String> {
    let mut buf = [0u16; 1024];
    // RegQueryValueExW 的 lpcbData 以**字节**计；buf 是 u16 数组，须乘 2。
    let mut len = (buf.len() * 2) as u32;
    let r = unsafe {
        RegQueryValueExW(
            key,
            PCWSTR::from_raw(wide(value).as_ptr()),
            None,
            None,
            Some(buf.as_mut_ptr() as *mut u8),
            Some(&mut len),
        )
    };
    if r.is_err() {
        None
    } else {
        Some(utf16_to_string(&buf, len))
    }
}

/// 按来源 hive 精确读取 Run 值；返回 `(hive, 值)`。
///
/// 逐个 hive 真正打开对应根键读取。旧实现 [`read_reg_run_value`] 虽声明了
/// `(hive, sub)` 却丢弃 `hive`（`for (_hive, sub) in keys`），底层恒读 HKLM，
/// 该缺陷被写侧放大为数据丢失（详见文件头 C-4 说明），故本函数取代它。
pub(super) fn read_run_value_with_hive(name: &str) -> Option<(RunHive, String)> {
    for hive in RUN_HIVES {
        let mut key = HKEY::default();
        if unsafe {
            RegOpenKeyExW(
                hive.root_key(),
                PCWSTR::from_raw(wide(hive.run_subkey()).as_ptr()),
                None,
                KEY_READ,
                &mut key,
            )
        }
        .is_err()
        {
            continue;
        }
        let v = read_string(key, name);
        unsafe {
            let _ = RegCloseKey(key);
        };
        if let Some(s) = v {
            let s = s.trim_end_matches('\0').to_string();
            if !s.is_empty() {
                return Some((hive, s));
            }
        }
    }
    None
}
