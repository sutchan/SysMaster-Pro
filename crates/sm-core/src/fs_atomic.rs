//! crates/sm-core/src/fs_atomic.rs v1.8.220 — 小文件替换写（防丢配置）
//!
//! `prefs` / `window_state_io` 共用：先写临时文件并 `sync_all` 落盘（PR-21
//! 「flush 后替换」），再把旧文件挪为 `.bak`，最后把临时文件改名到目标；
//! 任一步失败都保留可回滚的旧数据。
//!
//! 为什么不用「先删旧、再改名」：Windows 上删除成功后若改名失败（被占用、
//! 权限变化），旧内容已不可恢复，调用方只能回退默认值。本实现把「删除」推迟
//! 到新文件就位之后，失败时把 `.bak` 恢复回目标路径。
//!
//! 备份语义（PR-21）：替换成功后 `.bak` **保留**为「上一份可用副本」，
//! 供读取方在主文件损坏 / 未知 schema 版本时回退（见 `prefs::PrefsStore::load_from`）。
//!
//! 边界：`sync_all` 是掉电前的落盘尽力（跨平台纯 std 不提供更强保证）；
//! 网络盘 / 特殊文件系统上的同步语义由文件系统自身决定。

use std::fs;
use std::io::{self, Write};
use std::path::{Path, PathBuf};

/// 持久化配置 JSON 的 schema 版本（PR-21，`prefs` / `window_state_io` 共用）。
///
/// - 历史文件（v1.8.218 及之前）无此字段 ⇒ 按 v0 兼容迁移（serde 默认补齐）；
/// - 高于本值 ⇒ 未来版本，读取方不猜测语义（fail-closed）。
pub(crate) const CONFIG_SCHEMA_VERSION: u64 = 1;

/// 读取 `schema_version` 字段（PR-21，`prefs` / `window_state_io` 共用判定）。
///
/// - 缺失 ⇒ `Some(0)`：历史文件（v0），按兼容迁移处理；
/// - 存在但非无符号整数（字符串 / 负数 / 小数）⇒ `None`：**损坏，fail-closed**，
///   不按 v0 混过去（避免语义不明的文件被误当历史格式接受）。
pub(crate) fn schema_version(value: &serde_json::Value) -> Option<u64> {
    match value.get("schema_version") {
        None => Some(0),
        Some(v) => v.as_u64(),
    }
}

/// 同目录伴生文件路径（完整文件名追加后缀）。
///
/// 不能用 `with_extension`：`a.json` / `a.toml` 会被折叠成同一个 `a.tmp` / `a.bak`，
/// 两份配置同目录时会互相覆盖临时文件和备份。
pub(crate) fn sibling_path(path: &Path, suffix: &str) -> PathBuf {
    let mut name = path
        .file_name()
        .map(|n| n.to_os_string())
        .unwrap_or_else(|| std::ffi::OsString::from("config"));
    name.push(suffix);
    path.with_file_name(name)
}

/// 上一份可用配置副本路径（`<完整文件名>.bak`）。
pub(crate) fn backup_path(path: &Path) -> PathBuf {
    sibling_path(path, ".bak")
}

/// 用 `body` 原子替换 `path`；目标不存在时直接创建。
pub(crate) fn write_replacing(path: &Path, body: &str) -> io::Result<()> {
    if let Some(dir) = path.parent() {
        fs::create_dir_all(dir)?;
    }
    // PR-22：跨进程互斥。双实例同时写同一偏好时串行化，避免 `.bak`/临时文件交错丢更新。
    let _lock = crate::fs_lock::FileLock::acquire(path)?;
    let tmp = sibling_path(path, ".tmp");
    write_and_sync(&tmp, body)?;

    // 首次创建：无需备份；改名失败时清理临时文件。
    if !path.exists() {
        return match fs::rename(&tmp, path) {
            Ok(()) => Ok(()),
            Err(e) => {
                let _ = fs::remove_file(&tmp);
                Err(e)
            }
        };
    }

    let backup = backup_path(path);
    // 旧备份占用属真实 I/O 失败：如实上抛（此前忽略错误，随后 rename 失败原因难以定位）。
    match fs::remove_file(&backup) {
        Ok(()) => {}
        Err(e) if e.kind() == io::ErrorKind::NotFound => {}
        Err(e) => {
            let _ = fs::remove_file(&tmp);
            return Err(e);
        }
    }
    if let Err(e) = fs::rename(path, &backup) {
        let _ = fs::remove_file(&tmp);
        return Err(e);
    }
    match fs::rename(&tmp, path) {
        // 成功：`.bak` 保留为「上一份可用副本」，供损坏回退（PR-21）。
        Ok(()) => Ok(()),
        Err(e) => {
            // 新文件未能就位：把旧文件还原，避免配置丢失。
            let _ = fs::remove_file(&tmp);
            match fs::rename(&backup, path) {
                Ok(()) => Err(e),
                Err(restore) => Err(io::Error::new(
                    e.kind(),
                    format!(
                        "新文件替换失败（{e}），旧文件还原亦失败（{restore}）；备份保留在 {}",
                        backup.display()
                    ),
                )),
            }
        }
    }
}

/// 写临时文件并 `sync_all` 落盘（PR-21「flush 后替换」）；
/// 失败时清理半截临时文件，不留脏文件给下一次替换。
fn write_and_sync(tmp: &Path, body: &str) -> io::Result<()> {
    let mut f = fs::File::create(tmp)?;
    let result = f.write_all(body.as_bytes()).and_then(|()| f.sync_all());
    drop(f);
    if let Err(e) = result {
        let _ = fs::remove_file(tmp);
        return Err(e);
    }
    Ok(())
}

#[cfg(test)]
mod tests;
