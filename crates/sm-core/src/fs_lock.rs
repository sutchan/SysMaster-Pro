//! crates/sm-core/src/fs_lock.rs v1.8.224 — 配置写跨进程互斥锁（PR-22）
//!
//! 双实例同时写同一份偏好 / 窗口状态时，`临时文件 + 替换` 仍可能交错：
//! A 改写 `.bak`、B 同时改写同名临时文件，最终可能丢更新。本模块用
//! `<目标>.lock` 的 `create_new`（NTFS 原子语义）做**协作锁**，写操作串行化。
//!
//! 边界：这是协作锁，只能约束同样走本模块的写入方；不防御恶意进程。
//! 崩溃遗留锁超过 [`STALE_AFTER`] 视为陈旧并回收；等待上限 [`WAIT_TIMEOUT`]，
//! 超时如实返回错误，调用方不静默覆盖。

use std::fs::{self, OpenOptions};
use std::io::{self, Write};
use std::path::{Path, PathBuf};
use std::thread;
use std::time::{Duration, Instant, SystemTime};

/// 等待锁的最长时间。
pub const WAIT_TIMEOUT: Duration = Duration::from_secs(2);
/// 崩溃遗留锁的回收阈值。
pub const STALE_AFTER: Duration = Duration::from_secs(10 * 60);
const RETRY_INTERVAL: Duration = Duration::from_millis(25);

/// 持有中的锁；`Drop` 时删除锁文件（只删自己创建的那一个）。
#[derive(Debug)]
pub struct FileLock {
    path: PathBuf,
}

impl FileLock {
    /// 获取 `target` 对应的写锁（锁文件为 `<target>.lock`）。
    pub fn acquire(target: &Path) -> io::Result<Self> {
        let path = target.with_extension("lock");
        if let Some(dir) = path.parent() {
            fs::create_dir_all(dir)?;
        }
        let deadline = Instant::now() + WAIT_TIMEOUT;
        loop {
            match create_lock(&path) {
                Ok(()) => return Ok(Self { path }),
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
        let _ = fs::remove_file(&self.path);
    }
}

fn create_lock(path: &Path) -> io::Result<()> {
    let mut f = OpenOptions::new().write(true).create_new(true).open(path)?;
    let pid = std::process::id();
    writeln!(f, "{pid}")?;
    f.sync_all()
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
        let lock_path = target.with_extension("lock");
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
}
