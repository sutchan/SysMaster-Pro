//! crates/sm-sys/src/cleanup.rs v1.8.194
//!
//! M-09 · 垃圾清理（回收站软删）+ 内存整理（EmptyWorkingSet）。
//!
//! 安全契约（对齐 Dart v1.8.164 修复）：仅白名单目录（系统/用户 Temp）走回收站软删，
//! **不触碰用户文档**；任何外部路径均经结构化 API（SHFileOperationW + FOF_ALLOWUNDO），
//! **禁止字符串拼接命令行**，消除命令注入面。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `Err`/`CollectList::unavailable`。
//! 未经本机编译，API 签名以 CI 为准（tasks.md §0.3）。

use sm_core::models::{CleanResult, TrimResult};

/// 垃圾清理白名单目录（软删 → 回收站，可还原；直删不可逆，故不用）。
#[cfg(feature = "native")]
const JUNK_DIRS: &[&str] = &["%TEMP%", "%WINDIR%\\Temp"];

/// 执行垃圾清理（回收站软删），返回真实清理计数与体积。
pub fn clean_junk() -> Result<CleanResult, String> {
    #[cfg(feature = "native")]
    {
        clean_junk_native()
    }
    #[cfg(not(feature = "native"))]
    {
        Err("native 清理未启用（feature=native 未开启）".into())
    }
}

/// 内存整理：对前列进程回收工作集（EmptyWorkingSet）。
pub fn trim_memory() -> Result<TrimResult, String> {
    #[cfg(feature = "native")]
    {
        trim_memory_native()
    }
    #[cfg(not(feature = "native"))]
    {
        Err("native 内存整理未启用（feature=native 未开启）".into())
    }
}

/// 遍历白名单目录（用户/系统 Temp），统计文件数 + 体积，整体软删至回收站。
#[cfg(feature = "native")]
fn clean_junk_native() -> Result<CleanResult, String> {
    let mut total_count = 0i64;
    let mut total_bytes = 0u64;
    let mut categories = Vec::new();

    for raw in JUNK_DIRS {
        let resolved = expand_env(raw);
        if resolved.is_empty() {
            continue;
        }
        let dir = std::path::Path::new(&resolved);
        if !dir.exists() {
            continue;
        }
        let (count, bytes) = walk_bytes(dir);
        if count == 0 {
            continue;
        }
        // 回收站软删：逐个移动目录内条目（FOF_ALLOWUNDO 可还原），
        // 严禁移动目录本身——否则会把 %TEMP% 根目录整体移入回收站，破坏系统临时目录。
        let mut all_moved = true;
        if let Ok(entries) = std::fs::read_dir(&dir) {
            for e in entries.flatten() {
                let p = e.path().to_string_lossy().to_string();
                if !recycle_move(&p) {
                    all_moved = false;
                }
            }
        } else {
            all_moved = false;
        }
        if all_moved {
            total_count += count as i64;
            total_bytes += bytes;
            categories.push(raw.to_string());
        }
    }

    Ok(CleanResult {
        file_count: total_count,
        cleaned_bytes: total_bytes,
        categories,
        message: format!(
            "已软删至回收站：{} 个文件 / {} 字节（可还原）",
            total_count, total_bytes
        ),
    })
}

#[cfg(feature = "native")]
fn expand_env(raw: &str) -> String {
    if let Some(rest) = raw.strip_prefix("%TEMP%") {
        if let Ok(t) = std::env::var("TEMP") {
            return format!("{t}{rest}");
        }
    }
    if let Some(rest) = raw.strip_prefix("%WINDIR%") {
        if let Ok(w) = std::env::var("WINDIR") {
            return format!("{w}{rest}");
        }
    }
    raw.to_string()
}

#[cfg(feature = "native")]
fn walk_bytes(dir: &std::path::Path) -> (usize, u64) {
    let mut count = 0usize;
    let mut bytes = 0u64;
    let mut stack = vec![dir.to_path_buf()];
    while let Some(d) = stack.pop() {
        let Ok(entries) = std::fs::read_dir(&d) else {
            continue;
        };
        for e in entries.flatten() {
            // 用 file_type()（不跟随符号链接）：跳过 junction/符号链接类目录，
            // 避免 Windows 自指 junction（如 AppData\Local\Application Data → 自身父目录）
            // 导致的无限递归 / 栈溢出。
            let ft = match e.file_type() {
                Ok(ft) => ft,
                Err(_) => continue,
            };
            let p = e.path();
            if ft.is_dir() && !ft.is_symlink() {
                stack.push(p);
            } else if !ft.is_dir() {
                if let Ok(meta) = p.metadata() {
                    count += 1;
                    bytes += meta.len();
                }
            }
        }
    }
    (count, bytes)
}

#[cfg(feature = "native")]
fn recycle_move(path: &str) -> bool {
    use std::os::windows::ffi::OsStrExt;
    use windows::core::PCWSTR;
    use windows::Win32::UI::Shell::{
        SHFileOperationW, FOF_ALLOWUNDO, FOF_NOCONFIRMATION, FOF_NOERRORUI, FOF_SILENT, FO_DELETE,
        SHFILEOPSTRUCTW,
    };
    let mut from: Vec<u16> = std::ffi::OsStr::new(path).encode_wide().collect();
    from.push(0);
    from.push(0); // 双 null 结尾（SHFileOperationW 要求）
    let mut op = SHFILEOPSTRUCTW {
        wFunc: FO_DELETE,
        pFrom: PCWSTR::from_raw(from.as_ptr()),
        fFlags: (FOF_ALLOWUNDO | FOF_NOCONFIRMATION | FOF_SILENT | FOF_NOERRORUI).0 as u16,
        ..Default::default()
    };
    let r = unsafe { SHFileOperationW(&mut op) };
    r == 0
}

#[cfg(feature = "native")]
fn trim_memory_native() -> Result<TrimResult, String> {
    use super::process::list_processes;
    use windows::Win32::Foundation::CloseHandle;
    use windows::Win32::System::ProcessStatus::EmptyWorkingSet;
    use windows::Win32::System::Threading::{
        OpenProcess, PROCESS_QUERY_INFORMATION, PROCESS_SET_QUOTA,
    };

    let procs = list_processes().items;
    let mut trimmed = 0i64;
    let mut failed = 0i64;
    let mut freed = 0.0;
    for p in procs {
        if p.is_system || p.pid <= 4 {
            continue; // 保护系统进程，绝不回收其工作集
        }
        let handle = match unsafe {
            OpenProcess(
                PROCESS_QUERY_INFORMATION | PROCESS_SET_QUOTA,
                false,
                p.pid as u32,
            )
        } {
            Ok(h) => h,
            Err(_) => {
                failed += 1;
                continue;
            }
        };
        let before = p.working_set_mb.unwrap_or(0.0);
        let ok = unsafe { EmptyWorkingSet(handle) }.is_ok();
        unsafe {
            let _ = CloseHandle(handle);
        };
        if ok {
            trimmed += 1;
            freed += before;
        } else {
            failed += 1;
        }
    }
    Ok(TrimResult {
        trimmed_count: trimmed,
        failed_count: failed,
        freed_mb: freed,
        message: format!("已整理 {trimmed} 个进程工作集（失败 {failed}）"),
    })
}
