//! 大文件枚举入口单测：只验证「取消后如实报告不完整」，不做整盘扫描（CI 太慢）。

use super::list_large_files_with_cancel;
use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering};

#[test]
fn cancelled_scan_is_reported_as_incomplete() {
    let cancel = AtomicBool::new(true);
    let result = list_large_files_with_cancel(None, &cancel);
    assert!(!result.ok, "取消不得报成功（如实原则）");
    assert!(result.items.is_empty(), "取消后不应编造条目");
    assert!(
        result.message.contains("不完整") || result.message.contains("失败"),
        "需说明未完成原因：{}",
        result.message
    );
}

#[test]
fn cancelled_scan_never_invokes_progress_callback() {
    let cancel = AtomicBool::new(true);
    let calls = AtomicUsize::new(0);
    let progress = |_: usize| {
        calls.fetch_add(1, Ordering::Relaxed);
    };
    let result = list_large_files_with_cancel(Some(&progress), &cancel);
    assert!(!result.ok);
    // 取消发生在扫描前，进度回调不应被触发。
    assert_eq!(calls.load(Ordering::Relaxed), 0);
}
