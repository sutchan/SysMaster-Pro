//! crates/sm-sys/src/cleanup/junk.rs v1.8.201
//! 垃圾清理（回收站软删）：遍历白名单 Temp 目录，逐条目软删至回收站（FOF_ALLOWUNDO 可还原）。

#[cfg(feature = "native")]
use sm_core::models::CleanResult;

/// 垃圾清理白名单目录（软删 → 回收站，可还原；直删不可逆，故不用）。
#[cfg(feature = "native")]
const JUNK_DIRS: &[&str] = &["%TEMP%", "%WINDIR%\\Temp"];

/// 遍历白名单目录（用户/系统 Temp），统计文件数 + 体积，整体软删至回收站。
#[cfg(feature = "native")]
pub fn clean_junk_native() -> Result<CleanResult, String> {
    clean_junk_in(JUNK_DIRS)
}

/// 清理指定目录清单（生产入口传 [`JUNK_DIRS`]；单测传临时目录，避免动真实 %TEMP%）。
#[cfg(feature = "native")]
fn clean_junk_in(dirs: &[&str]) -> Result<CleanResult, String> {
    let mut total_count = 0i64;
    let mut total_bytes = 0u64;
    let mut categories = Vec::new();
    let mut failures = Vec::new();

    for raw in dirs {
        let resolved = expand_env(raw);
        if resolved.is_empty() {
            failures.push(format!("{raw}：环境变量缺失"));
            continue;
        }
        let dir = std::path::Path::new(&resolved);
        if !dir.exists() {
            continue;
        }
        // ⚠️ v1.8.201 性能修复（S-5）：旧实现先用 `walk_bytes` 整树遍历判断非空、再用
        // `entry_size` 递归一遍 ⇒ 整树两遍；现改用轻量「目录是否含条目」判定。
        let is_empty = match std::fs::read_dir(dir) {
            Ok(mut it) => it.next().is_none(),
            Err(e) => {
                failures.push(format!("{}：{e}", dir.display()));
                continue;
            }
        };
        if is_empty {
            continue;
        }
        // 回收站软删：逐个移动目录内条目（FOF_ALLOWUNDO 可还原），严禁移动目录本身
        // （否则会把 %TEMP% 根目录整体移入回收站）。逐条累计已移动量，部分失败也如实反映。
        let mut moved_count: i64 = 0;
        let mut moved_bytes: u64 = 0;
        match std::fs::read_dir(dir) {
            Ok(entries) => {
                for e in entries {
                    let e = match e {
                        Ok(v) => v,
                        Err(err) => {
                            failures.push(format!("{}：{err}", dir.display()));
                            continue;
                        }
                    };
                    let p = e.path();
                    // 不跟随 junction/symlink，避免移动或统计白名单外的目标。
                    if is_reparse_point(&p) {
                        continue;
                    }
                    let (c, b) = entry_size(&p);
                    if recycle_move(p.to_string_lossy().as_ref()) {
                        moved_count += c as i64;
                        moved_bytes = moved_bytes.saturating_add(b);
                    } else {
                        failures.push(format!("回收站移动失败：{}", p.display()));
                    }
                }
            }
            Err(e) => failures.push(format!("{}：{e}", dir.display())),
        }
        if moved_count > 0 {
            total_count += moved_count;
            total_bytes += moved_bytes;
            categories.push(raw.to_string());
        }
    }

    if !failures.is_empty() {
        return Err(format!(
            "垃圾清理未完整完成：已移动 {total_count} 个文件 / {total_bytes} 字节；{} 项失败；{}",
            failures.len(),
            failures.join("；")
        ));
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

#[cfg(all(test, feature = "native"))]
mod tests;

#[cfg(feature = "native")]
fn is_reparse_point(path: &std::path::Path) -> bool {
    let Ok(meta) = std::fs::symlink_metadata(path) else {
        return true; // 无法确认类型时跳过，fail-closed。
    };
    #[cfg(windows)]
    {
        use std::os::windows::fs::MetadataExt;
        meta.file_attributes() & 0x400 != 0
    }
    #[cfg(not(windows))]
    {
        meta.file_type().is_symlink()
    }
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
            // 用 file_type()（不跟随符号链接）：跳过 junction/符号链接目录，避免 Windows
            // 自指 junction（如 AppData\Local\Application Data → 父目录）导致无限递归。
            let ft = match e.file_type() {
                Ok(ft) => ft,
                Err(_) => continue,
            };
            let p = e.path();
            if is_reparse_point(&p) {
                continue;
            }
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
fn entry_size(path: &std::path::Path) -> (usize, u64) {
    // 单条目准确体积：文件取自身 len，目录递归 walk_bytes；其余（设备/不可访问）记 0。
    if is_reparse_point(path) {
        return (0, 0);
    }
    match std::fs::symlink_metadata(path) {
        Ok(m) if m.is_file() => (1, m.len()),
        Ok(m) if m.is_dir() => walk_bytes(path),
        _ => (0, 0),
    }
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
    from.extend_from_slice(&[0, 0]); // 双 null 结尾（SHFileOperationW 要求）
    let mut op = SHFILEOPSTRUCTW {
        wFunc: FO_DELETE,
        pFrom: PCWSTR::from_raw(from.as_ptr()),
        fFlags: (FOF_ALLOWUNDO | FOF_NOCONFIRMATION | FOF_SILENT | FOF_NOERRORUI).0 as u16,
        ..Default::default()
    };
    let r = unsafe { SHFileOperationW(&mut op) };
    r == 0 && !op.fAnyOperationsAborted.as_bool()
}
