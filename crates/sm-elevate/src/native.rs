//! Windows runas 拉起与错误映射；参数按 CommandLineToArgvW 规则引用。

use std::path::Path;

use super::{handshake, ElevationToken, WhitelistedOp};
use windows::Win32::UI::Shell::{ShellExecuteExW, SEE_MASK_NOASYNC, SHELLEXECUTEINFOW};
use windows::Win32::UI::WindowsAndMessaging::SW_SHOWNORMAL;

pub(super) fn spawn(
    op: WhitelistedOp,
    token: &ElevationToken,
    args: &[String],
) -> Result<String, String> {
    if !token.verify(token.value()) {
        return Err("提权 token 为空、已过期或无效".into());
    }
    // 一次性消费父进程握手；UAC 取消后必须重新申请，不能重放同一 token。
    if !token.consume(token.value()) {
        return Err("提权 token 已消费或已过期".into());
    }
    let handshake = handshake::prepare(token)?;
    let exe = std::env::current_exe().map_err(|e| format!("无法定位当前程序：{e}"))?;
    let mut raw = format!(
        "\"{}\" --elevated {} \"{}\"",
        exe.display(),
        op.as_str(),
        handshake.display()
    );
    for arg in args {
        raw.push(' ');
        raw.push_str(&quote_arg(arg));
    }
    let mut wide: Vec<u16> = raw.encode_utf16().chain(Some(0)).collect();
    let exe_wide: Vec<u16> = exe
        .as_os_str()
        .to_string_lossy()
        .encode_utf16()
        .chain(Some(0))
        .collect();
    let verb: Vec<u16> = "runas\0".encode_utf16().collect();
    let dir = exe.parent().unwrap_or_else(|| Path::new("."));
    let dir_wide: Vec<u16> = dir
        .as_os_str()
        .to_string_lossy()
        .encode_utf16()
        .chain(Some(0))
        .collect();
    let mut info = SHELLEXECUTEINFOW {
        cbSize: std::mem::size_of::<SHELLEXECUTEINFOW>() as u32,
        fMask: SEE_MASK_NOASYNC,
        hwnd: Default::default(),
        lpVerb: windows::core::PCWSTR(verb.as_ptr()),
        lpFile: windows::core::PCWSTR(exe_wide.as_ptr()),
        lpParameters: windows::core::PCWSTR(wide.as_mut_ptr()),
        lpDirectory: windows::core::PCWSTR(dir_wide.as_ptr()),
        nShow: SW_SHOWNORMAL.0,
        ..Default::default()
    };
    let ok = unsafe { ShellExecuteExW(&mut info) };
    if let Err(error) = ok {
        handshake::discard(&handshake);
        let code = error.code().0 as u32;
        if code == 1223 {
            return Err("用户取消了 UAC 提权".into());
        }
        return Err(format!("UAC 提权启动失败（Win32 {code}）"));
    }
    Ok("提权请求已交由系统确认".into())
}

/// 禁止拼接 shell 命令；反斜杠与引号按 Win32  argv 语义转义。
fn quote_arg(arg: &str) -> String {
    let mut out = String::from("\"");
    let mut slashes = 0usize;
    for ch in arg.chars() {
        match ch {
            '\\' => slashes += 1,
            '"' => {
                out.push_str(&"\\".repeat(slashes * 2 + 1));
                out.push('"');
                slashes = 0;
            }
            _ => {
                out.push_str(&"\\".repeat(slashes));
                slashes = 0;
                out.push(ch);
            }
        }
    }
    out.push_str(&"\\".repeat(slashes * 2));
    out.push('"');
    out
}

#[cfg(test)]
mod tests {
    use super::quote_arg;

    #[test]
    fn quotes_arguments_without_shell() {
        assert_eq!(quote_arg("plain"), "\"plain\"");
        assert_eq!(quote_arg("a b"), "\"a b\"");
        assert_eq!(quote_arg("a\\\""), "\"a\\\\\\\"\"");
    }
}
