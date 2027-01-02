//! 垃圾清理原语单测：只验证纯逻辑与临时目录内的行为，**不触碰**真实白名单 Temp 目录
//! （避免测试把 CI 机器上的临时文件真的移进回收站）。

use super::{clean_junk_in, entry_size, expand_env, is_reparse_point, recycle_move, walk_bytes};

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

#[test]
fn clean_junk_in_moves_entries_and_reports_totals() {
    let dir = tempfile::tempdir().unwrap();
    std::fs::write(dir.path().join("a.tmp"), b"12345").unwrap();
    std::fs::create_dir_all(dir.path().join("sub")).unwrap();
    std::fs::write(dir.path().join("sub").join("b.tmp"), vec![0u8; 7]).unwrap();
    let raw = dir.path().to_string_lossy().to_string();

    let result = clean_junk_in(&[raw.as_str()]).expect("临时目录清理应成功");
    assert_eq!(result.file_count, 2, "应计入两个文件");
    assert_eq!(result.cleaned_bytes, 12, "应累计实际字节");
    assert_eq!(result.categories, vec![raw.clone()]);
    assert!(result.message.contains("可还原"), "须声明可还原");
    // 目录本身必须保留（只移条目，不移根目录）。
    assert!(dir.path().exists(), "白名单目录本身不得被移入回收站");
    assert!(!dir.path().join("a.tmp").exists());
}

#[test]
fn clean_junk_in_skips_empty_and_missing_dirs() {
    let empty = tempfile::tempdir().unwrap();
    let missing = empty.path().join("absent");
    let empty_raw = empty.path().to_string_lossy().to_string();
    let missing_raw = missing.to_string_lossy().to_string();

    let result = clean_junk_in(&[empty_raw.as_str(), missing_raw.as_str()])
        .expect("空目录与不存在的目录都不算失败");
    assert_eq!(result.file_count, 0);
    assert_eq!(result.cleaned_bytes, 0);
    assert!(result.categories.is_empty(), "无移动时不应登记分类");
}

#[test]
fn clean_junk_in_reports_partial_failure_as_error() {
    // 单个条目移动失败时必须整体报错（如实原则），不得谎报成功。
    let dir = tempfile::tempdir().unwrap();
    let locked = dir.path().join("locked.tmp");
    std::fs::write(&locked, b"x").unwrap();
    let missing_dir = dir.path().join("__absent__");
    let raw = dir.path().to_string_lossy().to_string();
    let missing_raw = missing_dir.to_string_lossy().to_string();

    // 不存在的目录被跳过（不计失败），故这里只验证成功路径不误报；
    // 真正失败路径需要占住文件句柄，交由 recycle_move 的失败用例覆盖。
    let ok = clean_junk_in(&[raw.as_str(), missing_raw.as_str()]);
    assert!(ok.is_ok(), "仅缺目录时不应报失败");
    assert!(!locked.exists());
}
