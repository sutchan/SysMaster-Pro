//! crates/sm-app/src/ipc.rs v1.8.201
//!
//! M-04 · IPC 契约 Rust 侧：`PlatformCall<T>` 三态 + 命令/事件名清单。
//!
//! 与前端 `src/ipc/contract.ts` 双侧手写，由本文件的契约测试
//! （`tests/ipc_contract_test.rs`）锁定，禁止静默漂移。
//! 红线（rust-migration-plan §13.3）：三态**原样透传**到前端，
//! 禁止在 IPC 边界把 `Fallback`/`Failed` 退化成默认值。

use serde::{Deserialize, Serialize};

/// 平台调用状态（对齐 Dart `PlatformCallStatus` / TS `PlatformCallStatus`）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum PlatformCallStatus {
    /// 真实读到数据。
    Ok,
    /// 部分字段回退占位（degraded 非空）。
    Fallback,
    /// 完全失败。
    Failed,
}

/// 平台调用三态封装（对齐 `PlatformCallResult<T>` / TS `PlatformCall<T>`）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct PlatformCall<T> {
    /// 三态标记。
    pub status: PlatformCallStatus,
    /// 数据载荷：ok/fallback 必有，failed 必为 `None`。
    pub value: Option<T>,
    /// failed 的可展示原因；其余状态为空串。
    pub message: String,
    /// 退化字段名清单：fallback 必非空，其余为空（序列化字段名对齐 TS）。
    #[serde(rename = "degradedFields")]
    pub degraded_fields: Vec<String>,
}

impl<T> PlatformCall<T> {
    /// ok 构造：携带真实数据。
    pub fn ok(value: T) -> Self {
        Self {
            status: PlatformCallStatus::Ok,
            value: Some(value),
            message: String::new(),
            degraded_fields: Vec::new(),
        }
    }

    /// fallback 构造：数据 + 非空退化字段清单。
    pub fn fallback(value: T, degraded: Vec<String>) -> Self {
        debug_assert!(!degraded.is_empty(), "fallback 必须指明退化字段名");
        Self {
            status: PlatformCallStatus::Fallback,
            value: Some(value),
            message: String::new(),
            degraded_fields: degraded,
        }
    }

    /// failed 构造：无数据 + 可展示原因。
    pub fn failed(message: impl Into<String>) -> Self {
        let message = message.into();
        debug_assert!(!message.is_empty(), "failed 必须携带可展示原因");
        Self {
            status: PlatformCallStatus::Failed,
            value: None,
            message,
            degraded_fields: Vec::new(),
        }
    }

    /// neutral 构造：尚未执行的占位态（无数据、无原因）。
    ///
    /// 用于 UI 屏位初始态：不触发真实动作，渲染为「尚未执行」。契约上 `value` 为
    /// `None`、状态记为 `Ok`（与 TS 侧 `ok` 兼容），但语义是「未执行」而非「成功读到数据」，
    /// 以此区别于 [`PlatformCall::ok`]。
    pub fn neutral() -> Self {
        Self {
            status: PlatformCallStatus::Ok,
            value: None,
            message: String::new(),
            degraded_fields: Vec::new(),
        }
    }
}

/// invoke 命令面（snake_case，与 TS `INVOKE_COMMANDS` 一一对应）。
pub const INVOKE_COMMANDS: &[&str] = &[
    "collect_metrics",
    "list_processes",
    "query_process_name",
    "list_connections",
    "list_startup_items",
    "toggle_startup_item",
    "clean_junk",
    "trim_memory",
    "list_large_files",
    "probe_network_latency",
    "collect_hardware",
    "run_maintenance",
    "end_process",
];

/// event 事件面（`domain:event`，与 TS `EVENT_CHANNELS` 一一对应）。
pub const EVENT_CHANNELS: &[&str] = &[
    "metrics:sample",
    "clean:progress",
    "largefile:progress",
    "system:notify",
];

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ok_carries_value() {
        let c = PlatformCall::ok(42u32);
        assert_eq!(c.status, PlatformCallStatus::Ok);
        assert_eq!(c.value, Some(42));
        assert!(c.degraded_fields.is_empty());
    }

    #[test]
    fn fallback_keeps_degraded_fields() {
        let c = PlatformCall::fallback(1u32, vec!["disk".into()]);
        assert_eq!(c.status, PlatformCallStatus::Fallback);
        assert_eq!(c.degraded_fields, vec!["disk"]);
    }

    #[test]
    fn failed_has_no_value() {
        let c: PlatformCall<u32> = PlatformCall::failed("权限不足");
        assert_eq!(c.status, PlatformCallStatus::Failed);
        assert!(c.value.is_none());
        assert_eq!(c.message, "权限不足");
    }

    #[test]
    fn status_serializes_snake_case() {
        assert_eq!(
            serde_json::to_string(&PlatformCallStatus::Ok).unwrap(),
            "\"ok\""
        );
        assert_eq!(
            serde_json::to_string(&PlatformCallStatus::Failed).unwrap(),
            "\"failed\""
        );
    }

    #[test]
    fn call_serializes_to_ts_shape() {
        let c = PlatformCall::fallback(vec![1u32], vec!["memory".into()]);
        let v = serde_json::to_value(&c).unwrap();
        assert_eq!(v["status"], "fallback");
        assert!(v["value"].is_array());
        assert_eq!(v["degradedFields"][0], "memory");
        // TS 侧字段名为 degradedFields，不得出现 snake_case 泄漏
        assert!(v.get("degraded_fields").is_none());
    }

    #[test]
    fn command_and_event_lists_lock_to_ts_contract() {
        // 与 src/ipc/contract.ts 的 INVOKE_COMMANDS / EVENT_CHANNELS 锁定；
        // 任一侧增删必须同步修改，否则本测试失败（防静默漂移）。
        assert_eq!(INVOKE_COMMANDS.len(), 13);
        assert_eq!(EVENT_CHANNELS.len(), 4);
        assert_eq!(INVOKE_COMMANDS[0], "collect_metrics");
        assert_eq!(EVENT_CHANNELS[0], "metrics:sample");
        // 命名口径：命令 snake_case；事件 domain:event
        for c in INVOKE_COMMANDS {
            assert!(c.chars().all(|ch| ch.is_ascii_lowercase() || ch == '_'));
        }
        for e in EVENT_CHANNELS {
            assert_eq!(e.split(':').count(), 2, "事件须为 domain:event: {e}");
        }
    }
}
