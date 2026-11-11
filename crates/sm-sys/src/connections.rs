//! crates/sm-sys/src/connections.rs v1.8.169
//!
//! M-07 · TCP/UDP 连接**解析层**：把采集到的原始行归一化为「如实」列表结果。
//!
//! 真实采集已由同目录 `connections_native.rs` 经 `windows-rs` 原生实现
//! （`GetExtendedTcpTable` / `GetExtendedUdpTable`），**不再依赖 PowerShell**；本模块保留为
//! 纯解析层，单测可喂样本验证归一化 / PID-0 过滤 / 排序 / 计数口径。

use sm_core::list_result::CollectList;
use sm_core::models::NetworkConnection;
use sm_core::net::{connection_sort_rank, parse_connection_line};

/// 解析连接采集的原始输出（每行一条 `C|...`），构建「如实」列表结果。
///
/// - 归一化状态 + 按「活跃度→PID」排序（对齐 Dart io 排序口径）；
/// - PID ≤ 0 的行已在 [`parse_connection_line`] 被过滤；
/// - 计数口径（ESTABLISHED / LISTENING / 未命名）对齐 Dart，供审计日志。
pub fn parse_connections_output(raw: &str) -> CollectList<NetworkConnection> {
    let mut items: Vec<NetworkConnection> = raw.lines().filter_map(parse_connection_line).collect();
    items.sort_by(|a, b| {
        connection_sort_rank(&a.state)
            .cmp(&connection_sort_rank(&b.state))
            .then_with(|| a.pid.cmp(&b.pid))
    });

    let established = items.iter().filter(|c| c.state == "ESTABLISHED").count();
    let listening = items.iter().filter(|c| c.state == "LISTENING").count();
    let unnamed = items.iter().filter(|c| c.process_name.is_empty()).count();
    let msg = format!(
        "本机真实连接：共 {} 条（ESTABLISHED {} / LISTENING {} / 未命名 {}）",
        items.len(),
        established,
        listening,
        unnamed
    );
    CollectList::ok(items, msg)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn filters_pid_zero_and_orders_active_first() {
        let raw = "\
C|TCP|10.0.0.1:55123|142.250.207.46:443|Established|chrome.exe|10420
C|TCP|0.0.0.0:445|0.0.0.0:0|TimeWait||0
C|TCP|0.0.0.0:80|0.0.0.0:0|Listen|System|4
C|UDP|0.0.0.0:5353|*:*|Bound|svchost.exe|1234";
        let r = parse_connections_output(raw);
        assert!(r.ok);
        // PID 0 的 TimeWait 被过滤：剩 3 条。
        assert_eq!(r.items.len(), 3);
        // 排序：ESTABLISHED 在最前（rank 0）。
        assert_eq!(r.items[0].state, "ESTABLISHED");
        assert_eq!(r.items[0].pid, 10420);
        // 计数口径。
        assert!(r.message.contains("ESTABLISHED 1"));
        assert!(r.message.contains("LISTENING 1"));
    }

    #[test]
    fn empty_input_still_ok_true_with_zero_count() {
        // 真实采集到 0 条连接（非失败）时：ok=true，列表为空，且不得误读为「采集失败」。
        let r = parse_connections_output("");
        assert!(r.ok);
        assert!(r.items.is_empty());
        assert!(r.message.contains("共 0 条"));
    }
}
