//! crates/sm-core/src/maintenance/tests.rs v1.8.194
//!
//! `maintenance` 执行器单测（从 `mod.rs` 外移，v1.8.185，200 行门禁拆分）。
//! 作为 `maintenance` 的**子模块**保留私有字段（`running`）访问权——
//! 重入守卫用例需直接置位内部状态，故不移入 `tests/` 集成目录。

use super::*;

struct FakeProbe {
    trim: Option<TrimResult>,
    junk: Option<CleanResult>,
    trim_calls: usize,
    junk_calls: usize,
}

impl FakeProbe {
    fn new(trim: Option<TrimResult>, junk: Option<CleanResult>) -> Self {
        Self {
            trim,
            junk,
            trim_calls: 0,
            junk_calls: 0,
        }
    }
}

impl MaintenanceProbe for FakeProbe {
    fn trim_memory(&mut self) -> TrimResult {
        self.trim_calls += 1;
        self.trim.clone().unwrap_or(TrimResult {
            trimmed_count: 0,
            failed_count: 0,
            freed_mb: 0.0,
            message: "未注入".into(),
        })
    }
    fn clean_junk(&mut self) -> CleanResult {
        self.junk_calls += 1;
        self.junk.clone().unwrap_or(CleanResult {
            file_count: 0,
            cleaned_bytes: 0,
            categories: vec![],
            message: "未注入".into(),
        })
    }
}

#[test]
fn action_parse_roundtrip_and_unknown_is_none() {
    assert_eq!(
        MaintenanceAction::parse("clean_junk"),
        Some(MaintenanceAction::Junk)
    );
    assert_eq!(
        MaintenanceAction::parse("trim_memory"),
        Some(MaintenanceAction::Memory)
    );
    assert_eq!(MaintenanceAction::parse("drop_everything"), None);
    assert_eq!(MaintenanceAction::Junk.as_str(), "clean_junk");
    assert_eq!(MaintenanceAction::Memory.as_str(), "trim_memory");
}

#[test]
fn memory_run_maps_mb_to_gb_and_ok_when_all_succeeded() {
    let mut ex = MaintenanceExecutor::new();
    let mut probe = FakeProbe::new(
        Some(TrimResult {
            trimmed_count: 3,
            failed_count: 0,
            freed_mb: 2048.0,
            message: "已整理 3 个进程".into(),
        }),
        None,
    );
    let r = ex.run(MaintenanceAction::Memory, &mut probe);
    assert!(r.ok);
    assert_eq!(r.action, "trim_memory");
    assert_eq!(r.freed_ram_gb, 2.0);
    assert_eq!(probe.trim_calls, 1);
    assert!(!ex.is_running(), "执行后须复位重入守卫");
}

#[test]
fn memory_run_reports_failure_when_some_trims_failed() {
    let mut ex = MaintenanceExecutor::new();
    let mut probe = FakeProbe::new(
        Some(TrimResult {
            trimmed_count: 3,
            failed_count: 1,
            freed_mb: 2048.0,
            message: "已整理 3 个进程，1 个失败".into(),
        }),
        None,
    );
    let r = ex.run(MaintenanceAction::Memory, &mut probe);
    assert!(!r.ok, "部分失败不得聚合为成功");
}

#[test]
fn zero_trim_is_not_ok_no_fake_release() {
    let mut ex = MaintenanceExecutor::new();
    let mut probe = FakeProbe::new(
        Some(TrimResult {
            trimmed_count: 0,
            failed_count: 0,
            freed_mb: 0.0,
            message: "无可整理进程".into(),
        }),
        None,
    );
    let r = ex.run(MaintenanceAction::Memory, &mut probe);
    assert!(!r.ok, "计数 0 不得伪造成功");
    assert_eq!(r.freed_ram_gb, 0.0);
}

#[test]
fn junk_run_maps_bytes_to_gb() {
    let mut ex = MaintenanceExecutor::new();
    let mut probe = FakeProbe::new(
        None,
        Some(CleanResult {
            file_count: 5,
            cleaned_bytes: 3_000_000_000,
            categories: vec!["%TEMP%".into()],
            message: "已软删 5 个文件".into(),
        }),
    );
    let r = ex.run(MaintenanceAction::Junk, &mut probe);
    assert!(r.ok);
    assert_eq!(r.action, "clean_junk");
    // 字节→GB 使用二进制口径（1024³），与 size_gb / 内存换算一致。
    let expected = 3_000_000_000f64 / 1024.0f64.powi(3);
    assert!((r.freed_disk_gb - expected).abs() < 1e-6);
    assert_eq!(probe.junk_calls, 1);
}

#[test]
fn reentrancy_guard_blocks_and_reports_running() {
    let mut ex = MaintenanceExecutor::new();
    // 模拟「执行中再次触发」：直接置位重入守卫（tests 为子模块，可访问私有字段）。
    ex.running = true;
    let mut probe = FakeProbe::new(None, None);
    let r = ex.run(MaintenanceAction::Memory, &mut probe);
    assert!(!r.ok);
    assert!(r.detail.contains("拒绝重入"));
    assert_eq!(probe.trim_calls, 0, "重入时不得真正调用探针");
}
