//! crates/sm-core/src/maintenance/mod.rs v1.8.212
//!
//! 维护编排（M-14）：`MaintenanceExecutor`（注入式探针 + 重入守卫）、
//! `MaintenanceAction`（与 IPC `action` 字符串对齐）。
//!
//! 红线（rust-migration-plan §14 / tasks §0.2 原则 5）：
//! - 执行器**不得直接调用真实平台**，一律经注入的 [`MaintenanceProbe`] ⇒ 单测可注入假探针，
//!   绝不动真机（对齐 Dart 侧 `MaintenanceExecutor` 探针化经验）。
//! - 成功计数为 0 时 `ok=false`，**不伪造释放量**（M-09 口径保留）。
//!
//! v1.8.185（200 行门禁拆分）：单测外移为子模块 `tests.rs`（保留私有字段访问，
//! 重入守卫用例需置位 `running`；公开路径 `sm_core::maintenance::*` 不变）。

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
        // ⚠️ v1.8.212 修复（C-1）：探针调用若 panic，原函数末尾 `self.running = false`
        // 不会执行 ⇒ 重入守卫永久锁死、`is_running()` 恒为 true，后续维护全被拒。
        // 改用作用域守卫：离开 `run` 时（含 panic 展开）必复位 `running`。
        struct RunningGuard<'a>(&'a mut bool);
        impl Drop for RunningGuard<'_> {
            fn drop(&mut self) {
                *self.0 = false;
            }
        }
        let _guard = RunningGuard(&mut self.running);

        match action {
            MaintenanceAction::Memory => {
                let t = probe.trim_memory();
                MaintenanceResult {
                    action: action.as_str().to_string(),
                    // 计数 0 = 未整理到任何进程 ⇒ 不伪造成功/释放量；
                    // 部分进程整理失败也不能聚合为 ok=true（fail-closed）。
                    ok: t.trimmed_count > 0 && t.failed_count == 0,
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
                    // 统一使用二进制 GB（1024³），与 size_gb / 内存 / 磁盘换算口径一致。
                    freed_disk_gb: c.cleaned_bytes as f64 / 1024.0f64.powi(3),
                }
            }
        }
    }
}

#[cfg(test)]
mod tests;
