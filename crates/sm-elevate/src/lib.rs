//! crates/sm-elevate/src/lib.rs v1.8.178
//!
//! SysMaster-Pro **提权代理**：Rust 重写现有 `windows/elevated_helper/`（C++ 子项目）。
//!
//! 契约（tasks M-12，须与 Dart 侧 `elevated_channel.dart` 保持兼容）：
//! - 仅暴露**白名单 op**（五类），参数严格校验，拒绝任意命令（消除注入面，对齐 SEC-001~010）。
//! - 一次性 token 握手（防重放/越权）。
//! - 主程序侧保持 `asInvoker` 最小权限，仅在必要时经 `runas` 拉起本代理。
//!
//! 阶段归属：骨架由 M-01 建立；**原生接线（M-12）第 13 轮实写**：纯逻辑（白名单 /
//! 参数校验 / token 握手）可本地 `cargo test` 验证；`runas` 拉起与宿主 `--elevated`
//! 处理模式为 🟡 待 CI（宿主尚未实现 `--elevated` 分发，故当前返回未接线提示）。
//!
//! ⚠️ 未经本机编译（缺 Windows SDK），windows 签名以 CI 为准（tasks.md §0.3）。

/// crate 名占位常量（M-01 骨架锚点）。
pub const CRATE_NAME: &str = "sm-elevate";

use serde::{Deserialize, Serialize};

/// 五类白名单提权操作（对齐 Dart `elevated_channel.dart` + Windows C++ elevated_helper）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum WhitelistedOp {
    /// 垃圾清理（回收站软删）。
    CleanJunk,
    /// 内存整理（EmptyWorkingSet）。
    TrimMemory,
    /// 禁用/启用启动项。
    DisableStartupItem,
    /// 删除白名单内文件。
    DeleteFile,
    /// 设置服务启动类型（0=禁用 / 1=自动）。
    SetServiceStart,
}

impl WhitelistedOp {
    pub fn as_str(&self) -> &'static str {
        match self {
            WhitelistedOp::CleanJunk => "clean_junk",
            WhitelistedOp::TrimMemory => "trim_memory",
            WhitelistedOp::DisableStartupItem => "disable_startup_item",
            WhitelistedOp::DeleteFile => "delete_file",
            WhitelistedOp::SetServiceStart => "set_service_start",
        }
    }

    pub fn from_str(s: &str) -> Option<Self> {
        match s {
            "clean_junk" => Some(WhitelistedOp::CleanJunk),
            "trim_memory" => Some(WhitelistedOp::TrimMemory),
            "disable_startup_item" => Some(WhitelistedOp::DisableStartupItem),
            "delete_file" => Some(WhitelistedOp::DeleteFile),
            "set_service_start" => Some(WhitelistedOp::SetServiceStart),
            _ => None,
        }
    }
}

/// 删除/清理白名单根目录（与 M-09 软删白名单一致；越界路径一律拒绝）。
pub const ALLOWED_PATH_PREFIXES: &[&str] =
    &["%TEMP%", "%WINDIR%\\Temp", "%SYSTEMDRIVE%\\Windows\\Temp"];

/// 严格校验提权参数：拒绝任意命令、越界路径、非法服务名（消除注入面，对齐 SEC-001~010）。
pub fn validate_args(op: WhitelistedOp, args: &[String]) -> Result<(), String> {
    match op {
        WhitelistedOp::CleanJunk | WhitelistedOp::TrimMemory => {
            if !args.is_empty() {
                return Err(format!("{:?} 不接受参数", op));
            }
            Ok(())
        }
        WhitelistedOp::DisableStartupItem => {
            if args.len() != 1 {
                return Err("DisableStartupItem 需要 1 个自启项 id".into());
            }
            Ok(())
        }
        WhitelistedOp::DeleteFile => {
            if args.len() != 1 {
                return Err("DeleteFile 需要 1 个路径参数".into());
            }
            ensure_whitelisted_path(&args[0])
        }
        WhitelistedOp::SetServiceStart => {
            if args.len() != 2 {
                return Err("SetServiceStart 需要 <服务名> <0|1>".into());
            }
            ensure_service_name(&args[0])?;
            ensure_zero_or_one(&args[1])
        }
    }
}

fn ensure_whitelisted_path(p: &str) -> Result<(), String> {
    if p.contains("..") {
        return Err("路径含遍历片段（..），拒绝".into());
    }
    // 展开 %VAR% 前缀后须落在白名单目录下。
    let expanded = expand_env(p);
    let allowed = ALLOWED_PATH_PREFIXES.iter().any(|pre| {
        let pre = expand_env(pre);
        // ⚠️ v1.8.178（第 22 轮审查 S-2·安全）：旧实现是裸 `starts_with`，
        // 会把 `...\TempEvil\x` 误判为 `...\Temp` 之内（目录名同前缀即可越界），
        // 违反「白名单按名称精确匹配、不得用前缀/子串匹配」的安全边界铁律。
        // 现追加分隔符边界校验：命中前缀后，下一个字符必须是分隔符或字符串结束。
        if !expanded.starts_with(&pre) {
            return false;
        }
        match expanded.as_bytes().get(pre.len()) {
            None => true,
            Some(&c) => c == b'\\' || c == b'/',
        }
    });
    if !allowed {
        return Err(format!("路径越出白名单：{p}"));
    }
    Ok(())
}

fn ensure_service_name(s: &str) -> Result<(), String> {
    if !s
        .chars()
        .all(|c| c.is_ascii_alphanumeric() || c == '-' || c == '_')
    {
        return Err(format!("非法服务名：{s}"));
    }
    Ok(())
}

fn ensure_zero_or_one(s: &str) -> Result<(), String> {
    if s != "0" && s != "1" {
        return Err(format!("仅允许 0/1，收到：{s}"));
    }
    Ok(())
}

fn expand_env(s: &str) -> String {
    // ⚠️ v1.8.178（第 22 轮审查 S-3）：原实现解构出 `val` 却从不使用，
    // 构成 `unused_variables` 告警 ⇒ `cargo clippy -- -D warnings` 直接失败（CI 红）。
    // 且那几个硬编码回退值（`C:\Users\Admin\...`）从未参与判断，属误导性死数据——
    // 白名单必须依赖**真实环境变量**，取不到就应拒绝而非用臆测默认值放行。
    let mut out = s.to_string();
    for var in ["TEMP", "WINDIR", "SYSTEMDRIVE"] {
        if let Ok(v) = std::env::var(var) {
            out = out.replace(&format!("%{var}%"), &v);
        }
    }
    out
}

/// 一次性 token 握手载荷（防重放/越权）。
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ElevationToken(pub String);

/// 签发一次性 token（nonce：时间戳 + 进程号，非密码学强度，够防简单重放）。
pub fn issue_token() -> ElevationToken {
    use std::time::{SystemTime, UNIX_EPOCH};
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_nanos())
        .unwrap_or(0);
    let pid = std::process::id();
    ElevationToken(format!("{nanos:x}-{pid:x}"))
}

impl ElevationToken {
    /// 校验传入 token 与签发一致（一次性：校验后调用方应作废）。
    pub fn verify(&self, provided: &str) -> bool {
        self.0 == provided
    }
}

/// 经 `runas` 拉起本代理执行白名单 op（M-12 原生接线，feature=native）。
///
/// 当前返回「未接线」提示：宿主侧尚未实现 `--elevated` 分发模式（需在 `main.rs`
/// 解析 argv 并把 op 交给 `sm-sys` 对应实采函数）。结构（白名单/校验/token）已齐备，
/// 仅 `runas` 拉起 + 宿主处理模式为 🟡 待 CI 接线。
pub fn run_elevated(
    op: WhitelistedOp,
    token: &ElevationToken,
    args: &[String],
) -> Result<String, String> {
    validate_args(op, args)?;
    #[cfg(feature = "native")]
    {
        spawn_elevated_native(op, token, args)
    }
    #[cfg(not(feature = "native"))]
    {
        let _ = (op, token, args);
        Err("native 提权未启用（feature=native 未开启）".into())
    }
}

#[cfg(feature = "native")]
fn spawn_elevated_native(
    op: WhitelistedOp,
    token: &ElevationToken,
    args: &[String],
) -> Result<String, String> {
    // ⚠️ 宿主 --elevated 分发模式尚未实现：本函数占位返回未接线提示，
    // 不真正发起 `runas`。待宿主在 `main.rs` 解析 `--elevated <op> <token> <args>` 并
    // 转发给 `sm-sys` 对应实采函数后，这里改为 `ShellExecuteExW(verb="runas")` 拉起自身。
    let _ = (op, token, args);
    Err("宿主尚未实现 --elevated 分发模式：runas 拉起待接线（M-12 🟡 待 CI）".into())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn whitelisted_op_roundtrip() {
        for op in [
            WhitelistedOp::CleanJunk,
            WhitelistedOp::TrimMemory,
            WhitelistedOp::DisableStartupItem,
            WhitelistedOp::DeleteFile,
            WhitelistedOp::SetServiceStart,
        ] {
            assert_eq!(WhitelistedOp::from_str(op.as_str()), Some(op));
        }
        assert_eq!(WhitelistedOp::from_str("bogus"), None);
    }

    #[test]
    fn validate_rejects_bad_args() {
        assert!(validate_args(WhitelistedOp::CleanJunk, &["x".into()]).is_err());
        assert!(validate_args(WhitelistedOp::DeleteFile, &[]).is_err());
        assert!(validate_args(
            WhitelistedOp::DeleteFile,
            &["C:\\Windows\\System32\\x".into()]
        )
        .is_err());
        assert!(validate_args(
            WhitelistedOp::SetServiceStart,
            &["svc!@#".into(), "1".into()]
        )
        .is_err());
        assert!(validate_args(
            WhitelistedOp::SetServiceStart,
            &["spooler".into(), "2".into()]
        )
        .is_err());
    }

    #[test]
    fn validate_allows_whitelisted() {
        assert!(validate_args(WhitelistedOp::TrimMemory, &[]).is_ok());
        assert!(validate_args(
            WhitelistedOp::SetServiceStart,
            &["spooler".into(), "1".into()]
        )
        .is_ok());
    }

    #[test]
    fn token_roundtrip() {
        let t = issue_token();
        assert!(t.verify(&t.0));
        assert!(!t.verify("forged"));
    }

    /// v1.8.178（S-2）：白名单前缀必须做分隔符边界校验。
    /// 仅当环境变量存在时才构造含真实前缀的用例（缺变量则跳过而非假绿）。
    #[test]
    fn whitelist_rejects_same_prefix_sibling_dir() {
        let Ok(temp) = std::env::var("TEMP") else {
            eprintln!("跳过：TEMP 未设置");
            return;
        };
        // 正例：白名单目录内的子路径应放行
        assert!(
            validate_args(WhitelistedOp::DeleteFile, &[format!("{temp}\\sub\\a.tmp")]).is_ok(),
            "白名单目录内子路径应放行"
        );
        // 反例：同前缀兄弟目录（TempEvil）必须拒绝——旧裸 starts_with 会误放行
        assert!(
            validate_args(WhitelistedOp::DeleteFile, &[format!("{temp}Evil\\a.tmp")]).is_err(),
            "同前缀兄弟目录必须拒绝（分隔符边界）"
        );
        // 反例：越界到 Windows 目录必须拒绝
        assert!(validate_args(
            WhitelistedOp::DeleteFile,
            &["C:\\Windows\\System32\\drivers\\etc\\hosts".into()]
        )
        .is_err());
    }
}
