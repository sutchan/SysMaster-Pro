//! 提权参数校验单测：注入面、路径越界、服务名与 0/1 口径。

use super::{validate_args, ALLOWED_PATH_PREFIXES};
use crate::ops::WhitelistedOp;
use std::path::Path;

fn v(op: WhitelistedOp, args: &[&str]) -> Result<(), String> {
    let owned: Vec<String> = args.iter().map(|s| s.to_string()).collect();
    validate_args(op, &owned)
}

#[test]
fn rejects_empty_oversized_and_control_args() {
    assert!(v(WhitelistedOp::CleanJunk, &[""]).is_err(), "空串必须拒绝");
    let long = "a".repeat(1025);
    assert!(v(WhitelistedOp::DisableStartupItem, &[&long]).is_err());
    assert!(v(WhitelistedOp::DisableStartupItem, &["a\nb"]).is_err());
    assert!(v(WhitelistedOp::DisableStartupItem, &["a\0b"]).is_err());
}

#[test]
fn no_payload_ops_accept_no_arguments_only() {
    assert!(v(WhitelistedOp::CleanJunk, &[]).is_ok());
    assert!(v(WhitelistedOp::TrimMemory, &[]).is_ok());
    assert!(v(WhitelistedOp::CleanJunk, &["x"]).is_err());
    assert!(v(WhitelistedOp::TrimMemory, &["x"]).is_err());
}

#[test]
fn startup_item_ids_reject_traversal_and_separators() {
    assert!(v(WhitelistedOp::DisableStartupItem, &["lnk:user:Name"]).is_ok());
    assert!(v(WhitelistedOp::DisableStartupItem, &[]).is_err());
    assert!(v(WhitelistedOp::DisableStartupItem, &["a", "b"]).is_err());
    for bad in ["lnk:user:../x", "reg:HKCU\\A", "folder/user/x"] {
        assert!(
            v(WhitelistedOp::DisableStartupItem, &[bad]).is_err(),
            "{bad}"
        );
    }
}

#[test]
fn service_start_requires_name_shape_and_zero_or_one() {
    assert!(v(WhitelistedOp::SetServiceStart, &["Spooler", "1"]).is_ok());
    assert!(v(WhitelistedOp::SetServiceStart, &["My-Svc_1", "0"]).is_ok());
    assert!(v(WhitelistedOp::SetServiceStart, &["Spooler"]).is_err());
    assert!(v(WhitelistedOp::SetServiceStart, &["Spooler.exe", "1"]).is_err());
    assert!(v(WhitelistedOp::SetServiceStart, &["Spooler", "2"]).is_err());
    assert!(v(WhitelistedOp::SetServiceStart, &["Spooler", "true"]).is_err());
}

#[test]
fn delete_file_enforces_whitelist_roots() {
    let temp = std::env::var("TEMP").expect("TEMP 必存在");
    let inside = "%TEMP%\\sm-validate-nested\\file.tmp";
    assert!(
        v(WhitelistedOp::DeleteFile, &[inside]).is_ok(),
        "白名单子路径应放行"
    );

    assert!(
        v(WhitelistedOp::DeleteFile, &["%TEMP%"]).is_err(),
        "白名单根本身不放行"
    );
    assert!(v(WhitelistedOp::DeleteFile, &["..\\x"]).is_err());
    assert!(v(WhitelistedOp::DeleteFile, &[&format!("{temp}\\..\\..\\x")]).is_err());
    assert!(v(WhitelistedOp::DeleteFile, &["C:\\Windows\\notepad.exe"]).is_err());
    assert!(v(WhitelistedOp::DeleteFile, &["%NO_SUCH_VAR_9f3c%\\x"]).is_err());
    assert!(v(WhitelistedOp::DeleteFile, &[]).is_err());
}

#[test]
fn whitelist_prefixes_are_the_documented_three() {
    assert_eq!(ALLOWED_PATH_PREFIXES.len(), 3);
    assert!(ALLOWED_PATH_PREFIXES.iter().all(|p| p.starts_with('%')));
}

#[test]
fn relative_path_without_parent_resolution_is_rejected() {
    // 相对路径不会被当作绝对白名单命中；解析后仍落在白名单外 ⇒ 拒绝。
    assert!(super::resolve_existing_target(Path::new("sm-validate-rel")).is_some());
    assert!(v(WhitelistedOp::DeleteFile, &["sm-validate-rel"]).is_err());
}
