//! crates/sm-sys/src/metrics.rs v1.8.201
//!
//! M-06 · 实时系统指标采集编排（CPU / 内存 / 磁盘 / 网络吞吐 + ping 延迟）。
//!
//! 模块拆分（v1.8.182）：原单文件（287 行）按采样源拆分为子模块，本文件仅保留编排：
//! - [`cpu`] / [`memory`] / [`disk`] / [`network`]：`native` 门控的 windows-rs 实采采样器；
//! - [`ping`]：非门控的延迟测速（`probe_network_latency`）。
//!
//! 公共 API `collect_metrics` / `probe_network_latency` 保持不变（后者由 [`ping`] 再导出），
//! `sm_sys::metrics::*` 与 crate 根 `sm_sys::*` 路径均不受影响。
//!
//! ⚠️ 本模块 native 部分为 windows-rs 实采，**未经本机编译**（缺 Windows SDK），
//! API 签名/feature 名以 CI（`windows-latest` 自带 SDK）结论为准，详见 tasks.md §0.3。
//!
//! 红线：缺测字段一律 `None`（SystemMetric 全可空），禁止以 0 兜底。

use sm_core::models::SystemMetric;

mod cpu;
mod disk;
mod memory;
mod network;
mod ping;

pub use ping::probe_network_latency;

/// 采集一次完整指标快照（CPU 含 500ms 双采样；网络含 1s 双采样）。
///
/// 返回 `Err` 表示整体采集失败（如非 Windows / 调用被拒），UI 须渲染为 failed。
pub fn collect_metrics() -> Result<SystemMetric, String> {
    #[cfg(feature = "native")]
    {
        metrics_native()
    }
    #[cfg(not(feature = "native"))]
    {
        Err("native 指标采集未启用（feature=native 未开启）".into())
    }
}

#[cfg(feature = "native")]
fn metrics_native() -> Result<SystemMetric, String> {
    // —— 并行采样：CPU（含 500ms 双采样）与网络（含 1s 双采样）各自 sleep，
    //    顺序执行会叠加约 1.5s 阻塞；并行后总耗时取两者较大值（≈1s）。
    //    两者无共享状态，故用 `thread::scope` 并发，API 与返回结构保持不变。
    let (cpu_res, net_res) = std::thread::scope(|s| {
        let cpu_h = s.spawn(|| cpu::sample_cpu());
        let net_h = s.spawn(|| network::sample_network());
        (
            cpu_h
                .join()
                .unwrap_or_else(|_| Err("CPU 采样线程恐慌".to_string())),
            net_h.join().unwrap_or((None, None)),
        )
    });

    // —— CPU 总体：GetSystemTimes 双采样 ——
    let (cpu_percent, core_usages) = cpu_res?;

    // —— 内存：GlobalMemoryStatusEx ——
    let (ram_used, ram_total) = memory::sample_memory();

    // —— 磁盘 C:：GetDiskFreeSpaceExW ——
    let (disk_used, disk_total) = disk::sample_disk("C:\\");

    // —— 网络吞吐：GetIfTable 双采样求速率 ——
    let (down, up) = net_res;

    Ok(SystemMetric {
        cpu_percent,
        cpu_temp: None, // 无跨厂商可靠来源，恒为 None
        cpu_freq_ghz: None,
        cpu_core_usages: core_usages,
        ram_used_gb: ram_used,
        ram_total_gb: ram_total,
        gpu_percent: None,
        gpu_temp: None,
        vram_used_gb: None,
        vram_total_gb: None,
        disk_used_gb: disk_used,
        disk_total_gb: disk_total,
        net_download_mbs: down,
        net_upload_mbs: up,
        ping_ms: None,      // 由 probe_network_latency 单独提供
        health_score: None, // 由 UI 据 cpu/ram 计算
    })
}
