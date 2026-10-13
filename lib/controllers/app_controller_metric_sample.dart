// lib/controllers/app_controller_metric_sample.dart v1.8.162
// 单次指标采样（T-23）：从 AppControllerSampling 抽出，使采样分片保持在
// 200 行内。仅负责「调一次 PowerShell 采样并写入 SystemMetric / 历史序列」，
// 定时器调度仍留在 app_controller_sampling.dart。

import '../models/system_models.dart';
import '../services/system_metrics.dart';
import '../utils/format.dart';
import 'app_controller.dart';

/// 单次指标采样行为（mixin）。
mixin AppControllerMetricSample on AppControllerBase {
  /// 执行一次真实采样并写入状态。
  @override
  Future<void> sampleOnce() async {
    // 重入守卫：上一次采样未返回时直接跳过本轮，避免并发拉起 PowerShell。
    if (sampleInFlight) return;
    sampleInFlight = true;
    final SystemMetric sampled;
    try {
      sampled = await SystemMetricsService.sample();
    } finally {
      sampleInFlight = false;
    }
    // PowerShell 最长 8s，跨帧期间组件可能已卸载。
    if (!isActive) return;

    final double? cpu = sampled.cpuPercent;
    final double? ramUsed = sampled.ramUsedGB;

    // 无数据的字段沿用上一次实测值；**首次采样即无数据时保持 null**，
    // 绝不用 0 或随机值填补。
    metric = SystemMetric(
      cpuPercent: cpu ?? metric.cpuPercent,
      cpuTemp: sampled.cpuTemp,
      cpuFreqGHz: sampled.cpuFreqGHz,
      cpuCoreUsages: sampled.cpuCoreUsages.isEmpty
          ? metric.cpuCoreUsages
          : sampled.cpuCoreUsages,
      ramUsedGB: ramUsed ?? metric.ramUsedGB,
      ramTotalGB: sampled.ramTotalGB ?? metric.ramTotalGB,
      // GPU / 显存 / CPU 温度尚无可靠来源，保持 null（未接入），
      // 不再用「由 CPU 负载反推」的方式伪造。
      gpuPercent: null,
      gpuTemp: null,
      vramUsedGB: null,
      vramTotalGB: null,
      diskUsedGB: sampled.diskUsedGB ?? metric.diskUsedGB,
      diskTotalGB: sampled.diskTotalGB ?? metric.diskTotalGB,
      netDownloadMBs: sampled.netDownloadMBs,
      netUploadMBs: sampled.netUploadMBs,
      pingMs: null, // 由 PingService 提供
      healthScore: sampled.healthScore ?? metric.healthScore,
    );

    // 历史序列仅在测得真实值时追加，避免把「无数据」画成折线。
    if (cpu != null) {
      cpuHistory.add(cpu);
      if (cpuHistory.length > 10) cpuHistory.removeAt(0);
    }
    final double? ramPct = sampled.ramPercent;
    if (ramPct != null) {
      ramHistory.add(ramPct);
      if (ramHistory.length > 10) ramHistory.removeAt(0);
    }
    // GPU 序列已无真实来源，清空而非继续展示历史随机点。
    gpuHistory.clear();
    final double? down = sampled.netDownloadMBs;
    if (down != null) {
      // v1.8.163：原为 `down / 10.0 * 100`，与两处进度条的
      // `scale: 15.0` / `scale: 20.0` 三者互不一致 —— 同一张卡片上
      // 进度条与趋势线读数不同比例。现统一走 netThroughputToTrend。
      netHistory.add(netThroughputToTrend(down));
      if (netHistory.length > 10) netHistory.removeAt(0);
    }
    notifyListeners();
  }
}
