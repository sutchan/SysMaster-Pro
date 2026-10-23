//! crates/sm-sys/src/cleanup/junk.rs v1.8.197
//!
//! 垃圾清理（回收站软删）原生实现：遍历白名单 Temp 目录，逐个软删至回收站（FOF_ALLOWUNDO 可还原）。

#[cfg(feature = "native")]
use sm_core::models::CleanResult;

/// 垃圾清理白名单目录（软删 → 回收站，可还原；直删不可逆，故不用）。
#[cfg(feature = "native")]
const JUNK_DIRS: &[&str] = &["%TEMP%", "%WINDIR%\\Temp"];

/// 遍历白名单目录（用户/系统 Temp），统计文件数 + 体积，整体软删至回收站。
#[cfg(feature = "native")]
pub fn clean_junk_native() -> Result<CleanResult, String> {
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
        if let Ok(entries) = std::fs::read_dir(dir) {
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
