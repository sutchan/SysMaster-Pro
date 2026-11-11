//! crates/sm-core/src/maintenance/log.rs v1.8.172
//!
//! 日志脱敏（LogManager, SEC-009）与归档只读索引（LogArchive）。纯逻辑、无 IO。

/// 日志脱敏器（SEC-009）：写入 / 展示前剥离敏感片段。
#[derive(Debug, Clone, Default)]
pub struct LogManager;

impl LogManager {
    /// 脱敏单行日志：
    /// - Windows 用户目录用户名 `Users\<name>` → `Users\***`；
    /// - 疑似 base64 长令牌（≥24 连续 base64 字符）→ `<REDACTED>`。
    pub fn sanitize_line(input: &str) -> String {
        redact_base64(&redact_users(input))
    }

    /// 是否含敏感片段（脱敏前后不一致即为含敏感）。
    pub fn contains_sensitive(input: &str) -> bool {
        Self::sanitize_line(input) != input
    }
}

fn redact_users(s: &str) -> String {
    let lower = s.to_ascii_lowercase();
    let bytes = s.as_bytes();
    let mut out = String::with_capacity(s.len());
    let mut i = 0;
    while i < s.len() {
        // ASCII 大小写变化不改变字节长度，故 lower 与 s 的字节下标对齐。
        if lower[i..].starts_with("users\\") || lower[i..].starts_with("users/") {
            let sep = bytes[i + 5] as char; // '\\' 或 '/'
            // 保留原始大小写：脱敏不应改写非敏感文本（旧实现把 users 写成 Users）。
            out.push_str(&s[i..i + 5]);
            out.push(sep);
            out.push_str("***");
            let mut j = i + 6;
            while j < s.len() {
                let c = bytes[j] as char;
                if c == '\\' || c == '/' {
                    break;
                }
                j += 1;
            }
            i = j;
        } else {
            let ch = s[i..].chars().next().unwrap();
            out.push(ch);
            i += ch.len_utf8();
        }
    }
    out
}

fn redact_base64(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut run = String::new();
    for ch in s.chars() {
        // '=' 是 base64 padding：必须并入 run 一并脱敏，否则会残留 `<REDACTED>==`。
        if ch.is_ascii_alphanumeric() || ch == '+' || ch == '/' || ch == '=' {
            run.push(ch);
        } else {
            flush_run(&mut out, &mut run);
            out.push(ch);
        }
    }
    flush_run(&mut out, &mut run);
    out
}

fn flush_run(out: &mut String, run: &mut String) {
    if run.len() >= 24 {
        out.push_str("<REDACTED>");
    } else {
        out.push_str(run);
    }
    run.clear();
}

/// 归档日志只读索引（M-14）：仅承载「已归档」条目，禁止在此写入 / 删除。
#[derive(Debug, Clone, Default, PartialEq)]
pub struct LogArchive {
    entries: Vec<ArchivedLog>,
}

/// 单条已归档日志的索引元信息。
#[derive(Debug, Clone, PartialEq)]
pub struct ArchivedLog {
    pub name: String,
    pub created_at: String,
    pub size_bytes: u64,
}

impl LogArchive {
    pub fn from_entries(entries: Vec<ArchivedLog>) -> Self {
        Self { entries }
    }

    pub fn entries(&self) -> &[ArchivedLog] {
        &self.entries
    }

    pub fn len(&self) -> usize {
        self.entries.len()
    }

    pub fn is_empty(&self) -> bool {
        self.entries.is_empty()
    }

    pub fn total_size_bytes(&self) -> u64 {
        // `sum()` 在多条大尺寸条目相加时会 u64 溢出（debug panic / release 回绕）。
        self.entries
            .iter()
            .fold(0u64, |acc, e| acc.saturating_add(e.size_bytes))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn redacts_windows_user_directory() {
        let out = LogManager::sanitize_line(r"path=C:\Users\Alice\AppData\x.log");
        assert!(out.contains(r"C:\Users\***"));
        assert!(!out.contains("Alice"));
        assert!(LogManager::contains_sensitive(
            r"path=C:\Users\Alice\AppData\x.log"
        ));
    }

    #[test]
    fn redacts_forward_slash_user_dir() {
        let out = LogManager::sanitize_line("home=/Users/bob/data");
        assert!(out.contains("/Users/***"));
        assert!(!out.contains("bob"));
    }

    #[test]
    fn redacts_long_base64_like_token() {
        let token = "QWxhZGRpbjpvcGVuIHNlc2FtZTEyMw=="; // ≥24 base64 字符
        let out = LogManager::sanitize_line(&format!("auth={token}"));
        assert!(out.contains("<REDACTED>"));
        assert!(!out.contains(token));
    }

    #[test]
    fn short_tokens_and_plain_text_untouched() {
        let line = "pid=1234 cpu=12% ok=true";
        assert!(!LogManager::contains_sensitive(line));
        assert_eq!(LogManager::sanitize_line(line), line);
    }

    #[test]
    fn archive_is_read_only_index_and_totals() {
        let a = LogArchive::from_entries(vec![
            ArchivedLog {
                name: "2026-10.log".into(),
                created_at: "2026-10-17".into(),
                size_bytes: 100,
            },
            ArchivedLog {
                name: "2026-09.log".into(),
                created_at: "2026-09-30".into(),
                size_bytes: 250,
            },
        ]);
        assert_eq!(a.len(), 2);
        assert!(!a.is_empty());
        assert_eq!(a.total_size_bytes(), 350);
        assert_eq!(a.entries()[0].name, "2026-10.log");
        assert!(LogArchive::default().is_empty());
    }
}
