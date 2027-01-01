//! PR-15：SEC-001/003/005/011/012/013 的可执行回归。

use sm_elevate::{issue_token, validate_args, WhitelistedOp};

#[test]
fn sec001_arbitrary_command_and_control_arguments_are_rejected() {
    assert!(WhitelistedOp::parse("cmd.exe /c whoami").is_none());
    assert!(validate_args(WhitelistedOp::CleanJunk, &["x".into()]).is_err());
    assert!(validate_args(
        WhitelistedOp::SetServiceStart,
        &["svc\0evil".into(), "1".into()]
    )
    .is_err());
}

#[test]
fn sec003_only_whitelisted_operations_and_arity_are_accepted() {
    for op in [
        WhitelistedOp::CleanJunk,
        WhitelistedOp::TrimMemory,
        WhitelistedOp::DisableStartupItem,
        WhitelistedOp::DeleteFile,
        WhitelistedOp::SetServiceStart,
    ] {
        assert_eq!(WhitelistedOp::parse(op.as_str()), Some(op));
    }
    assert!(validate_args(WhitelistedOp::DeleteFile, &[]).is_err());
    assert!(validate_args(WhitelistedOp::SetServiceStart, &["svc".into()]).is_err());
}

#[test]
fn sec005_traversal_and_exact_whitelist_root_are_rejected() {
    let Ok(temp) = std::env::var("TEMP") else {
        return;
    };
    assert!(validate_args(WhitelistedOp::DeleteFile, &[format!("{temp}\\..\\x")]).is_err());
    assert!(validate_args(WhitelistedOp::DeleteFile, std::slice::from_ref(&temp)).is_err());
    assert!(validate_args(
        WhitelistedOp::DeleteFile,
        &[format!("{temp}\\sub\\file.tmp")]
    )
    .is_ok());
}

#[test]
fn sec011_same_prefix_sibling_is_rejected() {
    let Ok(temp) = std::env::var("TEMP") else {
        return;
    };
    assert!(validate_args(WhitelistedOp::DeleteFile, &[format!("{temp}Evil\\payload")]).is_err());
}

#[test]
fn sec012_tokens_are_random_hex_and_empty_is_rejected() {
    let token = issue_token();
    assert_eq!(token.value().len(), 64);
    assert!(token.value().chars().all(|c| c.is_ascii_hexdigit()));
    assert!(!token.verify(""));
    assert!(!token.verify(&"0".repeat(64)));
}

#[test]
fn sec013_missing_environment_variable_is_rejected() {
    assert!(validate_args(
        WhitelistedOp::DeleteFile,
        &["%SYSTEMMASTER_MISSING%\\payload".into()]
    )
    .is_err());
}

#[test]
fn sec003_token_is_atomically_consumed() {
    let token = issue_token();
    assert!(token.consume(token.value()));
    assert!(!token.consume(token.value()));
}

#[test]
fn sec003_tampered_token_does_not_consume_valid_token() {
    let token = issue_token();
    assert!(!token.consume("forged"));
    assert!(token.consume(token.value()));
}
