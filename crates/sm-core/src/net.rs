//! crates/sm-core/src/net.rs v1.8.169
//!
//! M-06/M-07 网络相关纯逻辑：连接状态归一化、排序权重、连接行解析、PID-0 过滤、
//! 网络吞吐满量程常数。逐条对齐 Dart 侧第 4~5 轮审查修复，单测穷举锁定。

use crate::models::NetworkConnection;

/// 网络吞吐满量程（MB/s），与 Dart `kNetFullScaleMBs` 同口径（单一真源）。
pub const K_NET_FULL_SCALE_MBS: f64 = 20.0;

/// 归一化连接状态（对齐 `normalizeConnectionState`）。
///
/// Windows `Get-NetTCPConnection.State` 为 PascalCase 无下划线（`Established`/`Listen`），
/// 而界面判色约定用 `ESTABLISHED`/`LISTENING`。不做归一化会导致界面全部落入
/// 「其他」误标为琥珀色，方向性错误（第 4 轮实跑抓出）。
pub fn normalize_connection_state(raw: &str) -> String {
    let trimmed = raw.trim();
    let key: String = trimmed
        .to_lowercase()
        .chars()
        .filter(|&c| c != '_')
        .collect();
    match key.as_str() {
        "established" => "ESTABLISHED".to_string(),
        "listen" | "listening" => "LISTENING".to_string(),
        "synsent" => "SYN_SENT".to_string(),
        "synreceived" => "SYN_RECEIVED".to_string(),
        "timewait" => "TIME_WAIT".to_string(),
        "closewait" => "CLOSE_WAIT".to_string(),
        "closing" => "CLOSING".to_string(),
        "finwait1" => "FIN_WAIT_1".to_string(),
        "finwait2" => "FIN_WAIT_2".to_string(),
        "lastack" => "LAST_ACK".to_string(),
        "deletetcb" => "DELETE_TCB".to_string(),
        "bound" => "BOUND".to_string(),
        // 未知状态保留原始词面（转大写），不静默丢弃。
        _ => trimmed.to_uppercase(),
    }
}

/// 连接排序权重（对齐 `connectionSortRank`）：优先展示已建立与监听的连接。
pub fn connection_sort_rank(state: &str) -> u8 {
    match state.to_uppercase().as_str() {
        "ESTABLISHED" => 0,
        "LISTENING" => 1,
        "SYN_SENT" | "SYN_RECEIVED" => 2,
        "TIME_WAIT" => 3,
        "CLOSE_WAIT" | "CLOSING" | "FIN_WAIT_1" | "FIN_WAIT_2" | "LAST_ACK" | "DELETE_TCB" => 4,
        _ => 5,
    }
}

/// PID 有效性判定：PID 0 是内核 Idle 占位，**绝不可**作为连接归属进程
/// （第 5 轮：第一版只判非空，把无主 TimeWait/CloseWait 连到「Idle (PID 0)」）。
pub fn is_attributable_pid(pid: i64) -> bool {
    pid > 0
}

/// 解析单行连接输出（格式 `C|协议|本地|远端|状态|进程名|PID`，对齐 Dart io 解析）。
///
/// 返回 `None` 表示该行应被跳过：格式不符或 PID 无效（含 PID 0）。
pub fn parse_connection_line(line: &str) -> Option<NetworkConnection> {
    let f: Vec<&str> = line.split('|').collect();
    if f.len() < 7 || f[0] != "C" {
        return None;
    }
    let pid: i64 = f[6].trim().parse().ok()?;
    if !is_attributable_pid(pid) {
        return None;
    }
    Some(NetworkConnection {
        protocol: f[1].to_string(),
        local_address: f[2].to_string(),
        remote_address: f[3].to_string(),
        state: normalize_connection_state(f[4]),
        process_name: f[5].to_string(),
        pid,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn closing_states_share_naming_convention_with_known_states() {
        assert_eq!(normalize_connection_state("FinWait1"), "FIN_WAIT_1");
        assert_eq!(normalize_connection_state("FinWait2"), "FIN_WAIT_2");
        assert_eq!(normalize_connection_state("LastAck"), "LAST_ACK");
        assert_eq!(normalize_connection_state("DeleteTCB"), "DELETE_TCB");
        assert_eq!(connection_sort_rank("FIN_WAIT_1"), 4);
    }

    #[test]
    fn normalize_variants_round_trip() {
        assert_eq!(normalize_connection_state("Established"), "ESTABLISHED");
        assert_eq!(normalize_connection_state("Listen"), "LISTENING");
        assert_eq!(normalize_connection_state("Listening"), "LISTENING");
        assert_eq!(normalize_connection_state("TimeWait"), "TIME_WAIT");
        assert_eq!(normalize_connection_state("CloseWait"), "CLOSE_WAIT");
        assert_eq!(normalize_connection_state("Syn_Sent"), "SYN_SENT");
        assert_eq!(normalize_connection_state("  established  "), "ESTABLISHED");
    }

    #[test]
    fn normalize_unknown_is_uppercased_raw() {
        // 未知状态不得静默丢弃，保留原始词面（转大写）。
        assert_eq!(normalize_connection_state("FooBar"), "FOOBAR");
    }

    #[test]
    fn sort_rank_prioritizes_active() {
        assert_eq!(connection_sort_rank("ESTABLISHED"), 0);
        assert_eq!(connection_sort_rank("LISTENING"), 1);
        assert_eq!(connection_sort_rank("TIME_WAIT"), 3);
        assert_eq!(connection_sort_rank("CLOSE_WAIT"), 4);
        assert_eq!(connection_sort_rank("UNKNOWN"), 5);
    }

    #[test]
    fn pid_zero_is_not_attributable() {
        assert!(!is_attributable_pid(0));
        assert!(!is_attributable_pid(-1));
        assert!(is_attributable_pid(4));
    }

    #[test]
    fn parse_keeps_real_connection_and_normalizes_state() {
        let c = parse_connection_line(
            "C|TCP|127.0.0.1:443|10.0.0.1:55123|Established|chrome.exe|10420",
        )
        .expect("应解析成功");
        assert_eq!(c.protocol, "TCP");
        assert_eq!(c.state, "ESTABLISHED");
        assert_eq!(c.pid, 10420);
    }

    #[test]
    fn parse_drops_pid_zero_and_malformed() {
        // PID 0（内核占位）必须被过滤：不得归属到 Idle。
        assert!(parse_connection_line("C|TCP|0.0.0.0:0|0.0.0.0:0|TimeWait||0").is_none());
        // 缺列 / 非 C 前缀。
        assert!(parse_connection_line("TCP|127.0.0.1:1|x|Listen|svc|1").is_none());
        assert!(parse_connection_line("X|TCP|1|2|3|4|5").is_none());
    }
}
