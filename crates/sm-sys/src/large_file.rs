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
mod scan;
#[cfg(feature = "native")]
use scan::scan_dir;
#[cfg(feature = "native")]
use std::time::{Duration, Instant};

use sm_core::list_result::CollectList;
use sm_core::models::LargeFileItem;

#[cfg(all(test, feature = "native"))]
mod tests;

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
    list_large_files_with_cancel(progress, &std::sync::atomic::AtomicBool::new(false))
}

/// 支持调用方取消的大文件枚举；取消后返回已找到的真实条目，不伪造完成。
pub fn list_large_files_with_cancel(
    progress: Option<&dyn Fn(usize)>,
    cancel: &std::sync::atomic::AtomicBool,
) -> CollectList<LargeFileItem> {
    #[cfg(feature = "native")]
    {
        match list_large_files_native(progress, cancel) {
            Ok((items, incomplete)) => {
                let n = items.len();
                let detail = format!(
                    "本机大文件（>1GB）：已找到 {} 条（上限 {MAX_ITEMS}，超时预算 {}s）",
                    n,
                    BUDGET.as_secs()
                );
                if incomplete {
                    CollectList::partial(items, format!("{detail}；扫描已取消或超时，结果不完整"))
                } else {
                    CollectList::ok(items, detail)
                }
            }
            Err(e) => CollectList::unavailable(format!("大文件枚举失败：{e}")),
        }
    }
    #[cfg(not(feature = "native"))]
    {
        let _ = (progress, cancel);
        CollectList::unavailable("native 大文件枚举未启用（feature=native 未开启）")
    }
}

#[cfg(feature = "native")]
fn list_large_files_native(
    progress: Option<&dyn Fn(usize)>,
    cancel: &std::sync::atomic::AtomicBool,
) -> Result<(Vec<LargeFileItem>, bool), String> {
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
            cancel,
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
    let incomplete = cancel.load(std::sync::atomic::Ordering::Relaxed) || start.elapsed() > BUDGET;
    Ok((found, incomplete))
}
