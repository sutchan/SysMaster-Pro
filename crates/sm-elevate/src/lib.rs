//! crates/sm-elevate/src/lib.rs v1.8.168
//!
//! SysMaster-Pro **提权代理**：Rust 重写现有 `windows/elevated_helper/`（C++ 子项目）。
//!
//! 契约（tasks M-12，须与 Dart 侧 `elevated_channel.dart` 保持兼容）：
//! - 仅暴露**白名单 op**（五类），参数严格校验，拒绝任意命令。
//! - 一次性 token 握手（防重放/越权）。
//! - 主程序侧保持 `asInvoker` 最小权限，仅在必要时经 `runas` 拉起本代理。
//!
//! 阶段归属：骨架由 M-01 建立；实现见 M-12。

/// crate 名占位常量（M-01 骨架锚点）。
pub const CRATE_NAME: &str = "sm-elevate";
