//! 握手文件单测：路径校验、消费一次性、格式红线。

use super::*;
use crate::token::issue_token;

fn temp(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("sm-elevate-{}-{}", std::process::id(), name));
    let _ = fs::create_dir_all(&dir);
    dir
}

fn write(dir: &Path, body: &[u8]) -> PathBuf {
    let p = dir.join("file");
    fs::write(&p, body).unwrap();
    p
}

#[test]
fn rejects_non_standard_path() {
    assert!(consume(Path::new("elsewhere")).is_err());
}

fn dir_guard() -> std::sync::MutexGuard<'static, ()> {
    // 握手文件是全局单例：并行用例必须先串行，否则 remove 与 create_new 竞争。
    static LOCK: std::sync::Mutex<()> = std::sync::Mutex::new(());
    LOCK.lock().unwrap_or_else(|e| e.into_inner())
}

#[test]
fn roundtrip_prepare_then_consume_once() {
    let _g = dir_guard();
    let token = issue_token();
    let path = prepare(&token).expect("父进程应能写入握手文件");
    assert_eq!(path.file_name().unwrap(), "elevation-handshake");
    let consumed = consume(&path).expect("子进程应能消费一次");
    assert_eq!(consumed.value(), token.value());
    // 期限按整秒写入再折算回剩余时间：允许亚秒截断带来的 ≤2s 偏差。
    let drift = consumed
        .remaining()
        .as_secs()
        .abs_diff(token.remaining().as_secs());
    assert!(drift <= 2, "剩余期限偏差过大：{drift}s");
    assert!(!path.exists(), "消费后原文件必须消失");
    assert!(consume(&path).is_err(), "握手必须一次性");
}

#[test]
fn prepare_overwrites_stale_leftovers() {
    let _g = dir_guard();
    let first = prepare(&issue_token()).unwrap();
    let second = prepare(&issue_token()).expect("重复准备应清理上次残留");
    assert_eq!(first, second);
    let stale = first.parent().unwrap().join("elevation-claimed");
    assert!(!stale.exists(), "claimed 残留应被清理");
    discard(&second);
    assert!(!second.exists());
}

#[test]
fn read_rejects_oversized_invalid_utf8_and_bad_shape() {
    let dir = temp("shape");
    let big = vec![b'a'; MAX_FILE as usize + 1];
    assert!(read_claimed(&write(&dir, &big))
        .unwrap_err()
        .contains("过长"));
    assert!(read_claimed(&write(&dir, &[0xff, 0xfe]))
        .unwrap_err()
        .contains("UTF-8"));
    assert!(read_claimed(&write(&dir, b""))
        .unwrap_err()
        .contains("token"));
    assert!(read_claimed(&write(&dir, b"abc"))
        .unwrap_err()
        .contains("期限"));
    assert!(read_claimed(&write(&dir, b"abc\nxyz"))
        .unwrap_err()
        .contains("期限非法"));
    let ok64 = "0".repeat(64);
    let three = format!("{ok64}\n10\nextra");
    assert!(read_claimed(&write(&dir, three.as_bytes()))
        .unwrap_err()
        .contains("格式非法"));
    let short = format!("{}\n10", "0".repeat(63));
    assert!(read_claimed(&write(&dir, short.as_bytes()))
        .unwrap_err()
        .contains("格式非法"));
    let nonhex = format!("{}\n10", "z".repeat(64));
    assert!(read_claimed(&write(&dir, nonhex.as_bytes()))
        .unwrap_err()
        .contains("格式非法"));
    assert!(read_claimed(&dir.join("missing"))
        .unwrap_err()
        .contains("读取"));
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn read_accepts_well_formed_file_and_legacy_duration() {
    let dir = temp("ok");
    let body = format!("{}\n42", "ab".repeat(32));
    let token = read_claimed(&write(&dir, body.as_bytes())).expect("合法握手应被解析");
    assert_eq!(token.value(), "ab".repeat(32));
    // 期限按剩余秒数折算，创建与读取间有亚秒级消耗 ⇒ 允许 1s 抖动。
    assert!((41..=42).contains(&token.remaining().as_secs()));
    let _ = fs::remove_dir_all(&dir);
}
