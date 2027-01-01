//! crates/sm-core/src/list_result.rs v1.8.169
//!
//! 采集类列表的三态「如实」契约（对齐 Dart `ConnectionListResult` /
//! `LargeFileListResult` / `startupListOk` 等）。
//!
//! 红线（rust-migration-plan §8.4）：`ok=false` + 空 items **不得**被 UI 渲染成
//! 「本机无此项」；只有 `ok=true` 才可如实标注「本机真实数据」。空列表有两种
//! 完全不同的含义，必须由 `ok` 区分，禁止合并。

use serde::{Deserialize, Serialize};

/// 一次采集的列表结果报告。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct CollectList<T> {
    /// 真实采集到的条目。采集失败时为空列表。
    pub items: Vec<T>,
    /// 是否采集成功。`false` 时 [`message`](Self::message) 说明原因，UI **不得**
    /// 把空列表渲染成「本机无数据」。
    pub ok: bool,
    /// 中文结论，供界面提示与审计日志使用。
    pub message: String,
}

impl<T> CollectList<T> {
    /// 采集成功：携带真实条目与中文结论。
    pub fn ok(items: Vec<T>, message: impl Into<String>) -> Self {
        Self {
            items,
            ok: true,
            message: message.into(),
        }
    }

    /// 部分完成：保留真实条目，但 ok=false，调用方必须展示未完成原因。
    pub fn partial(items: Vec<T>, message: impl Into<String>) -> Self {
        Self {
            items,
            ok: false,
            message: message.into(),
        }
    }

    /// 采集失败：空列表 + 可展示中文原因（绝不用空列表冒充「本机无数据」）。
    pub fn unavailable(message: impl Into<String>) -> Self {
        Self {
            items: Vec::new(),
            ok: false,
            message: message.into(),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ok_carries_items_and_flag() {
        let r = CollectList::ok(vec![1, 2, 3], "本机真实数据：3 条");
        assert!(r.ok);
        assert_eq!(r.items, vec![1, 2, 3]);
    }

    #[test]
    fn unavailable_is_empty_and_not_ok() {
        let r: CollectList<i32> = CollectList::unavailable("尚未采集成功");
        assert!(!r.ok);
        assert!(r.items.is_empty());
        assert_eq!(r.message, "尚未采集成功");
    }

    #[test]
    fn serializes_camel_case() {
        let r = CollectList::ok(vec![1u32], "x");
        let v = serde_json::to_value(&r).unwrap();
        assert_eq!(v["ok"], true);
        assert!(v["items"].is_array());
    }
}
