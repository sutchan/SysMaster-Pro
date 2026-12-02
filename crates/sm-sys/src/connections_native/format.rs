//! crates/sm-sys/src/connections_native/format.rs v1.8.225 — 连接地址格式化与表缓冲辅助
//!
//! 自 `connections_native.rs` 拆出（200 行门禁）；仅 native 编译。

/// 字节数 → 4 字节字数（向上取整），用于申请对齐缓冲。
pub(super) fn words_for(bytes: u32) -> usize {
    (bytes as usize).div_ceil(4)
}

/// Windows 套接字地址格式化。
///
/// `dwLocalAddr` 是**网络字节序**的 IPv4，`dwLocalPort` 低 16 位是网络字节序端口。
/// 旧实现把 `addr` 当主机序高位优先解析（127.0.0.1 会显示成 1.0.0.127），
/// 且把端口当 u32 整体转序（80 → 5242880）。此处按内存字节还原。
pub(super) fn format_addr(addr: u32, port_be: u32) -> String {
    let [a, b, c, d] = addr.to_le_bytes();
    let port = u16::from_be(port_be as u16);
    format!("{a}.{b}.{c}.{d}:{port}")
}

pub(super) fn tcp_state_name(state: u32) -> String {
    // MIB_TCP_STATE_* 数值 → 归一化大写状态（与 net.rs 同口径）。
    match state {
        1 => "ESTABLISHED",
        2 => "SYN_SENT",
        3 => "SYN_RECEIVED",
        4 => "FIN_WAIT1",
        5 => "FIN_WAIT2",
        6 => "TIME_WAIT",
        7 => "CLOSE_WAIT",
        8 => "CLOSING",
        9 => "LAST_ACK",
        10 => "CLOSE",
        11 => "DELETE",
        _ => "UNKNOWN",
    }
    .to_string()
}
