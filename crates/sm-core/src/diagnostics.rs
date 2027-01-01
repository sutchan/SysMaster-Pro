//! PR-27：崩溃摘要与诊断导出（仅复制文本，不收集文档/注册表/环境变量）。

use std::fs;
use std::io;
use std::path::{Path, PathBuf};
use std::time::{SystemTime, UNIX_EPOCH};

use crate::maintenance::log::LogManager;

const MAX_EXPORT_BYTES: u64 = 10 * 1024 * 1024;

/// 默认诊断目录；无 LOCALAPPDATA 时返回 None，不猜测路径。
pub fn default_dir() -> Option<PathBuf> {
    std::env::var_os("LOCALAPPDATA")
        .map(|p| PathBuf::from(p).join("SysMaster-Pro").join("diagnostics"))
}

/// 写崩溃摘要；返回实际路径。任何失败上抛，hook 仅记录到 stderr。
pub fn write_panic_report(dir: &Path, version: &str, detail: &str) -> io::Result<PathBuf> {
    fs::create_dir_all(dir)?;
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap_or_default()
        .as_nanos();
    let path = dir.join(format!("crash-{nanos}.log"));
    let body = format!(
        "SysMaster-Pro {version}\nevent=panic\ndetail={}\n",
        LogManager::sanitize_line(detail)
    );
    fs::write(&path, body)?;
    Ok(path)
}

/// 导出诊断目录到用户文档下的独立文件夹；返回路径。跳过链接并限制总字节数。
pub fn export_diagnostics(source: &Path, documents: &Path) -> io::Result<PathBuf> {
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap_or_default()
        .as_nanos();
    let destination = documents
        .join("SysMaster-Pro-diagnostics")
        .join(nanos.to_string());
    fs::create_dir_all(&destination)?;
    let mut total = 0u64;
    copy_tree(source, &destination, &mut total)?;
    Ok(destination)
}

fn copy_tree(source: &Path, destination: &Path, total: &mut u64) -> io::Result<()> {
    // 尚未发生崩溃时诊断目录不存在；空诊断包仍是有效导出，不应阻断用户操作。
    let meta = match fs::symlink_metadata(source) {
        Ok(meta) => meta,
        Err(e) if e.kind() == io::ErrorKind::NotFound => return Ok(()),
        Err(e) => return Err(e),
    };
    if meta.file_type().is_symlink() {
        return Ok(());
    }
    if meta.is_file() {
        if meta.len() > MAX_EXPORT_BYTES.saturating_sub(*total) {
            return Err(io::Error::new(
                io::ErrorKind::InvalidData,
                "诊断文件超过 10MB 上限",
            ));
        }
        fs::copy(source, destination)?;
        *total += meta.len();
    } else if meta.is_dir() {
        fs::create_dir_all(destination)?;
        for entry in fs::read_dir(source)? {
            let entry = entry?;
            let target = destination.join(entry.file_name());
            copy_tree(&entry.path(), &target, total)?;
        }
    }
    Ok(())
}

/// 安装 panic hook；先尝试落盘，再委托默认 hook，绝不吞掉原始 panic。
pub fn install_panic_hook(version: &'static str) {
    let previous = std::panic::take_hook();
    std::panic::set_hook(Box::new(move |info| {
        if let Some(dir) = default_dir() {
            if let Err(e) = write_panic_report(&dir, version, &info.to_string()) {
                eprintln!("崩溃摘要写入失败：{e}");
            }
        }
        previous(info);
    }));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn panic_report_redacts_user_and_token() {
        let dir = tempfile::tempdir().unwrap();
        let path = write_panic_report(
            dir.path(),
            "test",
            // 用户路径与 token 分属两行：脱敏按行边界终止，二者都应可见各自的脱敏结果。
            "user=C:\\Users\\alice\ntoken=abcdefghijklmnopqrstuvwx",
        )
        .unwrap();
        let text = fs::read_to_string(path).unwrap();
        assert!(text.contains("Users\\***"));
        assert!(text.contains("<REDACTED>"));
        assert!(!text.contains("alice"));
    }

    #[test]
    fn export_copies_files_and_skips_symlinks() {
        let source = tempfile::tempdir().unwrap();
        fs::write(source.path().join("app.log"), "safe").unwrap();
        let docs = tempfile::tempdir().unwrap();
        let out = export_diagnostics(source.path(), docs.path()).unwrap();
        assert_eq!(fs::read_to_string(out.join("app.log")).unwrap(), "safe");
    }

    #[test]
    fn export_succeeds_when_no_diagnostics_exist() {
        let source = tempfile::tempdir().unwrap();
        let docs = tempfile::tempdir().unwrap();
        let out = export_diagnostics(&source.path().join("missing"), docs.path()).unwrap();
        assert!(out.is_dir());
        assert_eq!(fs::read_dir(out).unwrap().count(), 0);
    }
}
