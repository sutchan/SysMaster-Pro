//! crates/sm-core/src/lib.rs v1.8.168
//!
//! SysMaster-Pro **核心层**：数据契约（models）、`AppState`、采样调度、维护编排、
//! 空闲触发器（IdleTrigger）、维护执行器（MaintenanceExecutor，注入式探针）。
//!
//! 硬约束：本 crate **零 UI 依赖**（不得引入 egui / React / Tauri），
//! 仅为无头可单测的业务内核。迁移映射见 `docs/tasks.md §0.1`
//! 与 `docs/rust-migration/rust-migration-plan.md §4.2`。
//!
//! 阶段归属：骨架由 M-01 建立；窗口状态见 M-05；
//! models/AppState/调度器在 P0-P1（P1-P2 任务）填充。

/// crate 名占位常量（M-01 骨架锚点）。
pub const CRATE_NAME: &str = "sm-core";

pub mod window_state;
pub mod window_state_io;

pub use window_state::WindowStateData;
pub use window_state_io::WindowStateService;
