//! crates/sm-core/src/fs_atomic.rs v1.8.218 — 小文件替换写（防丢配置）
//!
//! `prefs` / `window_state_io` 共用：先写临时文件，再把旧文件挪为 `.bak`，
//! 最后把临时文件改名到目标；任一步失败都保留可回滚的旧数据。
//!
//! 为什么不用「先删旧、再改名」：Windows 上删除成功后若改名失败（被占用、
//! 权限变化），旧内容已不可恢复，调用方只能回退默认值。本实现把「删除」推迟
//! 到新文件就位之后，失败时把 `.bak` 恢复回目标路径。
//!
//! 边界：本函数只保证「替换过程不主动丢旧数据」，不提供 `fsync`
//! 级别的掉电持久性（跨平台纯 std 无法保证）；掉电场景仍可能丢失最后一次写入。

use std::fs;
use std::io;
use std::path::Path;

/// 用 `body` 原子替换 `path`；目标不存在时直接创建。
pub(crate) fn write_replacing(path: &Path, body: &str) -> io::Result<()> {
    if let Some(dir) = path.parent() {
        fs::create_dir_all(dir)?;
    }
    let tmp = path.with_extension("tmp");
    fs::write(&tmp, body)?;

    // 首次创建：无需备份。
    if !path.exists() {
        return fs::rename(&tmp, path);
    }

    let backup = path.with_extension("bak");
    let _ = fs::remove_file(&backup);
    if let Err(e) = fs::rename(path, &backup) {
        let _ = fs::remove_file(&tmp);
        return Err(e);
    }
    match fs::rename(&tmp, path) {
        Ok(()) => {
            let _ = fs::remove_file(&backup);
            Ok(())
        }
        Err(e) => {
            // 新文件未能就位：把旧文件还原，避免配置丢失。
            let _ = fs::rename(&backup, path);
            let _ = fs::remove_file(&tmp);
            Err(e)
        }
    }
}
