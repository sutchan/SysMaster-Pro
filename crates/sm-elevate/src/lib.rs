//! crates/sm-elevate/src/lib.rs v1.8.170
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
pub const ALLOWED_PATH_PREFIXES: &[&str] = &[
    "%TEMP%",
    "%WINDIR%\\Temp",
    "%SYSTEMDRIVE%\\Windows\\Temp",
];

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
        expanded.starts_with(&pre)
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
    let mut out = s.to_string();
    for (var, val) in [("TEMP", "C:\\Users\\Admin\\AppData\\Local\\Temp"), ("WINDIR", "C:\\Windows"), ("SYSTEMDRIVE", "C:")] {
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
        assert!(validate_args(WhitelistedOp::DeleteFile, &["C:\\Windows\\System32\\x".into()]).is_err());
        assert!(validate_args(WhitelistedOp::SetServiceStart, &["svc!@#".into(), "1".into()]).is_err());
        assert!(validate_args(WhitelistedOp::SetServiceStart, &["spooler".into(), "2".into()]).is_err());
    }

    #[test]
    fn validate_allows_whitelisted() {
        assert!(validate_args(WhitelistedOp::TrimMemory, &[]).is_ok());
        assert!(validate_args(WhitelistedOp::SetServiceStart, &["spooler".into(), "1".into()]).is_ok());
    }

    #[test]
    fn token_roundtrip() {
        let t = issue_token();
        assert!(t.verify(&t.0));
        assert!(!t.verify("forged"));
    }
}
