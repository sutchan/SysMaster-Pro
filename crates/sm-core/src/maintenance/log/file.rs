//! crates/sm-core/src/maintenance/log/file.rs v1.8.224
//!
//! 日志写入 / 轮转 / 读取（PR-18 / PR-19）：统一写入 API，写入前必经
//! [`LogManager`](super::LogManager) 脱敏；单文件超过 [`MAX_LOG_BYTES`] 轮转为
//! `app.1.log`（保留一份），读取按行数上限返回，目录不存在返回空而非错误。
//!
//! 路径：`%LOCALAPPDATA%\SysMaster-Pro\logs\app.log`（LOCALAPPDATA 缺失时回退
//! `%USERPROFILE%\AppData\Local`；两者都缺失返回 `None`，调用方如实提示）。
//! Windows 用户目录默认 ACL 仅当前用户可访问，日志不额外放开权限。

use std::fs::{self, OpenOptions};
use std::io::{self, Write};
use std::path::{Path, PathBuf};
use std::time::{SystemTime, UNIX_EPOCH};

use super::{ArchivedLog, LogArchive, LogManager};

/// 单文件轮转阈值（2MiB）：避免日志无限增长，同时保留足够排障上下文。
pub const MAX_LOG_BYTES: u64 = 2 * 1024 * 1024;

/// 默认日志目录：`%LOCALAPPDATA%\SysMaster-Pro\logs`。
pub fn default_dir() -> Option<PathBuf> {
    let base = match std::env::var_os("LOCALAPPDATA") {
        Some(v) => PathBuf::from(v),
        None => PathBuf::from(std::env::var_os("USERPROFILE")?).join("AppData\\Local"),
    };
    Some(base.join("SysMaster-Pro").join("logs"))
}

/// 默认日志文件：`<default_dir>/app.log`。
pub fn default_path() -> Option<PathBuf> {
    default_dir().map(|d| d.join("app.log"))
}

/// 追加一行日志（自动脱敏 + 时间戳 + 轮转）。
///
/// 任何 I/O 失败如实上抛，调用方决定提示方式；本函数绝不 panic。
pub fn append(path: &Path, line: &str) -> io::Result<()> {
    if let Some(dir) = path.parent() {
        fs::create_dir_all(dir)?;
    }
    rotate_if_needed(path)?;
    let sanitized = LogManager::sanitize_line(line);
    let mut file = OpenOptions::new().create(true).append(true).open(path)?;
    writeln!(file, "[{}] {}", format_timestamp(now_ms()), sanitized)
}

/// 读取最近 `limit` 行；文件不存在返回空列表（首次运行不是错误）。
pub fn read_recent(path: &Path, limit: usize) -> io::Result<Vec<String>> {
    match fs::read_to_string(path) {
        Ok(text) => {
            let mut lines: Vec<String> = text.lines().map(ToString::to_string).collect();
            if lines.len() > limit {
                lines.drain(0..lines.len() - limit);
            }
            Ok(lines)
        }
        Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(Vec::new()),
        Err(e) => Err(e),
    }
}

/// 扫描轮转归档（`app.1.log` 等），仅索引、不读取内容。
pub fn archives(dir: &Path) -> LogArchive {
    let Ok(entries) = fs::read_dir(dir) else {
        return LogArchive::default();
    };
    let mut out = Vec::new();
    for entry in entries.flatten() {
        let name = entry.file_name().to_string_lossy().to_string();
        // 仅轮转文件：`app.N.log`；当前 `app.log` 不计入归档。
        let is_rotated = name.starts_with("app.") && name.ends_with(".log") && name != "app.log";
        if !is_rotated {
            continue;
        }
        let Ok(meta) = entry.metadata() else { continue };
        if !meta.is_file() {
            continue;
        }
        let created_at = meta
            .modified()
            .ok()
            .and_then(|t| t.duration_since(UNIX_EPOCH).ok())
            .map(|d| format_timestamp(d.as_millis() as u64))
            .unwrap_or_else(|| "-".to_string());
        out.push(ArchivedLog {
            name,
            created_at,
            size_bytes: meta.len(),
        });
    }
    out.sort_by(|a, b| a.name.cmp(&b.name));
    LogArchive::from_entries(out)
}

fn rotate_if_needed(path: &Path) -> io::Result<()> {
    let Ok(meta) = fs::metadata(path) else {
        return Ok(());
    };
    if meta.len() < MAX_LOG_BYTES {
        return Ok(());
    }
    let archived = path.with_extension("1.log");
    if archived.exists() {
        fs::remove_file(&archived)?;
    }
    fs::rename(path, archived)
}

fn now_ms() -> u64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_millis() as u64)
        .unwrap_or(0)
}

/// UTC 时间戳 `YYYY-MM-DD HH:MM:SS`（无 chrono 依赖；算法为 Howard Hinnant 的
/// civil_from_days，纯整数运算）。
fn format_timestamp(ms: u64) -> String {
    let secs = ms / 1000;
    let days = (secs / 86_400) as i64;
    let sod = secs % 86_400;
    let (y, m, d) = civil_from_days(days);
    format!(
        "{y:04}-{m:02}-{d:02} {:02}:{:02}:{:02}",
        sod / 3600,
        (sod % 3600) / 60,
        sod % 60
    )
}

fn civil_from_days(days: i64) -> (i64, u32, u32) {
    let z = days + 719_468;
    let era = if z >= 0 { z } else { z - 146_096 } / 146_097;
    let doe = z - era * 146_097;
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
    let y = yoe + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = mp + if mp < 10 { 3 } else { -9 };
    (y + i64::from(m <= 2), m as u32, d as u32)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn append_sanitizes_and_reads_tail() {
        let dir = tempfile::tempdir().expect("tempdir");
        let path = dir.path().join("app.log");
        append(&path, "user=C:\\Users\\alice\\x").expect("append");
        append(&path, "token=abcdefghijklmnopqrstuvwx").expect("append");
        let lines = read_recent(&path, 10).expect("read");
        assert_eq!(lines.len(), 2);
        assert!(!lines[0].contains("alice"), "用户名必须脱敏");
        assert!(lines[1].contains("<REDACTED>"), "长 token 必须脱敏");
        assert!(lines[0].starts_with('['), "必须带时间戳");
    }

    #[test]
    fn read_missing_file_is_empty() {
        let dir = tempfile::tempdir().expect("tempdir");
        let lines = read_recent(&dir.path().join("none.log"), 10).expect("read");
        assert!(lines.is_empty());
    }

    #[test]
    fn rotation_keeps_one_archive() {
        let dir = tempfile::tempdir().expect("tempdir");
        let path = dir.path().join("app.log");
        fs::write(&path, vec![b'x'; MAX_LOG_BYTES as usize]).expect("seed");
        append(&path, "after rotation").expect("append");
        assert!(path.exists(), "轮转后应新建当前日志");
        assert!(path.with_extension("1.log").exists(), "应保留归档");
        let archive = archives(dir.path());
        assert_eq!(archive.len(), 1);
        assert!(archive.entries()[0].name.ends_with(".1.log"));
    }

    #[test]
    fn timestamp_is_iso_like() {
        // 2026-12-02T00:00:00Z = 1796169600s
        assert_eq!(format_timestamp(1_796_169_600_000), "2026-12-02 00:00:00");
    }
}
