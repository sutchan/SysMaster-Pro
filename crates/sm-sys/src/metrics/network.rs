//! crates/sm-sys/src/metrics/network.rs v1.8.182
//!
//! 网络吞吐采样（GetIfTable 双采样求速率）。从 `metrics.rs` 拆分（v1.8.182）。`native` 门控。
//!
//! v1.8.182 迁移 windows-rs 0.62：`GetIfTable` 第 3 参为 `bool`、返回 `u32`（0=成功，非 Result）；
//! `MIB_IFTABLE` 字段为小写 `table` / `dwNumEntries`；并修复 `sample_network` 在返回元组的
//! 函数里误用 `?`（改为显式 match，缺测返回 `(None,None)`）。
//!
//! v1.8.186（第 28 轮审查 C-3）修复**32 位计数器回绕导致的速率溢出**：
//! `dwInOctets`/`dwOutOctets` 是每接口的 **u32** 累计字节计数器，网卡流量超过 4 GiB
//! 即回绕。旧实现先把各接口 u32 提升累加为 u64，再做 `i2 - i1`：
//! 一旦某接口在两次采样间回绕，累加和变小 ⇒ `u64` 相减**下溢**
//! （debug 版 panic，release 版回绕成天文数字）⇒ 界面显示 18446744073709 MB/s。
//! 现按接口逐个求增量，用 `saturating_sub` 消除下溢：回绕接口贡献 0（不抛异常、
//! 不产生假值），其余接口正常累加。两次采样间接口数量变化时按索引配对，
//! 多出的部分跳过。**已知口径**：单轮恰好跨 4 GiB 的大流量接口本轮少计一次，
//! 属可接受误差（真实速率几乎不可能整整 1 秒内跑满 4 GiB）。

#[cfg(feature = "native")]
pub(crate) fn sample_network() -> (Option<f64>, Option<f64>) {
    use std::thread;
    use std::time::Duration;
    use windows::Win32::NetworkManagement::IpHelper::{GetIfTable, MIB_IFTABLE};

    let read = || -> Option<Vec<(u32, u32)>> {
        let mut size = 0u32;
        // 首次以空缓冲查询所需字节数（返回非 0 属预期，仅取 size）。
        let _ = unsafe { GetIfTable(None, &mut size, false) };
        if size == 0 {
            return None;
        }
        let mut buf: Vec<u8> = vec![0u8; size as usize];
        let table = buf.as_mut_ptr() as *mut MIB_IFTABLE;
        let r = unsafe { GetIfTable(Some(table), &mut size, false) };
        if r != 0 {
            return None;
        }
        let table = unsafe { &*table };
        // 安全：MIB_IFTABLE.table 是 `[MIB_IFROW; 1]` 柔性数组成员，不能按 dwNumEntries
        // 直接切片（接口数 > 1 必越界 panic）。须按实际元素数从首地址重建切片（与
        // connections_native.rs 一致）。
        let rows = unsafe {
            std::slice::from_raw_parts(table.table.as_ptr(), table.dwNumEntries as usize)
        };
        // ⚠️ v1.8.186：保留**每接口原始 u32 计数器**，不在此处跨接口累加——
        // 累加后再相减无法区分「某接口回绕」与「总量下降」，会掩盖回绕并导致下溢。
        Some(
            rows.iter()
                .map(|row| (row.dwInOctets, row.dwOutOctets))
                .collect(),
        )
    };
    let s1 = match read() {
        Some(v) => v,
        None => return (None, None),
    };
    thread::sleep(Duration::from_secs(1));
    let s2 = match read() {
        Some(v) => v,
        None => return (None, None),
    };

    // 逐接口求增量：saturating_sub 消除 u32→u64 下溢（回绕接口贡献 0）。
    let mut down = 0f64;
    let mut up = 0f64;
    for (idx, &(i1, o1)) in s1.iter().enumerate() {
        let Some(&(i2, o2)) = s2.get(idx) else {
            continue;
        };
        down += u64::from(i2.saturating_sub(i1)) as f64;
        up += u64::from(o2.saturating_sub(o1)) as f64;
    }
    let dt = 1.0;
    (
        Some(down / 1e6 / dt), // MB/s
        Some(up / 1e6 / dt),
    )
}
