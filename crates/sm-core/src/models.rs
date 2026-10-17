//! crates/sm-core/src/models.rs v1.8.169
//!
//! M-06~M-14 数据契约：对齐 Dart 侧 `lib/models/*`，逐字段同名、可空语义一致。
//! IPC 序列化字段名与 Dart `toJson` / TS interface 一致（camelCase，GB/MB/GHz 保留大写）。
//!
//! 红线（rust-migration-plan §5 / §8）：
//! - `SystemMetric` 可空字段 `None` = 本次未测得，**绝不默认 0**（缺键 ≠ 零）；
//! - 采集类列表的三态「如实」语义见 [`crate::list_result::CollectList`]。

use serde::{Deserialize, Serialize};

/// 实时系统指标快照（对齐 `lib/models/system_metric.dart`）。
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
            (Some(u), Some(t)) if t > 0.0 => Some(u / t * 100.0),
            _ => None,
        }
    }

    fn free(used: Option<f64>, total: Option<f64>) -> Option<f64> {
        match (used, total) {
            (Some(u), Some(t)) if t > 0.0 => Some(t - u),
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

/// 活动网络连接（对齐 `lib/models/network.dart` NetworkConnection）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct NetworkConnection {
    /// TCP / UDP。
    pub protocol: String,
    pub local_address: String,
    pub remote_address: String,
    /// ESTABLISHED / LISTENING / TIME_WAIT（已归一化，见 [`crate::net`]）。
    pub state: String,
    pub process_name: String,
    pub pid: i64,
}

/// 单个应用的历史流量与当前速率（对齐 NetworkAppUsage）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct NetworkAppUsage {
    pub app_name: String,
    pub icon: String,
    pub download_mb: f64,
    pub upload_mb: f64,
    pub current_speed_mbs: f64,
}

/// 开机自启项（对齐 `lib/models/startup_item.dart`）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct StartupItem {
    pub id: String,
    pub name: String,
    pub publisher: String,
    pub path: String,
    /// 来源类型：注册表启动项 / Windows 服务 / 计划任务。
    #[serde(rename = "type")]
    pub item_type: String,
    /// 开机耗时影响等级：高 / 中 / 低。
    pub impact: String,
    pub boot_delay_seconds: f64,
    pub is_enabled: bool,
}

/// 大文件（>1GB）条目（对齐 `lib/models/cleaner.dart` LargeFileItem）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LargeFileItem {
    pub name: String,
    pub path: String,
    #[serde(rename = "sizeGB")]
    pub size_gb: f64,
    /// 分类标签：视频媒体 / 安装包 / 虚拟机镜像 / 数据库缓存 等。
    pub category: String,
    /// ISO-8601 时间串（Dart `DateTime` 的序列化形态）。
    pub last_modified: String,
    pub is_selected: bool,
}

/// 进程条目（对齐 `lib/models/process.dart` ProcessInfo）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ProcessInfo {
    pub pid: i64,
    pub name: String,
    /// 实时 CPU 占用百分比（M-07 采两轮差值，未测得为 `None`）。
    #[serde(default)]
    pub cpu_percent: Option<f64>,
    /// 工作集（MB），未测得为 `None`（缺键 ≠ 零）。
    #[serde(default)]
    pub working_set_mb: Option<f64>,
    /// 是否系统/受保护进程（结束操作需白名单保护）。
    #[serde(default)]
    pub is_system: bool,
}

/// PID → 进程名实时复核结果（M-07 `query_process_name`）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ProcessNameQuery {
    pub pid: i64,
    pub name: String,
}

/// 硬件透视 + S.M.A.R.T.（对齐 `lib/models/hardware.dart`）。
///
/// S.M.A.R.T. 温度/健康当前无可靠跨厂商原生来源，恒为 `None`（未接入），
/// 由 [`crate::models::HardwareInfo::smart`] 承载，缺测不得伪装。
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct HardwareInfo {
    pub cpu_name: String,
    pub cpu_physical_cores: u32,
    pub cpu_logical_cores: u32,
    #[serde(rename = "ramTotalGB")]
    pub ram_total_gb: f64,
    pub gpu_name: String,
    pub motherboard: String,
    pub disks: Vec<DiskInfo>,
    pub smart: Option<SmartInfo>,
}

/// 单块磁盘的容量与（若可测）S.M.A.R.T. 概要。
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct DiskInfo {
    pub model: String,
    pub mount: String,
    #[serde(rename = "totalGB")]
    pub total_gb: f64,
    #[serde(rename = "usedGB")]
    pub used_gb: f64,
    pub health: Option<DiskHealth>,
}

/// 磁盘健康（S.M.A.R.T. 派生，未接入为 `None`）。
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct DiskHealth {
    pub life_left_percent: Option<f64>,
    pub temperature_c: Option<f64>,
    pub status: String,
}

/// 整机 S.M.A.R.T. 汇总（NVMe/SSD 寿命与健康），未接入为 `None`。
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SmartInfo {
    pub nvme_health_percent: Option<f64>,
    pub temperature_c: Option<f64>,
    pub status: String,
}

/// 内存整理结果（M-09 `trim_memory`，对齐 `MaintenanceResult` 内存分支口径）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct TrimResult {
    pub trimmed_count: i64,
    pub failed_count: i64,
    /// 释放的工作集（MB），成功进程回收前后差值之和。
    pub freed_mb: f64,
    pub message: String,
}

/// 垃圾清理结果（M-09 `clean_junk`，回收站软删）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct CleanResult {
    pub file_count: i64,
    pub cleaned_bytes: u64,
    /// 实际清理的分类标签清单（白名单：系统 Temp / 浏览器缓存 / WinUpdate 下载）。
    pub categories: Vec<String>,
    pub message: String,
}

/// 网络延迟测速结果（M-06/M-10 `probe_network_latency`）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LatencyResult {
    pub target: String,
    pub ping_ms: Option<i64>,
    pub message: String,
}

/// 启动项开关结果（M-08 `toggle_startup_item`）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct StartupToggleResult {
    pub id: String,
    pub enabled: bool,
    pub ok: bool,
    pub message: String,
}

/// 维护动作结果（M-14 `run_maintenance`，对齐 Dart `MaintenanceResult` 纯逻辑口径）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct MaintenanceResult {
    pub action: String,
    pub ok: bool,
    pub detail: String,
    /// 累计释放量（内存 GB / 磁盘 GB 分别计数，与 Dart 同口径）。
    #[serde(rename = "freedRamGB")]
    pub freed_ram_gb: f64,
    #[serde(rename = "freedDiskGB")]
    pub freed_disk_gb: f64,
}

#[cfg(test)]
mod tests {
    use super::*;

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
}
