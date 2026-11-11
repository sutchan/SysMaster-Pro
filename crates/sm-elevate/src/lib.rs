//! crates/sm-elevate/src/lib.rs v1.8.188
//!
//! SysMaster-Pro **提权代理**：Rust 重写现有 `windows/elevated_helper/`（C++ 子项目）。
//!
//! 契约（tasks M-12，须与 Dart 侧 `elevated_channel.dart` 保持兼容）：
//! - 仅暴露**白名单 op**（五类），参数严格校验，拒绝任意命令（消除注入面，对齐 SEC-001~010）。
//! - 一次性 token 握手（防重放/越权）。
//! - 主程序侧保持 `asInvoker` 最小权限，仅在必要时经 `runas` 拉起本代理。
//!
//! 模块拆分（v1.8.179）：原单文件（290 行）按 ALLOWLIST 注释拆为
//! `ops.rs`（白名单 op）/ `validate.rs`（参数校验）/ `token.rs`（一次性握手），
//! 主文件仅保留编排与 `run_elevated` 接线，各模块单一职责、公共 API 不变。
//!
//! 阶段归属：骨架由 M-01 建立；**原生接线（M-12）第 13 轮实写**：纯逻辑（白名单 /
//! 参数校验 / token 握手）可本地 `cargo test` 验证；`runas` 拉起与宿主 `--elevated`
//! 处理模式为 🟡 待 CI（宿主尚未实现 `--elevated` 分发，故当前返回未接线提示）。
//!
//! ⚠️ 未经本机编译（缺 Windows SDK），windows 签名以 CI 为准（tasks.md §0.3）。

/// crate 名占位常量（M-01 骨架锚点）。
pub const CRATE_NAME: &str = "sm-elevate";

mod ops;
mod token;
mod validate;

pub use ops::*;
pub use token::*;
pub use validate::*;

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
            assert_eq!(WhitelistedOp::parse(op.as_str()), Some(op));
        }
        assert_eq!(WhitelistedOp::parse("bogus"), None);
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

    /// 覆盖 ensure_whitelisted_path 的遍历拒绝与「恰等于白名单目录」的拒绝。
    #[test]
    fn whitelist_rejects_traversal_and_exact_dir() {
        let Ok(temp) = std::env::var("TEMP") else {
            eprintln!("跳过：TEMP 未设置");
            return;
        };
        // `..` 遍历片段一律拒（即使最终仍在前缀内也不信）。
        assert!(validate_args(WhitelistedOp::DeleteFile, &[format!("{temp}\\..\\x")]).is_err());
        // 恰等于白名单目录本身必须拒绝：DeleteFile 会删掉整个 Temp 目录。
        assert!(validate_args(WhitelistedOp::DeleteFile, std::slice::from_ref(&temp)).is_err());
    }

    #[test]
    fn validate_rejects_empty_oversized_and_control_args() {
        assert!(validate_args(WhitelistedOp::SetServiceStart, &["".into(), "1".into()]).is_err());
        assert!(validate_args(WhitelistedOp::DisableStartupItem, &["".into()]).is_err());
        assert!(validate_args(
            WhitelistedOp::SetServiceStart,
            &["svc\0evil".into(), "1".into()]
        )
        .is_err());
        assert!(validate_args(WhitelistedOp::DisableStartupItem, &["x".repeat(1025)]).is_err());
    }

    #[test]
    fn run_elevated_rejects_bad_args_first() {
        // 参数非法 ⇒ 先被 validate_args 拒（覆盖 run_elevated 的校验短路，任何 feature 下一致）。
        let t = issue_token();
        assert!(run_elevated(WhitelistedOp::CleanJunk, &t, &["x".into()]).is_err());
    }

    #[test]
    fn run_elevated_reports_not_wired_without_native() {
        // 非 native 构建：合法参数 ⇒ 如实返回「未接线」而非谎报成功（覆盖 not(native) 分支）。
        #[cfg(not(feature = "native"))]
        {
            let t = issue_token();
            let r = run_elevated(WhitelistedOp::TrimMemory, &t, &[]);
            assert!(r.is_err());
            assert!(
                r.unwrap_err().contains("native"),
                "应如实提示 native 未启用"
            );
        }
    }
}
