//! 大文件枚举遍历与条目转换（自 large_file.rs 拆分）。

use std::path::PathBuf;
use std::time::{Instant, SystemTime, UNIX_EPOCH};

use sm_core::models::LargeFileItem;

use super::{BUDGET, MAX_ITEMS, MIN_BYTES};

pub(super) fn scan_dir(
    dir: PathBuf,
    start: &Instant,
    found: &mut Vec<LargeFileItem>,
    scanned: &mut usize,
    progress: Option<&dyn Fn(usize)>,
    cancel: &std::sync::atomic::AtomicBool,
) {
    let mut stack = vec![dir];
    while let Some(d) = stack.pop() {
        if should_stop(start, found, cancel) {
            return;
        }
        let Ok(entries) = std::fs::read_dir(&d) else {
            continue;
        };
        for e in entries.flatten() {
            if should_stop(start, found, cancel) {
                return;
            }
            let ft = match e.file_type() {
                Ok(ft) => ft,
                Err(_) => continue,
            };
            let p = e.path();
            if ft.is_dir() && !ft.is_symlink() {
                stack.push(p);
            } else if !ft.is_dir() {
                *scanned += 1;
                if (*scanned).is_multiple_of(1000) {
                    if let Some(cb) = progress {
                        cb(*scanned);
                    }
                }
                if let Ok(meta) = p.metadata() {
                    let len = meta.len();
                    if len >= MIN_BYTES {
                        found.push(to_item(&p, len, &meta));
                    }
                }
            }
        }
    }
}

fn should_stop(
    start: &Instant,
    found: &[LargeFileItem],
    cancel: &std::sync::atomic::AtomicBool,
) -> bool {
    cancel.load(std::sync::atomic::Ordering::Relaxed)
        || start.elapsed() > BUDGET
        || found.len() >= MAX_ITEMS
}

fn to_item(path: &std::path::Path, len: u64, meta: &std::fs::Metadata) -> LargeFileItem {
    LargeFileItem {
        name: path
            .file_name()
            .and_then(|s| s.to_str())
            .unwrap_or("")
            .to_string(),
        path: path.to_string_lossy().to_string(),
        size_gb: len as f64 / (1024.0 * 1024.0 * 1024.0),
        category: categorize(path),
        last_modified: meta
            .modified()
            .ok()
            .and_then(to_iso8601)
            .unwrap_or_default(),
        is_selected: false,
    }
}

fn categorize(path: &std::path::Path) -> String {
    match path
        .extension()
        .and_then(|s| s.to_str())
        .unwrap_or("")
        .to_ascii_lowercase()
        .as_str()
    {
        "mp4" | "mkv" | "avi" | "mov" | "wmv" | "flv" | "m4v" => "视频媒体",
        "exe" | "msi" | "iso" | "cab" => "安装包",
        "vmdk" | "vdi" | "vhdx" | "vhd" | "qcow2" => "虚拟机镜像",
        "zip" | "rar" | "7z" | "tar" | "gz" => "压缩归档",
        "db" | "mdf" | "bak" | "sqlite" => "数据库缓存",
        _ => "其他大文件",
    }
    .to_string()
}

fn to_iso8601(t: SystemTime) -> Option<String> {
    let secs = t.duration_since(UNIX_EPOCH).ok()?.as_secs() as i64;
    chrono::DateTime::<chrono::Utc>::from_timestamp(secs, 0).map(|dt| dt.to_rfc3339())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::atomic::AtomicBool;

    #[test]
    fn cancellation_stops_before_scanning() {
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join("large.bin"), vec![0u8; 8]).unwrap();
        let mut found = Vec::new();
        let mut scanned = 0;
        scan_dir(
            dir.path().to_path_buf(),
            &Instant::now(),
            &mut found,
            &mut scanned,
            None,
            &AtomicBool::new(true),
        );
        assert!(found.is_empty());
        assert_eq!(scanned, 0);
    }
}
