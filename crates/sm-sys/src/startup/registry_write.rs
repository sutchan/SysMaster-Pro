//! crates/sm-sys/src/startup/registry_write.rs v1.8.187
//!
//! 自启项 · 注册表 Run 键**写侧策略**（`reg:` 开关）：禁用 = 备份后删除，
//! 启用 = 从备份键还原。读写原语见 [`reg_io`]，来源 hive 定义见 [`run_hive`]。
//!
//! ⚠️ v1.8.186（第 28 轮审查 C-4）修复**跨 hive 误删导致的数据丢失**：
//! 旧实现禁用时先取「首个非空值」备份（该读取恒定走 HKLM，见读侧说明），
//! 随后把 HKCU/HKLM/Wow6432Node **三处 Run 的同名值一并删除**。后果：
//! - 禁用 HKCU 项时，备份进备份键的是 **HKLM 同名值的路径**（HKLM 无同名值时直接
//!   报错、根本禁不掉）；而 HKCU 里真正的启动命令已被删除 ⇒ **还原时恢复成另一个程序**；
//! - 三处存在同名值时，一次禁用连带删掉另外两个 hive 的启动项。
//!
//! 现改为：id 形如 `reg:<TAG>\<name>`（TAG ∈ HKCU/HKLM/HKLM64），
//! **按来源 hive 精确定位**，只备份与删除该 hive 的那一个值。
//!
//! v1.8.225：禁用分支改为在指定 hive 读取（旧实现跨 hive 取首个命中后过滤，
//! 同名项存在于其他 hive 时会造成「本 hive 明明有却报找不到」）。

use super::reg_io::{delete_value, set_string_value};
use super::registry::read_run_value_in_hive;
use super::run_hive::RunHive;
use windows::core::PCWSTR;
use windows::Win32::System::Registry::{RegCloseKey, RegOpenKeyExW, RegQueryValueExW};
use windows::Win32::System::Registry::{HKEY, HKEY_CURRENT_USER, KEY_READ};

use super::wide;

/// 备份键（禁用项的落脚点；值名带 hive TAG，可逆）。
const BACKUP_KEY: &str = "SOFTWARE\\SysMaster\\DisabledStartup";

/// `reg:` 开关：启用=从备份键还原到**原 hive**；禁用=备份后删除**原 hive** 的那一个值。
///
/// 入参 `id` 形如 `HKCU\SomeApp`（TAG 由枚举侧写入，见 `registry_run_items`）。
pub(super) fn toggle_registry_run(id: &str, enabled: bool) -> Result<String, String> {
    let (hive, name) = split_run_id(id)?;
    let root = hive.root_key();
    if enabled {
        // 从备份键读回（值名为 `TAG\原始名`）。
        let data = read_backup(hive, &name).ok_or("备份中无此自启项（可能未被本工具禁用过）")?;
        if !set_string_value(root, hive.run_subkey(), &name, &data) {
            return Err("写回 Run 失败".into());
        }
        delete_value(
            HKEY_CURRENT_USER,
            BACKUP_KEY,
            &backup_value_name(hive, &name),
        );
        Ok("ok".into())
    } else {
        // 读取该 hive 现有值 → 写入备份键 → 仅删除该 hive 的这个值。
        // 必须按指定 hive 精确读取：旧实现取「首个命中的 hive」再过滤，
        // 当另一个 hive 存在同名值时会把本 hive 的合法项误判为不存在。
        let data = read_run_value_in_hive(hive, &name).ok_or("未在该来源 Run 键中找到此自启项")?;
        if !set_string_value(
            HKEY_CURRENT_USER,
            BACKUP_KEY,
            &backup_value_name(hive, &name),
            &data,
        ) {
            return Err("写入备份失败".into());
        }
        if !delete_value(root, hive.run_subkey(), &name) {
            // 删除失败 ⇒ 回滚备份，避免备份键残留孤儿项（下次启用会还原出一个已不存在的项）。
            delete_value(
                HKEY_CURRENT_USER,
                BACKUP_KEY,
                &backup_value_name(hive, &name),
            );
            return Err("删除 Run 值失败（已回滚备份）".into());
        }
        Ok("ok".into())
    }
}

/// 解析 `reg:` id：`HKCU\SomeApp` → `(RunHive, "SomeApp")`。
fn split_run_id(id: &str) -> Result<(RunHive, String), String> {
    let (tag, name) = id.split_once('\\').ok_or("自启项 id 缺少 hive 前缀")?;
    let hive = RunHive::from_tag(tag).ok_or("未知 hive 前缀")?;
    if name.is_empty() {
        return Err("自启项名为空".into());
    }
    Ok((hive, name.to_string()))
}

/// 备份键中的值名：`TAG\原始名`（TAG 使备份可逆，且同名项跨 hive 不冲突）。
fn backup_value_name(hive: RunHive, name: &str) -> String {
    format!("{}\\{name}", hive.tag())
}

/// 从备份键读取指定 hive 的备份值。
fn read_backup(hive: RunHive, name: &str) -> Option<String> {
    read_string_value(
        HKEY_CURRENT_USER,
        BACKUP_KEY,
        &backup_value_name(hive, name),
    )
}

/// 读字符串值（REG_SZ）；去掉宽字符尾部 NUL。
fn read_string_value(hive: HKEY, sub: &str, value: &str) -> Option<String> {
    let mut key = HKEY::default();
    if unsafe {
        RegOpenKeyExW(
            hive,
            PCWSTR::from_raw(wide(sub).as_ptr()),
            None,
            KEY_READ,
            &mut key,
        )
    }
    .is_err()
    {
        return None;
    }
    let mut buf = [0u16; 2048];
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
    unsafe {
        let _ = RegCloseKey(key);
    };
    if r.is_err() {
        return None;
    }
    let chars = (len as usize / 2).min(buf.len());
    Some(
        String::from_utf16_lossy(&buf[..chars])
            .trim_end_matches('\0')
            .to_string(),
    )
}

// ⚠️ 本测试模块依赖 `run_hive`（native 门控的 windows-rs 类型），须随 `native` 一起编译；
// 默认 feature 下 `run_hive` 不存在 ⇒ 整模块排除，避免 `cargo test --workspace`（默认 feature）编译失败。
#[cfg(all(test, feature = "native"))]
mod tests {
    use super::super::run_hive::RunHive;
    use super::{backup_value_name, split_run_id};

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
}
