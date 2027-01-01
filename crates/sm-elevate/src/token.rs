//! 一次性提权 token：256-bit CSPRNG、5 分钟有效期、原子消费（PR-09）。
//!
//! `verify` 仅用于非破坏性检查；提权执行路径必须调用 `consume`，
//! 并发重放只有一个调用能成功。CSPRNG 失败签发的空 token 恒被拒绝。

use std::sync::atomic::{AtomicBool, Ordering};
use std::time::{Duration, Instant};

use getrandom::fill as csprng_fill;

const TOKEN_BYTES: usize = 32;
const MAX_AGE: Duration = Duration::from_secs(5 * 60);

/// 一次性握手载荷。禁止克隆：共享消费状态是防重放契约的一部分。
pub struct ElevationToken {
    value: String,
    issued_at: Instant,
    consumed: AtomicBool,
}

impl std::fmt::Debug for ElevationToken {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        // token 属于认证材料；即使意外打印结构体也不得泄露明文。
        f.debug_struct("ElevationToken")
            .field("value", &"<REDACTED>")
            .field("consumed", &self.consumed.load(Ordering::Acquire))
            .finish_non_exhaustive()
    }
}

/// 签发 token；熵源失败时返回空 token，所有校验均失败关闭。
pub fn issue_token() -> ElevationToken {
    let mut buf = [0u8; TOKEN_BYTES];
    let value = if csprng_fill(&mut buf).is_ok() {
        let mut s = String::with_capacity(TOKEN_BYTES * 2);
        for b in buf {
            use std::fmt::Write as _;
            let _ = write!(s, "{b:02x}");
        }
        s
    } else {
        String::new()
    };
    ElevationToken {
        value,
        issued_at: Instant::now(),
        consumed: AtomicBool::new(false),
    }
}

impl ElevationToken {
    /// 原始值仅供构造提权命令行；不得记录到日志。
    pub fn value(&self) -> &str {
        &self.value
    }

    /// 剩余有效期（仅 `feature = "native"` 的握手写入使用）。
    #[cfg_attr(not(feature = "native"), allow(dead_code))]
    pub(crate) fn remaining(&self) -> Duration {
        MAX_AGE.saturating_sub(self.issued_at.elapsed())
    }

    pub(crate) fn from_remaining(value: String, remaining: Duration) -> Self {
        Self {
            value,
            // 反推签发时间，避免跨进程恢复时重新获得完整 5 分钟窗口。
            issued_at: Instant::now() - MAX_AGE.saturating_sub(remaining),
            consumed: AtomicBool::new(false),
        }
    }

    /// 非破坏性校验（空值、过期、错误值均拒绝）。
    pub fn verify(&self, provided: &str) -> bool {
        self.valid(provided)
    }

    /// 原子校验并消费；过期、篡改与并发重放均返回 false。
    pub fn consume(&self, provided: &str) -> bool {
        self.valid(provided) && !self.consumed.swap(true, Ordering::AcqRel)
    }

    fn valid(&self, provided: &str) -> bool {
        if self.value.is_empty()
            || provided.is_empty()
            || self.value.len() != provided.len()
            || self.issued_at.elapsed() > MAX_AGE
        {
            return false;
        }
        let mut diff = 0u8;
        for (a, b) in self.value.as_bytes().iter().zip(provided.as_bytes()) {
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
        assert_eq!(t.value().len(), TOKEN_BYTES * 2);
        assert!(t.value().chars().all(|c| c.is_ascii_hexdigit()));
    }

    #[test]
    fn successive_tokens_differ() {
        assert_ne!(issue_token().value(), issue_token().value());
    }

    #[test]
    fn debug_output_redacts_secret() {
        let token = issue_token();
        let rendered = format!("{token:?}");
        assert!(rendered.contains("<REDACTED>"));
        assert!(!rendered.contains(token.value()));
    }

    #[test]
    fn verify_accepts_exact_match_only() {
        let t = issue_token();
        assert!(t.verify(t.value()));
        assert!(!t.verify("not-the-token"));
        assert!(!t.verify(&format!("{}-x", t.value())));
    }

    #[test]
    fn empty_token_and_empty_input_are_rejected() {
        let empty = ElevationToken {
            value: String::new(),
            issued_at: Instant::now(),
            consumed: AtomicBool::new(false),
        };
        assert!(!empty.verify(""));
        assert!(!empty.consume("anything"));
        let t = issue_token();
        assert!(!t.consume(""));
    }

    #[test]
    fn consume_is_one_time_even_for_correct_token() {
        let t = issue_token();
        assert!(t.consume(t.value()));
        assert!(!t.consume(t.value()));
        assert!(!t.verify("forged"));
    }

    #[test]
    fn expired_token_is_rejected() {
        let t = ElevationToken {
            value: issue_token().value().to_string(),
            issued_at: Instant::now() - MAX_AGE - Duration::from_secs(1),
            consumed: AtomicBool::new(false),
        };
        assert!(!t.consume(&t.value));
    }

    #[test]
    fn concurrent_replay_has_exactly_one_winner() {
        let shared = issue_token();
        let wins = std::thread::scope(|scope| {
            let handles: Vec<_> = (0..8)
                .map(|_| {
                    scope.spawn(|| {
                        let provided = shared.value().to_string();
                        shared.consume(&provided)
                    })
                })
                .collect();
            handles
                .into_iter()
                .map(|h| h.join().unwrap())
                .filter(|won| *won)
                .count()
        });
        assert_eq!(wins, 1);
    }
}
