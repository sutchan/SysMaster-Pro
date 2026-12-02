//! crates/sm-elevate/src/token.rs v1.8.184
//!
//! 一次性 token 握手载荷（防重放/越权）。
//! 从原 `lib.rs` 拆分（v1.8.179，单一职责：一次性握手）。
//!
//! v1.8.184（SEC-012）：token 熵源由「时间戳纳秒 + 进程号」更换为 **OS CSPRNG**
//! （`getrandom`，Windows 底层 BCryptGenRandom/RtlGenRandom）——旧构造可被
//! 同机攻击者按启动时序枚举预测，不满足握手 nonce 强度。现为 256-bit 随机数
//! 十六进制编码（64 字符）。
//!
//! ⚠️ 失败即拒绝（fail-closed）：CSPRNG 不可用时 [`issue_token`] 返回**空 token**，
//! [`ElevationToken::verify`] 对空 token / 空入参一律判 false，握手必然失败，
//! 绝不回退到可预测构造（宁可拒绝提权，也不发弱 token）。

use getrandom::fill as csprng_fill;

/// token 随机字节数（256-bit，超出暴力枚举可行性）。
const TOKEN_BYTES: usize = 32;

/// 一次性 token 握手载荷（防重放/越权）。
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ElevationToken(pub String);

/// 签发一次性 token（256-bit CSPRNG 随机，十六进制编码）。
///
/// CSPRNG 不可用时返回空 token（fail-closed）：空 token 无法通过
/// [`ElevationToken::verify`]，提权握手随之失败，不会发出可预测弱 token。
pub fn issue_token() -> ElevationToken {
    let mut buf = [0u8; TOKEN_BYTES];
    if csprng_fill(&mut buf).is_err() {
        // 如实失败：空 token 使 verify 恒 false（见 verify 判空逻辑）。
        return ElevationToken(String::new());
    }
    let mut s = String::with_capacity(TOKEN_BYTES * 2);
    for b in buf {
        use std::fmt::Write as _;
        // write! 到 String 不会失败（Display 格式化无 IO 错误）。
        let _ = write!(s, "{b:02x}");
    }
    ElevationToken(s)
}

impl ElevationToken {
    /// 校验传入 token 与签发一致（一次性：校验后调用方应作废）。
    ///
    /// 空 token 或空入参一律拒绝：CSPRNG 失败签发出的空 token 不得被
    /// 空入参意外放行（fail-closed）。
    pub fn verify(&self, provided: &str) -> bool {
        if self.0.is_empty() || provided.is_empty() || self.0.len() != provided.len() {
            return false;
        }
        // 常量时间比较：逐字节异或累计，不因前缀匹配长度提前返回。
        let mut diff = 0u8;
        for (a, b) in self.0.as_bytes().iter().zip(provided.as_bytes()) {
            diff |= a ^ b;
        }
        diff == 0
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn issued_token_is_64_hex_chars() {
        let t = issue_token();
        assert_eq!(t.0.len(), TOKEN_BYTES * 2);
        assert!(t.0.chars().all(|c| c.is_ascii_hexdigit()));
    }

    #[test]
    fn successive_tokens_differ() {
        // CSPRNG 下两次签发碰撞概率可忽略；若相等说明熵源退化。
        assert_ne!(issue_token().0, issue_token().0);
    }

    #[test]
    fn verify_accepts_exact_match_only() {
        let t = issue_token();
        assert!(t.verify(&t.0));
        assert!(!t.verify("not-the-token"));
        assert!(!t.verify(&format!("{}-x", t.0)));
    }

    #[test]
    fn empty_token_and_empty_input_are_rejected() {
        // fail-closed：CSPRNG 失败路径不得被空入参放行。
        let empty = ElevationToken(String::new());
        assert!(!empty.verify(""));
        assert!(!empty.verify("anything"));
        let t = issue_token();
        assert!(!t.verify(""));
    }
}
