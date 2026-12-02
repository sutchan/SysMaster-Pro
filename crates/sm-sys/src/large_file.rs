//! crates/sm-sys/src/large_file.rs v1.8.194
//!
//! M-11 · 大文件（>1GB）枚举（替代 PowerShell `Get-ChildItem -Recurse`）。
//! 全本地固定盘递归遍历，限量前 200，超时预算 420s（对齐 Dart v1.8.164 实跑结论：
//! 全盘枚举曾 314.6s，60s 超时必然失败）。孤儿进程问题随进程内实现消失。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `CollectList::unavailable`。
//! 未经本机编译，API 签名以 CI 为准（tasks.md §0.3）。
//!
//! v1.8.225：预算/条数上限检查下沉到**单条目**粒度，避免一个超大目录的
//! `for entries` 循环绕过 420s 预算长时间阻塞调用线程。

#[cfg(feature = "native")]
use std::path::PathBuf;
#[cfg(feature = "native")]
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

use sm_core::list_result::CollectList;
use sm_core::models::LargeFileItem;

/// 大文件体积阈值（1 GiB）。
#[cfg(feature = "native")]
const MIN_BYTES: u64 = 1024 * 1024 * 1024;
/// 最多回传条数（避免 UI 过载）。
#[cfg(feature = "native")]
const MAX_ITEMS: usize = 200;
/// 枚举超时预算。
#[cfg(feature = "native")]
const BUDGET: Duration = Duration::from_secs(420);

/// 枚举全机大文件；`progress` 回调每扫若干个文件通知一次（用于 largefile:progress 事件）。
pub fn list_large_files(progress: Option<&dyn Fn(usize)>) -> CollectList<LargeFileItem> {
    #[cfg(feature = "native")]
    {
        match list_large_files_native(progress) {
            Ok(items) => {
                let n = items.len();
                CollectList::ok(
                    items,
                    format!(
                        "本机大文件（>1GB）：共 {} 条（上限 {MAX_ITEMS}，超时预算 {}s）",
                        n,
                        BUDGET.as_secs()
                    ),
                )
            }
            Err(e) => CollectList::unavailable(format!("大文件枚举失败：{e}")),
        }
    }
    #[cfg(not(feature = "native"))]
    {
        let _ = progress;
        CollectList::unavailable("native 大文件枚举未启用（feature=native 未开启）")
    }
}

#[cfg(feature = "native")]
fn list_large_files_native(progress: Option<&dyn Fn(usize)>) -> Result<Vec<LargeFileItem>, String> {
    use std::os::windows::ffi::OsStrExt;
    use windows::Win32::Storage::FileSystem::GetDriveTypeW;
    use windows::Win32::System::WindowsProgramming::DRIVE_FIXED;

    let start = Instant::now();
    let mut found: Vec<LargeFileItem> = Vec::new();
    let mut scanned: usize = 0;

    for letter in b'A'..=b'Z' {
        if start.elapsed() > BUDGET {
            break;
        }
        let root = format!("{}:\\", letter as char);
        // PCWSTR 必须以 NUL 结尾：漏补会让 Win32 一直读到随机内存中的 0，
        // 导致盘符类型判定随机失败（大文件枚举直接返回空列表）。
        let w: Vec<u16> = std::ffi::OsStr::new(&root)
            .encode_wide()
            .chain(std::iter::once(0))
            .collect();
        if unsafe { GetDriveTypeW(windows::core::PCWSTR::from_raw(w.as_ptr())) } != DRIVE_FIXED {
            continue;
        }
        scan_dir(
            PathBuf::from(&root),
            &start,
            &mut found,
            &mut scanned,
            progress,
        );
        if found.len() >= MAX_ITEMS {
            break;
        }
    }

    found.sort_by(|a, b| {
        b.size_gb
            .partial_cmp(&a.size_gb)
            .unwrap_or(std::cmp::Ordering::Equal)
    });
    found.truncate(MAX_ITEMS);
    Ok(found)
}

#[cfg(feature = "native")]
fn scan_dir(
    dir: PathBuf,
    start: &Instant,
    found: &mut Vec<LargeFileItem>,
    scanned: &mut usize,
    progress: Option<&dyn Fn(usize)>,
) {
    let mut stack = vec![dir];
    while let Some(d) = stack.pop() {
        if start.elapsed() > BUDGET || found.len() >= MAX_ITEMS {
            return;
        }
        let Ok(entries) = std::fs::read_dir(&d) else {
            continue;
        };
        for e in entries.flatten() {
            // 单个超大目录（数十万条目）也必须在条目级检查预算/上限，
            // 否则一次 `for` 可能远超 420s 并阻塞调用线程。
            if start.elapsed() > BUDGET || found.len() >= MAX_ITEMS {
                return;
            }
            // 用 file_type()（不跟随符号链接）：跳过 junction/符号链接类目录，
            // 避免 Windows 自指 junction（如 AppData\Local\Application Data → 自身父目录）
            // 导致的无限递归 / 栈溢出 / OOM。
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

#[cfg(feature = "native")]
fn to_item(path: &std::path::Path, len: u64, meta: &std::fs::Metadata) -> LargeFileItem {
    let size_gb = len as f64 / (1024.0 * 1024.0 * 1024.0);
    let category = categorize(path);
    let last_modified = meta
        .modified()
        .ok()
        .and_then(to_iso8601)
        .unwrap_or_default();
    LargeFileItem {
        name: path
            .file_name()
            .and_then(|s| s.to_str())
            .unwrap_or("")
            .to_string(),
        path: path.to_string_lossy().to_string(),
        size_gb,
        category,
        last_modified,
        is_selected: false,
    }
}

#[cfg(feature = "native")]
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

#[cfg(feature = "native")]
fn to_iso8601(t: SystemTime) -> Option<String> {
    let secs = t.duration_since(UNIX_EPOCH).ok()?.as_secs() as i64;
    let dt = chrono::DateTime::<chrono::Utc>::from_timestamp(secs, 0)?;
    Some(dt.to_rfc3339())
}
