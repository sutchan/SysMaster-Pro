//! `--elevated` 子进程入口：先消费握手，再做白名单参数复核与原生分发。

use std::path::PathBuf;

use sm_elevate::{consume_handshake, validate_args, WhitelistedOp};

fn handshake_path(args: &[String]) -> Result<PathBuf, String> {
    // `args` 含 argv[0]（可执行文件路径），提权参数从下标 1 起解析。
    match args.get(1..) {
        Some([flag, op, path, rest @ ..]) if flag == "--elevated" => {
            let op = WhitelistedOp::parse(op).ok_or("拒绝非白名单提权操作")?;
            validate_args(op, rest)?;
            Ok(PathBuf::from(path))
        }
        _ => Err("提权参数格式应为 --elevated <op> <handshake> <args...>".into()),
    }
}

/// 返回 Some(exit_code) 表示这是提权子进程；普通 UI 启动返回 None。
pub fn run_if_elevated(args: std::env::Args) -> Option<i32> {
    let args: Vec<String> = args.collect();
    if !args.get(1).is_some_and(|v| v == "--elevated") {
        return None;
    }
    let result = dispatch(&args);
    let (code, status) = match result {
        Ok(()) => (0, "ok".to_string()),
        Err(e) => (
            1,
            format!(
                "failed: {}",
                sm_core::maintenance::log::LogManager::sanitize_line(&e)
            ),
        ),
    };
    if let Some(dir) = std::env::var_os("LOCALAPPDATA") {
        let dir = PathBuf::from(dir).join("SysMaster-Pro").join("elevation");
        let _ = std::fs::create_dir_all(&dir);
        let _ = std::fs::write(dir.join("last-result.log"), format!("{status}\n"));
    }
    Some(code)
}

fn dispatch(args: &[String]) -> Result<(), String> {
    let path = handshake_path(args)?;
    let token = consume_handshake(&path)?;
    // 握手文件已被 consume 原子消费；这里只核验刚恢复的 token 未被篡改/过期。
    let value = token.value();
    if !token.verify(value) {
        return Err("提权 token 已过期或无效".into());
    }
    if !token.consume(value) {
        return Err("提权 token 重放".into());
    }
    let op = WhitelistedOp::parse(&args[2]).ok_or("拒绝非白名单提权操作")?;
    let rest = &args[4..];
    validate_args(op, rest)?;
    match op {
        WhitelistedOp::CleanJunk => sm_sys::clean_junk().map(|_| ()),
        WhitelistedOp::TrimMemory => sm_sys::trim_memory().map(|_| ()),
        WhitelistedOp::DisableStartupItem => {
            let result = sm_sys::toggle_startup_item(&rest[0], false);
            if result.ok {
                Ok(())
            } else {
                Err(result.message)
            }
        }
        WhitelistedOp::DeleteFile => {
            std::fs::remove_file(&rest[0]).map_err(|e| format!("删除白名单文件失败：{e}"))
        }
        WhitelistedOp::SetServiceStart => sm_sys::set_service_start(&rest[0], rest[1] == "1"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn elevated_parser_rejects_unknown_op_and_bad_args() {
        assert!(handshake_path(&[
            "sm-ui".into(),
            "--elevated".into(),
            "bogus".into(),
            "x".into()
        ])
        .is_err());
        assert!(handshake_path(&[
            "sm-ui".into(),
            "--elevated".into(),
            "clean_junk".into(),
            "x".into(),
            "extra".into()
        ])
        .is_err());
    }

    #[test]
    fn elevated_parser_accepts_whitelisted_shape() {
        assert!(handshake_path(&[
            "sm-ui".into(),
            "--elevated".into(),
            "trim_memory".into(),
            "x".into()
        ])
        .is_ok());
    }
}
