//! crates/sm-sys/src/connections_native.rs v1.8.170
//!
//! M-10 · TCP/UDP 连接真实枚举（替代 PowerShell Get-NetTCPConnection）。
//! `GetExtendedTcpTable` / `GetExtendedUdpTable`（OWNER_PID_ALL）→ PID→名经进程表映射。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `CollectList::unavailable`。
//! 未经本机编译，API 签名以 CI 为准（tasks.md §0.3）。

#[cfg(feature = "native")]
use std::collections::HashMap;

use sm_core::list_result::CollectList;
use sm_core::models::NetworkConnection;
#[cfg(feature = "native")]
use sm_core::net::connection_sort_rank;

/// 枚举本机 TCP/UDP 连接（含归属进程名）。
pub fn list_connections() -> CollectList<NetworkConnection> {
    #[cfg(feature = "native")]
    {
        match connections_native() {
            Ok(items) => {
                let n = items.len();
                CollectList::ok(items, format!("本机真实连接：共 {} 条", n))
            }
            Err(e) => CollectList::unavailable(format!("连接枚举失败：{e}")),
        }
    }
    #[cfg(not(feature = "native"))]
    {
        CollectList::unavailable("native 连接采集未启用（feature=native 未开启）")
    }
}

#[cfg(feature = "native")]
fn connections_native() -> Result<Vec<NetworkConnection>, String> {
    use super::process::list_processes;
    use windows::Win32::NetworkManagement::IpHelper::{
        GetExtendedTcpTable, GetExtendedUdpTable, MIB_TCPROW_OWNER_PID,
        MIB_TCPTABLE_OWNER_PID, MIB_UDPROW_OWNER_PID, MIB_UDPTABLE_OWNER_PID,
        TCP_TABLE_OWNER_PID_ALL, UDP_TABLE_OWNER_PID,
    };
    use windows::Win32::Networking::WinSock::AF_INET;

    let name_map: HashMap<i64, String> = list_processes()
        .items
        .into_iter()
        .map(|p| (p.pid, p.name))
        .collect();

    let mut items: Vec<NetworkConnection> = Vec::new();

    // —— TCP ——
    let mut size = 0u32;
    unsafe {
        GetExtendedTcpTable(
            None,
            &mut size,
            false,
            AF_INET.0 as u32,
            TCP_TABLE_OWNER_PID_ALL,
            0,
        );
    }
    if size > 0 {
        let mut buf: Vec<u8> = vec![0u8; size as usize];
        let table = buf.as_mut_ptr() as *mut MIB_TCPTABLE_OWNER_PID;
        if unsafe {
            GetExtendedTcpTable(
                Some(table as *mut _),
                &mut size,
                false,
                AF_INET.0 as u32,
                TCP_TABLE_OWNER_PID_ALL,
                0,
            )
        } == 0
        {
            let table = unsafe { &*table };
            let rows: &[MIB_TCPROW_OWNER_PID] = unsafe {
                std::slice::from_raw_parts(table.table.as_ptr(), table.dwNumEntries as usize)
            };
            for r in rows {
                let pid = r.dwOwningPid as i64;
                if pid <= 0 {
                    continue; // PID 0 内核占位，不得归属（对齐 is_attributable_pid）
                }
                let local = format_addr(r.dwLocalAddr, r.dwLocalPort);
                let remote = format_addr(r.dwRemoteAddr, r.dwRemotePort);
                items.push(NetworkConnection {
                    protocol: "TCP".into(),
                    local_address: local,
                    remote_address: remote,
                    state: tcp_state_name(r.dwState),
                    process_name: name_map.get(&pid).cloned().unwrap_or_default(),
                    pid,
                });
            }
        }
    }

    // —— UDP ——
    let mut size = 0u32;
    unsafe {
        GetExtendedUdpTable(
            None,
            &mut size,
            false,
            AF_INET.0 as u32,
            UDP_TABLE_OWNER_PID_ALL,
            0,
        );
    }
    if size > 0 {
        let mut buf: Vec<u8> = vec![0u8; size as usize];
        let table = buf.as_mut_ptr() as *mut MIB_UDPTABLE_OWNER_PID;
        if unsafe {
            GetExtendedUdpTable(
                Some(table as *mut _),
                &mut size,
                false,
                AF_INET.0 as u32,
                UDP_TABLE_OWNER_PID_ALL,
                0,
            )
        } == 0
        {
            let table = unsafe { &*table };
            let rows: &[MIB_UDPROW_OWNER_PID] = unsafe {
                std::slice::from_raw_parts(table.table.as_ptr(), table.dwNumEntries as usize)
            };
            for r in rows {
                let pid = r.dwOwningPid as i64;
                if pid <= 0 {
                    continue;
                }
                items.push(NetworkConnection {
                    protocol: "UDP".into(),
                    local_address: format_addr(r.dwLocalAddr, r.dwLocalPort),
                    remote_address: "*:*".into(),
                    state: "BOUND".into(),
                    process_name: name_map.get(&pid).cloned().unwrap_or_default(),
                    pid,
                });
            }
        }
    }

    items.sort_by(|a, b| {
        connection_sort_rank(&a.state)
            .cmp(&connection_sort_rank(&b.state))
            .then_with(|| a.pid.cmp(&b.pid))
    });
    Ok(items)
}

#[cfg(feature = "native")]
fn format_addr(addr: u32, port_be: u32) -> String {
    let a = (addr >> 24) & 0xff;
    let b = (addr >> 16) & 0xff;
    let c = (addr >> 8) & 0xff;
    let d = addr & 0xff;
    let port = u32::from_be(port_be);
    format!("{a}.{b}.{c}.{d}:{port}")
}

#[cfg(feature = "native")]
fn tcp_state_name(state: u32) -> String {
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
