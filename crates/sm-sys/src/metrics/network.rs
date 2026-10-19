//! crates/sm-sys/src/metrics/network.rs v1.8.182
//!
//! 网络吞吐采样（GetIfTable 双采样求速率）。从 `metrics.rs` 拆分（v1.8.182）。`native` 门控。
//!
//! ⚠️ v1.8.182 修复一处潜在编译错误：原 `sample_network` 在返回**元组**
//! `(Option<f64>, Option<f64>)` 的函数体里对返回 `Option` 的 `read()` 用了 `?`，
//! 而 `?` 只能用于返回 `Option`/`Result`（或实现 `FromResidual`）的函数——
//! native 代码从未本机编译，故该错误长期潜伏。现改为显式 `match`：读取失败即
//! 返回 `(None, None)`（缺测，符合红线：不以 0 兜底）。

#[cfg(feature = "native")]
pub(crate) fn sample_network() -> (Option<f64>, Option<f64>) {
    use std::thread;
    use std::time::Duration;
    use windows::Win32::Foundation::BOOL;
    use windows::Win32::NetworkManagement::IpHelper::{GetIfTable, MIB_IFTABLE};

    let read = || -> Option<(u64, u64)> {
        let mut size = 0u32;
        unsafe { GetIfTable(None, &mut size, BOOL::from(false)).ok() };
        if size == 0 {
            return None;
        }
        let mut buf: Vec<u8> = vec![0u8; size as usize];
        let table = buf.as_mut_ptr() as *mut MIB_IFTABLE;
        unsafe { GetIfTable(Some(table), &mut size, BOOL::from(false)).ok()? };
        let table = unsafe { &*table };
        let rows = &table.Table[..table.NumEntries as usize];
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
