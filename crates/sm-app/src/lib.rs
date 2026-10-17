//! crates/sm-app/src/lib.rs v1.8.168
//!
//! SysMaster-Pro **业务编排层**：承接 Dart 侧 `lib/controllers/`（AppController + mixin 分片）
//! 与 `lib/services/elevated/` 的职责，对外暴露供 Tauri 宿主（`src-tauri/`）调用的用例门面，
//! 并在此定义 IPC 契约的 Rust 侧（对应 tasks M-04）。
//!
//! 依赖方向（硬约束）：`sm-core ← sm-sys ← sm-app`，上层不得反向依赖下层；
//! 本 crate 不得直接依赖 UI（Tauri 类型仅在宿主层出现）。
//!
//! 阶段归属：骨架由 M-01 建立；IPC 门面见 M-04，提权通道见 M-12。

/// crate 名占位常量（M-01 骨架锚点）。
pub const CRATE_NAME: &str = "sm-app";

pub mod collection;
pub mod ipc;

pub use ipc::{PlatformCall, PlatformCallStatus, EVENT_CHANNELS, INVOKE_COMMANDS};
