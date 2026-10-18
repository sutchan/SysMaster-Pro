//! crates/sm-elevate/src/token.rs v1.8.179
//!
//! 一次性 token 握手载荷（防重放/越权）。
//! 从原 `lib.rs` 拆分（v1.8.179，单一职责：一次性握手）。
//!
//! ⚠️ 当前实现为非密码学强度（时间戳纳秒 + pid），仅为简单重放防护；
//! 真正的 CSPRNG 替换见 tasks.md SEC-012（受 `--locked`+无工具链阻断，待 CI/工具链）。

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
