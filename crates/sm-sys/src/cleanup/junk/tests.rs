//! 垃圾清理原语单测：只验证纯逻辑与临时目录内的行为，**不触碰**真实白名单 Temp 目录
//! （避免测试把 CI 机器上的临时文件真的移进回收站）。

use super::{entry_size, expand_env, is_reparse_point, recycle_move, walk_bytes};

#[test]
fn expand_env_resolves_temp_and_windir() {
    if let Ok(temp) = std::env::var("TEMP") {
        assert_eq!(expand_env("%TEMP%\\sub"), format!("{temp}\\sub"));
    }
    if let Ok(windir) = std::env::var("WINDIR") {
        assert_eq!(expand_env("%WINDIR%\\Temp"), format!("{windir}\\Temp"));
    }
}

#[test]
fn expand_env_keeps_unknown_placeholders() {
    assert_eq!(expand_env("%UNKNOWN%\\x"), "%UNKNOWN%\\x");
    assert_eq!(expand_env("C:\\plain"), "C:\\plain");
}

#[test]
fn walk_bytes_counts_files_and_sums_sizes() {
    let dir = tempfile::tempdir().unwrap();
    std::fs::create_dir_all(dir.path().join("nested")).unwrap();
    std::fs::write(dir.path().join("a.txt"), b"12345").unwrap();
    std::fs::write(dir.path().join("nested").join("b.bin"), vec![0u8; 7]).unwrap();
    assert_eq!(walk_bytes(dir.path()), (2, 12));
}

#[test]
fn walk_bytes_tolerates_missing_dir() {
    let dir = tempfile::tempdir().unwrap();
    assert_eq!(walk_bytes(&dir.path().join("missing")), (0, 0));
}

#[test]
fn entry_size_distinguishes_file_dir_and_missing() {
    let dir = tempfile::tempdir().unwrap();
    let file = dir.path().join("f.txt");
    std::fs::write(&file, b"abcd").unwrap();
    assert_eq!(entry_size(&file), (1, 4));

    let sub = dir.path().join("sub");
    std::fs::create_dir_all(&sub).unwrap();
    std::fs::write(sub.join("x"), b"ab").unwrap();
    std::fs::write(sub.join("y"), b"abc").unwrap();
    assert_eq!(entry_size(&sub), (2, 5));

    assert_eq!(entry_size(&dir.path().join("missing")), (0, 0));
}

#[test]
fn is_reparse_point_false_for_regular_true_when_missing() {
    let dir = tempfile::tempdir().unwrap();
    let file = dir.path().join("plain.txt");
    std::fs::write(&file, b"x").unwrap();
    assert!(!is_reparse_point(&file));
    // 无法确认类型 ⇒ fail-closed 视为 reparse point（跳过，不误删）。
    assert!(is_reparse_point(&dir.path().join("missing")));
}

#[test]
fn recycle_move_relocates_file_to_recycle_bin() {
    let dir = tempfile::tempdir().unwrap();
    let file = dir.path().join("sysmaster-pro-junk.txt");
    std::fs::write(&file, b"junk").unwrap();
    assert!(recycle_move(file.to_string_lossy().as_ref()));
    assert!(!file.exists());
}

#[test]
fn recycle_move_reports_missing_target_as_failure() {
    let dir = tempfile::tempdir().unwrap();
    let missing = dir.path().join("not-there.txt");
    assert!(!recycle_move(missing.to_string_lossy().as_ref()));
}
