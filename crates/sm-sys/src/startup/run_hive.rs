//! crates/sm-sys/src/startup/run_hive.rs v1.8.186
//!
//! 自启项 · Run 键**来源 hive** 定义（v1.8.186 第 28 轮审查 C-4 抽出）。
//!
//! 背景：注册表三处 Run 键（HKCU / HKLM / HKLM\WOW6432Node）里**可以存在同名值**，
//! 而早期实现把 hive 维度丢掉了（读侧恒读 HKLM、写侧三处齐删），
//! 导致「禁用 HKCU 自启项 ⇒ 备份的是 HKLM 同名值 ⇒ 还原成另一个程序」的数据丢失。
//! 本模块把「来源」提升为一等类型：可比较、可序列化进 id、可逆映射回备份键，
//! 使读写两侧都能**精确定位到唯一那一个值**。

use windows::Win32::System::Registry::{HKEY, HKEY_CURRENT_USER, HKEY_LOCAL_MACHINE};

/// Run 键来源（用于精确读写，避免跨 hive 同名值互相覆盖）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum RunHive {
    /// HKCU `...\CurrentVersion\Run`。
    CurrentUser,
    /// HKLM `...\CurrentVersion\Run`。
    LocalMachine,
    /// HKLM `...\WOW6432Node\...\CurrentVersion\Run`。
    LocalMachineWow6432,
}

impl RunHive {
    /// 备份键 / 自启项 id 中的可逆前缀（含分隔符，避免与值名中的字符冲突）。
    pub(super) fn tag(self) -> &'static str {
        match self {
            RunHive::CurrentUser => "HKCU",
            RunHive::LocalMachine => "HKLM",
            RunHive::LocalMachineWow6432 => "HKLM64",
        }
    }

    /// 由前缀还原来源 hive（未知前缀返回 `None`，不得猜测放行）。
    pub(super) fn from_tag(tag: &str) -> Option<Self> {
        match tag {
            "HKCU" => Some(RunHive::CurrentUser),
            "HKLM" => Some(RunHive::LocalMachine),
            "HKLM64" => Some(RunHive::LocalMachineWow6432),
            _ => None,
        }
    }

    /// 该来源的 Run 子键路径。
    pub(super) fn run_subkey(self) -> &'static str {
        match self {
            RunHive::CurrentUser | RunHive::LocalMachine => {
                "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run"
            }
            RunHive::LocalMachineWow6432 => {
                "SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Run"
            }
        }
    }

    /// 该来源对应的注册表根键句柄。
    ///
    /// `Wow6432Node` 与普通 HKLM 共用 `HKEY_LOCAL_MACHINE`，差异体现在子键路径。
    pub(super) fn root_key(self) -> HKEY {
        match self {
            RunHive::CurrentUser => HKEY_CURRENT_USER,
            RunHive::LocalMachine | RunHive::LocalMachineWow6432 => HKEY_LOCAL_MACHINE,
        }
    }
}

/// 三处 Run 键（枚举与读写共用同一份来源定义，避免两处各写一份而漂移）。
pub(super) const RUN_HIVES: [RunHive; 3] = [
    RunHive::LocalMachine,
    RunHive::LocalMachineWow6432,
    RunHive::CurrentUser,
];

#[cfg(test)]
mod tests {
    use super::{RunHive, RUN_HIVES};

    #[test]
    fn tags_round_trip() {
        for h in RUN_HIVES {
            assert_eq!(RunHive::from_tag(h.tag()), Some(h));
        }
    }

    #[test]
    fn unknown_tag_is_rejected() {
        assert_eq!(RunHive::from_tag("HKLM32"), None);
        assert_eq!(RunHive::from_tag(""), None);
        assert_eq!(RunHive::from_tag("hklm"), None);
    }

    #[test]
    fn subkeys_are_distinct_per_hive() {
        // HKCU 与 HKLM 共用同一路径字符串但根键不同；HKLM64 路径必须不同。
        assert_ne!(
            RunHive::LocalMachine.run_subkey(),
            RunHive::LocalMachineWow6432.run_subkey()
        );
    }
}
