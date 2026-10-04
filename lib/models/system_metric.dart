// lib/models/system_metric.dart v1.8.149
// 实时系统指标快照。由 metrics_state 周期性刷新，DashboardScreen 消费。

/// 某一时刻的 CPU / 内存 / GPU / 磁盘 / 网络综合指标。
class SystemMetric {
  final double cpuPercent;
  final double cpuTemp;
  final double cpuFreqGHz;
  final List<double> cpuCoreUsages; // 16 核详细负载

  final double ramUsedGB;
  final double ramTotalGB;

  final double gpuPercent;
  final double gpuTemp;
  final double vramUsedGB;
  final double vramTotalGB;

  final double diskUsedGB;
  final double diskTotalGB;

  final double netDownloadMBs;
  final double netUploadMBs;
  final int pingMs;
  final int healthScore;

  const SystemMetric({
    required this.cpuPercent,
    required this.cpuTemp,
    required this.cpuFreqGHz,
    required this.cpuCoreUsages,
    required this.ramUsedGB,
    required this.ramTotalGB,
    required this.gpuPercent,
    required this.gpuTemp,
    required this.vramUsedGB,
    required this.vramTotalGB,
    required this.diskUsedGB,
    required this.diskTotalGB,
    required this.netDownloadMBs,
    required this.netUploadMBs,
    required this.pingMs,
    required this.healthScore,
  });

  double get ramPercent => (ramUsedGB / ramTotalGB) * 100.0;

  double get vramPercent => (vramUsedGB / vramTotalGB) * 100.0;

  double get diskPercent => (diskUsedGB / diskTotalGB) * 100.0;

  double get ramFreeGB => ramTotalGB - ramUsedGB;

  double get diskFreeGB => diskTotalGB - diskUsedGB;
}
