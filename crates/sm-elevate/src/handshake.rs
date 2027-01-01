//! 跨进程一次性握手：随机 token 只写入当前用户配置目录，不出现在命令行。

use std::fs::{self, OpenOptions};
use std::io::{Read, Write};
use std::path::{Path, PathBuf};
use std::time::Duration;

use super::token::ElevationToken;

const FILE: &str = "elevation-handshake";
const CLAIMED: &str = "elevation-claimed";
const MAX_FILE: u64 = 256;

fn dir() -> Result<PathBuf, String> {
    std::env::var_os("LOCALAPPDATA")
        .map(PathBuf::from)
        .map(|p| p.join("SysMaster-Pro").join("elevation"))
        .ok_or_else(|| "LOCALAPPDATA 缺失，无法创建提权握手".to_string())
}

/// 父进程写入握手文件；create_new 防止复用/预置文件，权限继承用户目录 ACL。
///
/// 仅在 `feature = "native"` 下由 `native::spawn` 调用；非 native 构建保留 API 但标
/// `allow(dead_code)`，以免 `clippy -D warnings` 把未启用的接线判成死代码。
#[cfg_attr(not(feature = "native"), allow(dead_code))]
pub fn prepare(token: &ElevationToken) -> Result<PathBuf, String> {
    let dir = dir()?;
    fs::create_dir_all(&dir).map_err(|e| format!("创建提权目录失败：{e}"))?;
    let path = dir.join(FILE);
    let claimed = dir.join(CLAIMED);
    // 单实例宿主保证同一时刻只有一个提权请求；清理上次异常退出遗留。
    let _ = fs::remove_file(&path);
    let _ = fs::remove_file(&claimed);
    let mut file = OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(&path)
        .map_err(|e| format!("创建提权握手失败：{e}"))?;
    let body = format!("{}\n{}", token.value(), token.remaining().as_secs());
    file.write_all(body.as_bytes())
        .and_then(|_| file.sync_all())
        .map_err(|e| format!("写入提权握手失败：{e}"))?;
    Ok(path)
}

/// 子进程先原子改名为 claimed，再读取；并发子进程至多一个成功。
pub fn consume(expected_path: &Path) -> Result<ElevationToken, String> {
    let expected = dir()?.join(FILE);
    let meta = fs::symlink_metadata(expected_path).map_err(|e| format!("提权握手路径无效：{e}"))?;
    if meta.file_type().is_symlink() || !meta.is_file() {
        return Err("拒绝链接或非普通文件握手".into());
    }
    let canonical = expected_path
        .canonicalize()
        .map_err(|e| format!("提权握手路径无效：{e}"))?;
    let expected_dir = dir()?
        .canonicalize()
        .map_err(|e| format!("提权目录无效：{e}"))?;
    if canonical != expected.canonicalize().unwrap_or(expected)
        || expected_path.parent().and_then(|p| p.canonicalize().ok()) != Some(expected_dir)
    {
        return Err("拒绝非标准提权握手路径".into());
    }
    let claimed = dir()?.join(CLAIMED);
    fs::rename(&canonical, &claimed).map_err(|e| format!("提权握手已消费或不存在：{e}"))?;
    let result = read_claimed(&claimed);
    let _ = fs::remove_file(&claimed);
    result
}

fn read_claimed(path: &Path) -> Result<ElevationToken, String> {
    let mut file = fs::File::open(path).map_err(|e| format!("读取提权握手失败：{e}"))?;
    let mut bytes = Vec::new();
    (&mut file)
        .take(MAX_FILE + 1)
        .read_to_end(&mut bytes)
        .map_err(|e| format!("读取提权握手失败：{e}"))?;
    if bytes.len() as u64 > MAX_FILE {
        return Err("提权握手过长".into());
    }
    let text = std::str::from_utf8(&bytes).map_err(|_| "提权握手不是 UTF-8")?;
    let mut lines = text.lines();
    let value = lines.next().ok_or("提权握手缺少 token")?.to_string();
    let secs: u64 = lines
        .next()
        .ok_or("提权握手缺少期限")?
        .parse()
        .map_err(|_| "期限非法")?;
    if lines.next().is_some() || value.len() != 64 || !value.bytes().all(|b| b.is_ascii_hexdigit())
    {
        return Err("提权握手格式非法".into());
    }
    Ok(ElevationToken::from_remaining(
        value,
        Duration::from_secs(secs),
    ))
}

/// 父进程侧清理残留握手文件（`native::spawn` 失败/结束后调用）。
#[cfg_attr(not(feature = "native"), allow(dead_code))]
pub fn discard(path: &Path) {
    let _ = fs::remove_file(path);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rejects_non_standard_path() {
        assert!(consume(Path::new("elsewhere")).is_err());
    }
}
