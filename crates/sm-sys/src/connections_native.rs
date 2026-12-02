//! crates/sm-sys/src/connections_native.rs v1.8.170
//!
//! M-10 · TCP/UDP 连接真实枚举（替代 PowerShell Get-NetTCPConnection）。
//! `GetExtendedTcpTable` / `GetExtendedUdpTable`（OWNER_PID_ALL）→ PID→名经进程表映射。
//!
//! ⚠️ `native` feature 门控；feature 关闭时返回 `CollectList::unavailable`。
//! 未经本机编译，API 签名以 CI 为准（tasks.md §0.3）。
//!
//! v1.8.225：修复 IPv4 / 端口字节序反转（127.0.0.1:80 曾被显示为 1.0.0.127:5242880）；
//! 表缓冲改 `Vec<u32>` 保证对齐；API 失败不再退化成「0 条连接」，而是如实上抛。

#[cfg(feature = "native")]
use std::collections::HashMap;

#[cfg(feature = "native")]
mod format;
#[cfg(feature = "native")]
use format::{format_addr, tcp_state_name, words_for};
#[cfg(all(test, feature = "native"))]
mod tests;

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
        GetExtendedTcpTable, GetExtendedUdpTable, MIB_TCPROW_OWNER_PID, MIB_TCPTABLE_OWNER_PID,
        MIB_UDPROW_OWNER_PID, MIB_UDPTABLE_OWNER_PID, TCP_TABLE_OWNER_PID_ALL, UDP_TABLE_OWNER_PID,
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
        // u32 缓冲：保证 4 字节对齐（`Vec<u8>` 只保证 1 字节，强转表头属对齐 UB）。
        let mut buf: Vec<u32> = vec![0u32; words_for(size)];
        let mut attempts = 0u32;
        loop {
            let table = buf.as_mut_ptr() as *mut MIB_TCPTABLE_OWNER_PID;
            let r = unsafe {
                GetExtendedTcpTable(
                    Some(table as *mut _),
                    &mut size,
                    false,
                    AF_INET.0 as u32,
                    TCP_TABLE_OWNER_PID_ALL,
                    0,
                )
            };
            if r == 0 {
                let table = unsafe { &*table };
                let rows: &[MIB_TCPROW_OWNER_PID] = unsafe {
                    std::slice::from_raw_parts(table.table.as_ptr(), table.dwNumEntries as usize)
                };
                for row in rows {
                    let pid = row.dwOwningPid as i64;
                    if pid <= 0 {
                        continue; // PID 0 内核占位，不得归属（对齐 is_attributable_pid）
                    }
                    let local = format_addr(row.dwLocalAddr, row.dwLocalPort);
                    let remote = format_addr(row.dwRemoteAddr, row.dwRemotePort);
                    items.push(NetworkConnection {
                        protocol: "TCP".into(),
                        local_address: local,
                        remote_address: remote,
                        state: tcp_state_name(row.dwState),
                        process_name: name_map.get(&pid).cloned().unwrap_or_default(),
                        pid,
                    });
                }
                break;
            }
            // 表在两次调用间增长：ERROR_INSUFFICIENT_BUFFER(87) 时按新 size 扩容重试。
            if r == 87 && attempts < 3 && size as usize > buf.len() * 4 {
                buf.resize(words_for(size), 0);
                attempts += 1;
                continue;
            }
            // 失败不得退化成「0 条连接」：如实上抛，由上层标注采集失败。
            return Err(format!("GetExtendedTcpTable 失败：Win32 错误码 {r}"));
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
            UDP_TABLE_OWNER_PID,
            0,
        );
    }
    if size > 0 {
        let mut buf: Vec<u32> = vec![0u32; words_for(size)];
        let mut attempts = 0u32;
        loop {
            let table = buf.as_mut_ptr() as *mut MIB_UDPTABLE_OWNER_PID;
            let r = unsafe {
                GetExtendedUdpTable(
                    Some(table as *mut _),
                    &mut size,
                    false,
                    AF_INET.0 as u32,
                    UDP_TABLE_OWNER_PID,
                    0,
                )
            };
            if r == 0 {
                let table = unsafe { &*table };
                let rows: &[MIB_UDPROW_OWNER_PID] = unsafe {
                    std::slice::from_raw_parts(table.table.as_ptr(), table.dwNumEntries as usize)
                };
                for row in rows {
                    let pid = row.dwOwningPid as i64;
                    if pid <= 0 {
                        continue;
                    }
                    items.push(NetworkConnection {
                        protocol: "UDP".into(),
                        local_address: format_addr(row.dwLocalAddr, row.dwLocalPort),
                        remote_address: "*:*".into(),
                        state: "BOUND".into(),
                        process_name: name_map.get(&pid).cloned().unwrap_or_default(),
                        pid,
                    });
                }
                break;
            }
            if r == 87 && attempts < 3 && size as usize > buf.len() * 4 {
                buf.resize(words_for(size), 0);
                attempts += 1;
                continue;
            }
            return Err(format!("GetExtendedUdpTable 失败：Win32 错误码 {r}"));
        }
    }

    items.sort_by(|a, b| {
        connection_sort_rank(&a.state)
            .cmp(&connection_sort_rank(&b.state))
            .then_with(|| a.pid.cmp(&b.pid))
    });
    Ok(items)
}
