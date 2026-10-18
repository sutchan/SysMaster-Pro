//! crates/sm-core/src/maintenance/mod.rs v1.8.172
//!
//! 维护编排（M-14）：`MaintenanceExecutor`（注入式探针 + 重入守卫）、
//! `MaintenanceAction`（与 IPC `action` 字符串对齐）。
//!
//! 红线（rust-migration-plan §14 / tasks §0.2 原则 5）：
//! - 执行器**不得直接调用真实平台**，一律经注入的 [`MaintenanceProbe`] ⇒ 单测可注入假探针，
//!   绝不动真机（对齐 Dart 侧 `MaintenanceExecutor` 探针化经验）。
//! - 成功计数为 0 时 `ok=false`，**不伪造释放量**（M-09 口径保留）。

pub mod idle;
pub mod log;

pub use idle::IdleTrigger;
pub use log::{LogArchive, LogManager};

use crate::models::{CleanResult, MaintenanceResult, TrimResult};

/// 维护动作（对应 `run_maintenance` 命令 `action` 参数与 Dart `MaintenanceAction`）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MaintenanceAction {
    /// 垃圾清理（回收站软删）。
    Junk,
    /// 内存工作集整理。
    Memory,
}

impl MaintenanceAction {
    /// 与 IPC / Dart 对齐的动作名。
    pub fn as_str(&self) -> &'static str {
        match self {
            MaintenanceAction::Junk => "clean_junk",
            MaintenanceAction::Memory => "trim_memory",
        }
    }

    /// 从命令字符串解析；未知值返回 `None`（绝不静默默认为某一动作）。
    pub fn parse(s: &str) -> Option<Self> {
        match s {
            "clean_junk" => Some(MaintenanceAction::Junk),
            "trim_memory" => Some(MaintenanceAction::Memory),
            _ => None,
        }
    }
}

/// 平台维护探针：由宿主 `sm-sys` 注入真实实现（native 门控）；单测注入假探针。
pub trait MaintenanceProbe {
    fn trim_memory(&mut self) -> TrimResult;
    fn clean_junk(&mut self) -> CleanResult;
}

/// 维护执行器：重入守卫 + 结果聚合（口径见 [`MaintenanceResult`]）。
#[derive(Debug, Default)]
pub struct MaintenanceExecutor {
    running: bool,
}

impl MaintenanceExecutor {
    pub fn new() -> Self {
        Self { running: false }
    }

    /// 是否正在执行（重入守卫状态，供 UI/调度查询）。
    pub fn is_running(&self) -> bool {
        self.running
    }

    /// 执行单个维护动作。重入时如实返回「进行中」，不伪造执行。
    pub fn run<P: MaintenanceProbe>(
        &mut self,
        action: MaintenanceAction,
        probe: &mut P,
    ) -> MaintenanceResult {
        if self.running {
            return MaintenanceResult {
                action: action.as_str().to_string(),
                ok: false,
                detail: "维护任务进行中，已拒绝重入".to_string(),
                freed_ram_gb: 0.0,
                freed_disk_gb: 0.0,
            };
        }
        self.running = true;
        let result = match action {
            MaintenanceAction::Memory => {
                let t = probe.trim_memory();
                MaintenanceResult {
                    action: action.as_str().to_string(),
                    // 计数 0 = 未整理到任何进程 ⇒ 不伪造成功/释放量。
                    ok: t.trimmed_count > 0,
                    detail: t.message,
                    freed_ram_gb: t.freed_mb / 1024.0,
                    freed_disk_gb: 0.0,
                }
            }
            MaintenanceAction::Junk => {
                let c = probe.clean_junk();
                MaintenanceResult {
                    action: action.as_str().to_string(),
                    ok: c.file_count > 0,
                    detail: c.message,
                    freed_ram_gb: 0.0,
                    freed_disk_gb: c.cleaned_bytes as f64 / 1e9,
                }
            }
        };
        self.running = false;
        result
    }
}

#[cfg(test)]
mod tests {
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
    fn memory_run_maps_mb_to_gb_and_ok_when_positive() {
        let mut ex = MaintenanceExecutor::new();
        let mut probe = FakeProbe::new(
            Some(TrimResult {
                trimmed_count: 3,
                failed_count: 1,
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
        assert!((r.freed_disk_gb - 3.0).abs() < 1e-6);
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
}
