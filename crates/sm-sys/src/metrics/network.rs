//! crates/sm-sys/src/metrics/network.rs v1.8.182
//!
//! 网络吞吐采样（GetIfTable 双采样求速率）。从 `metrics.rs` 拆分（v1.8.182）。`native` 门控。
//!
//! v1.8.182 迁移 windows-rs 0.62：`GetIfTable` 第 3 参为 `bool`、返回 `u32`（0=成功，非 Result）；
//! `MIB_IFTABLE` 字段为小写 `table` / `dwNumEntries`；并修复 `sample_network` 在返回元组的
//! 函数里误用 `?`（改为显式 match，缺测返回 `(None,None)`）。

#[cfg(feature = "native")]
pub(crate) fn sample_network() -> (Option<f64>, Option<f64>) {
    use std::thread;
    use std::time::Duration;
    use windows::Win32::NetworkManagement::IpHelper::{GetIfTable, MIB_IFTABLE};

    let read = || -> Option<(u64, u64)> {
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
        let rows = &table.table[..table.dwNumEntries as usize];
        let mut in_o = 0u64;
        let mut out_o = 0u64;
        for row in rows {
            in_o += row.dwInOctets as u64;
            out_o += row.dwOutOctets as u64;
        }
        Some((in_o, out_o))
    };
    let (i1, o1) = match read() {
        Some(v) => v,
        None => return (None, None),
    };
    thread::sleep(Duration::from_secs(1));
    let (i2, o2) = match read() {
        Some(v) => v,
        None => return (None, None),
    };
    let dt = 1.0;
    let down = ((i2 - i1) as f64 / 1e6) / dt; // MB/s
    let up = ((o2 - o1) as f64 / 1e6) / dt;
    (Some(down), Some(up))
}
