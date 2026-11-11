//! crates/sm-core/src/models/metric.rs v1.8.188
//!
//! 实时系统指标快照契约。从 `models.rs` 拆分（v1.8.182，单一职责：系统指标与派生计算）。

use serde::{Deserialize, Serialize};

/// 实时系统指标快照（现行 Rust 契约，取代 R-13 前的 `lib/models/system_metric.dart`）。
///
/// 全部数值字段可空：`None` = 本次未测得，UI 必须渲染「未接入」，禁止以 0 兜底
/// （T-19/T-21：非空字段会在类型层迫使调用方编造数字）。
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SystemMetric {
    pub cpu_percent: Option<f64>,
    /// CPU 温度：Windows 无跨厂商可靠来源，恒为 `None`（未接入）。
    pub cpu_temp: Option<f64>,
    #[serde(rename = "cpuFreqGHz")]
    pub cpu_freq_ghz: Option<f64>,
    /// 逐核心负载，长度以实测逻辑核数为准（不再是固定 16）。
    #[serde(default)]
    pub cpu_core_usages: Vec<f64>,
    #[serde(rename = "ramUsedGB")]
    pub ram_used_gb: Option<f64>,
    #[serde(rename = "ramTotalGB")]
    pub ram_total_gb: Option<f64>,
    /// GPU 指标当前均未接入真实来源，恒为 `None`。
    pub gpu_percent: Option<f64>,
    pub gpu_temp: Option<f64>,
    #[serde(rename = "vramUsedGB")]
    pub vram_used_gb: Option<f64>,
    #[serde(rename = "vramTotalGB")]
    pub vram_total_gb: Option<f64>,
    #[serde(rename = "diskUsedGB")]
    pub disk_used_gb: Option<f64>,
    #[serde(rename = "diskTotalGB")]
    pub disk_total_gb: Option<f64>,
    #[serde(rename = "netDownloadMBs")]
    pub net_download_mbs: Option<f64>,
    #[serde(rename = "netUploadMBs")]
    pub net_upload_mbs: Option<f64>,
    /// 由 PingService 单独提供，指标采样不负责，恒为 `None`。
    pub ping_ms: Option<i64>,
    /// 健康分：仅在 CPU 与内存**均测得**时计算，否则 `None`。
    pub health_score: Option<i64>,
}

impl SystemMetric {
    /// 全部字段未测得的空快照（Web 桩 / 采集失败的统一表示）。
    pub fn unavailable() -> Self {
        Self::default()
    }

    /// 占用百分比：未测得或总量 ≤ 0 时返回 `None`（总量 0 = 容量未测得，非 0%）。
    fn ratio(used: Option<f64>, total: Option<f64>) -> Option<f64> {
        match (used, total) {
            // 脏采集值（NaN/∞/负数/用量大于总量）不得产出 >100% 或 NaN，
            // 否则 UI 会渲染失真的占用率。有限值统一钳制到 [0, 100]。
            (Some(u), Some(t)) if t > 0.0 && t.is_finite() && u.is_finite() && u >= 0.0 => {
                Some((u / t * 100.0).clamp(0.0, 100.0))
            }
            _ => None,
        }
    }

    fn free(used: Option<f64>, total: Option<f64>) -> Option<f64> {
        match (used, total) {
            (Some(u), Some(t)) if t > 0.0 && t.is_finite() && u.is_finite() && u >= 0.0 => {
                Some((t - u).max(0.0))
            }
            _ => None,
        }
    }

    pub fn ram_percent(&self) -> Option<f64> {
        Self::ratio(self.ram_used_gb, self.ram_total_gb)
    }
    pub fn vram_percent(&self) -> Option<f64> {
        Self::ratio(self.vram_used_gb, self.vram_total_gb)
    }
    pub fn disk_percent(&self) -> Option<f64> {
        Self::ratio(self.disk_used_gb, self.disk_total_gb)
    }
    pub fn ram_free_gb(&self) -> Option<f64> {
        Self::free(self.ram_used_gb, self.ram_total_gb)
    }
    pub fn disk_free_gb(&self) -> Option<f64> {
        Self::free(self.disk_used_gb, self.disk_total_gb)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dirty_samples_never_produce_invalid_derived_values() {
        let oversized = SystemMetric {
            ram_used_gb: Some(20.0),
            ram_total_gb: Some(16.0),
            ..SystemMetric::unavailable()
        };
        assert_eq!(oversized.ram_percent(), Some(100.0));
        assert_eq!(oversized.ram_free_gb(), Some(0.0));

        let nan = SystemMetric {
            ram_used_gb: Some(f64::NAN),
            ram_total_gb: Some(16.0),
            ..SystemMetric::unavailable()
        };
        assert!(nan.ram_percent().is_none());
        assert!(nan.ram_free_gb().is_none());

        let inf = SystemMetric {
            ram_used_gb: Some(1.0),
            ram_total_gb: Some(f64::INFINITY),
            ..SystemMetric::unavailable()
        };
        assert!(inf.ram_percent().is_none());
    }

    #[test]
    fn unavailable_has_all_none_and_empty_cores() {
        let m = SystemMetric::unavailable();
        assert!(m.cpu_percent.is_none());
        assert!(m.ram_used_gb.is_none());
        assert!(m.net_download_mbs.is_none());
        assert!(m.cpu_core_usages.is_empty());
        // 缺测 ⇒ 派生百分比也必须为 None，绝不伪装成 0%
        assert!(m.ram_percent().is_none());
        assert!(m.disk_percent().is_none());
    }

    #[test]
    fn zero_total_is_not_a_ratio() {
        // 总量 0 = 容量未测得；此时算出的 0% 会把「没数据」伪装成「0 占用」。
        let m = SystemMetric {
            ram_used_gb: Some(0.0),
            ram_total_gb: Some(0.0),
            ..SystemMetric::unavailable()
        };
        assert!(m.ram_percent().is_none());
        assert!(m.ram_free_gb().is_none());
    }

    #[test]
    fn ratio_and_free_when_measured() {
        let m = SystemMetric {
            ram_used_gb: Some(8.0),
            ram_total_gb: Some(16.0),
            ..SystemMetric::unavailable()
        };
        assert_eq!(m.ram_percent(), Some(50.0));
        assert_eq!(m.ram_free_gb(), Some(8.0));
    }

    #[test]
    fn serializes_field_names_like_dart() {
        // 锁定 GB/MB/GHz 大写缩写：serde 默认 camelCase 会写成 ramUsedGb，与 Dart 不符。
        let m = SystemMetric {
            ram_used_gb: Some(1.0),
            net_download_mbs: Some(2.0),
            cpu_freq_ghz: Some(3.4),
            ..SystemMetric::unavailable()
        };
        let v = serde_json::to_value(&m).unwrap();
        assert!(v.get("ramUsedGB").is_some(), "须为 ramUsedGB");
        assert!(v.get("netDownloadMBs").is_some(), "须为 netDownloadMBs");
        assert!(v.get("cpuFreqGHz").is_some(), "须为 cpuFreqGHz");
        assert!(v.get("ramUsedGb").is_none());
        assert!(v.get("netDownloadMbs").is_none());
    }

    #[test]
    fn vram_and_disk_derived_when_measured() {
        // 覆盖 vram_percent / disk_percent / disk_free_gb 派生路径（此前无用例）。
        let m = SystemMetric {
            vram_used_gb: Some(2.0),
            vram_total_gb: Some(8.0),
            disk_used_gb: Some(100.0),
            disk_total_gb: Some(500.0),
            ..SystemMetric::unavailable()
        };
        assert_eq!(m.vram_percent(), Some(25.0));
        assert_eq!(m.disk_percent(), Some(20.0));
        assert_eq!(m.disk_free_gb(), Some(400.0));
    }
}
