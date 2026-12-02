//! crates/sm-core/src/fs_lock.rs v1.8.224 — 配置写跨进程互斥锁（PR-22）
//!
//! 双实例同时写同一份偏好 / 窗口状态时，`临时文件 + 替换` 仍可能交错：
//! A 改写 `.bak`、B 同时改写同名临时文件，最终可能丢更新。本模块用
//! `<目标>.lock` 的 `create_new`（NTFS 原子语义）做**协作锁**，写操作串行化。
//!
//! 边界：这是协作锁，只能约束同样走本模块的写入方；不防御恶意进程。
//! 崩溃遗留锁超过 [`STALE_AFTER`] 视为陈旧并回收；等待上限 [`WAIT_TIMEOUT`]，
//! 超时如实返回错误，调用方不静默覆盖。
//!
//! v1.8.225：
//! - 锁文件名改为**完整文件名追加 `.lock`**（`a.json.lock` / `a.toml.lock` 不再共用 `a.lock`）；
//! - 锁内写入 `PID + 实例 token`，`Drop` 只删除 token 仍属于自己的锁文件，
//!   避免自己的锁被陈旧回收后误删新持有者的锁；
//! - 建锁后写 PID/token 失败时清理已创建的锁文件，不留下永久阻塞的孤儿锁。

use std::ffi::OsString;
use std::fs::{self, OpenOptions};
use std::io::{self, Write};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, Ordering};
use std::thread;
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

/// 等待锁的最长时间。
pub const WAIT_TIMEOUT: Duration = Duration::from_secs(2);
/// 崩溃遗留锁的回收阈值。
pub const STALE_AFTER: Duration = Duration::from_secs(10 * 60);
const RETRY_INTERVAL: Duration = Duration::from_millis(25);

/// 持有中的锁；`Drop` 时先核对 token，再删除锁文件（只删自己创建的那一个）。
#[derive(Debug)]
pub struct FileLock {
    path: PathBuf,
    token: String,
}

impl FileLock {
    /// 获取 `target` 对应的写锁（锁文件为 `<target>.lock`）。
    pub fn acquire(target: &Path) -> io::Result<Self> {
        let path = lock_path(target);
        if let Some(dir) = path.parent() {
            fs::create_dir_all(dir)?;
        }
        let deadline = Instant::now() + WAIT_TIMEOUT;
        loop {
            match create_lock(&path) {
                Ok(token) => return Ok(Self { path, token }),
                Err(e) if e.kind() == io::ErrorKind::AlreadyExists => {
                    // 陈旧锁（进程崩溃未 Drop）：超过阈值即回收一次。
                    if is_stale(&path) {
                        let _ = fs::remove_file(&path);
                        continue;
                    }
                    if Instant::now() >= deadline {
                        return Err(io::Error::new(
                            io::ErrorKind::WouldBlock,
                            "配置文件正被另一实例写入，等待超时",
                        ));
                    }
                    thread::sleep(RETRY_INTERVAL);
                }
                Err(e) => return Err(e),
            }
        }
    }
}

impl Drop for FileLock {
    fn drop(&mut self) {
        // 只删除仍由本实例持有的锁：陈旧回收后路径可能已被别的进程重新创建。
        if let Ok(body) = fs::read_to_string(&self.path) {
            if body.trim() == owner_line(&self.token) {
                let _ = fs::remove_file(&self.path);
            }
        }
    }
}

/// 锁文件路径：完整文件名后追加 `.lock`（保留原扩展名，避免 a.json / a.toml 争用同一把锁）。
fn lock_path(target: &Path) -> PathBuf {
    let mut name = target
        .file_name()
        .map(OsString::from)
        .unwrap_or_else(|| OsString::from("config"));
    name.push(".lock");
    target.with_file_name(name)
}

/// 当前进程 + 本次持锁的 owner 标识。
fn owner_line(token: &str) -> String {
    format!("{} {}", std::process::id(), token)
}

/// 生成进程内唯一的持锁 token。
fn new_token() -> String {
    static COUNTER: AtomicU64 = AtomicU64::new(0);
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_nanos())
        .unwrap_or(0);
    format!("{nanos}-{}", COUNTER.fetch_add(1, Ordering::Relaxed))
}

fn create_lock(path: &Path) -> io::Result<String> {
    let token = new_token();
    let mut f = OpenOptions::new().write(true).create_new(true).open(path)?;
    let body = format!("{}\n", owner_line(&token));
    // 凭证写失败 ⇒ 删除刚创建的锁文件；否则该文件会一直存在并阻塞后续写入。
    if let Err(e) = f.write_all(body.as_bytes()).and_then(|_| f.sync_all()) {
        drop(f);
        let _ = fs::remove_file(path);
        return Err(e);
    }
    Ok(token)
}

fn is_stale(path: &Path) -> bool {
    let Ok(meta) = fs::metadata(path) else {
        return false;
    };
    let Ok(modified) = meta.modified() else {
        return false;
    };
    SystemTime::now()
        .duration_since(modified)
        .map(|age| age > STALE_AFTER)
        .unwrap_or(false)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn second_acquire_is_serialized_then_succeeds_after_drop() {
        let dir = tempfile::tempdir().expect("tempdir");
        let target = dir.path().join("prefs.json");
        let first = FileLock::acquire(&target).expect("first lock");
        // 同进程第二次获取会等到超时（不静默成功）。
        let second = FileLock::acquire(&target);
        assert!(second.is_err(), "持锁期间不得重复获取");
        drop(first);
        FileLock::acquire(&target).expect("释放后可获取");
    }

    #[test]
    fn stale_lock_is_reclaimed() {
        let dir = tempfile::tempdir().expect("tempdir");
        let target = dir.path().join("prefs.json");
        let lock_path = target.with_file_name("prefs.json.lock");
        fs::write(&lock_path, "99999").expect("seed");
        // 把 mtime 拨到 20 分钟前，模拟崩溃遗留。
        let old = SystemTime::now() - Duration::from_secs(20 * 60);
        let file = OpenOptions::new()
            .write(true)
            .open(&lock_path)
            .expect("open");
        file.set_times(fs::FileTimes::new().set_modified(old))
            .expect("set mtime");
        drop(file);
        FileLock::acquire(&target).expect("陈旧锁应被回收");
    }

    #[test]
    fn lock_names_do_not_collide_across_extensions() {
        let dir = tempfile::tempdir().expect("tempdir");
        let json = dir.path().join("a.json");
        let toml = dir.path().join("a.toml");
        assert_ne!(lock_path(&json), lock_path(&toml));
        assert_eq!(lock_path(&json), dir.path().join("a.json.lock"));
    }

    #[test]
    fn drop_keeps_a_lock_replaced_by_another_owner() {
        let dir = tempfile::tempdir().expect("tempdir");
        let target = dir.path().join("prefs.json");
        let first = FileLock::acquire(&target).expect("first lock");
        let path = first.path.clone();
        // 模拟「本实例的锁被陈旧回收，另一进程随后持锁」。
        fs::write(&path, "12345 foreign-token\n").expect("foreign lock");
        drop(first);
        assert!(path.exists(), "Drop 不得删除其他实例的锁");
    }
}
