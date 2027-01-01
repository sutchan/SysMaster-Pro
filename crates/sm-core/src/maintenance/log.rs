//! crates/sm-core/src/maintenance/log.rs v1.8.218
//!
//! 日志脱敏（LogManager, SEC-009）、归档只读索引（LogArchive，纯逻辑）
//! 与文件写入 / 轮转 / 读取（PR-18 / PR-19，见 `file` 子模块）。

pub mod file;
pub use file::{append, archives, default_dir, default_path, read_recent};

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
                // 行边界也要终止：崩溃摘要 / 日志是多行文本，吞掉后续行会丢失
                // 「脱敏后仍能定位」的信息（且让 `<REDACTED>` 等后续规则无从生效）。
                if c == '\\' || c == '/' || c == '\n' || c == '\r' {
                    break;
                }
                j += 1;
            }
            i = j;
        } else {
            // 防御性写法：`i` 始终落在 char 边界，理论上必有字符；
            // 万一状态异常则停止扫描，绝不在日志脱敏路径 panic。
            let Some(ch) = s[i..].chars().next() else {
                break;
            };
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
mod tests;
