// lib/controllers/app_controller_memory.dart v1.8.162
// 内存整理分片（T-16）：真实调用 kernel32!EmptyWorkingSet 回收工作集。
// 实现从原 AppControllerHandlers 迁移而来，按 T-23 分片设计归位。

import '../models/system_models.dart';
import '../services/memory_trim.dart';
import 'app_controller.dart';

/// 内存整理行为（mixin）。
mixin AppControllerMemory on AppControllerBase {
  /// 内存整理是否正在执行（重入守卫，见 [trimMemory]）。
  bool trimInFlight = false;

  /// 手动触发内存整理（T-16：真实调用 kernel32!EmptyWorkingSet 回收工作集）。
  ///
  /// 失败时**不修改**任何内存指标与累计值，仅按 warning 记录原因并提示用户，
  /// 避免把失败伪装成"释放了 2.4 GB"。
  @override
  Future<void> trimMemory() async {
    // 重入守卫：PowerShell 整理最长阻塞 25s，期间重复按快捷键/点按钮会并发
    // 拉起多个 powershell 进程，白白抢占 CPU 并让统计口径互相干扰。
    if (trimInFlight) return;
    trimInFlight = true;
    final MemoryTrimResult result;
    try {
      result = await MemoryTrimService.trim();
    } finally {
      trimInFlight = false;
    }
    if (!isActive) return;
    if (result.ok) {
      final double reclaimed = result.freedGB;
      final double? prevRamUsed = metric.ramUsedGB;
      cumulativeRamReclaimedGB += reclaimed;
      metric = SystemMetric(
        cpuPercent: metric.cpuPercent,
        cpuTemp: metric.cpuTemp,
        cpuFreqGHz: metric.cpuFreqGHz,
        cpuCoreUsages: metric.cpuCoreUsages,
        // 仅在已有实测内存值时才做扣减；未测得则保持 null。
        ramUsedGB: prevRamUsed == null
            ? null
            : (prevRamUsed - reclaimed).clamp(0.0, double.infinity).toDouble(),
        // T-21：原写死 32.0 / 12.0 / 512.0，与本机实际容量无关，
        // 整理内存时还会把正确采样到的容量**覆盖回假常量**。现一律沿用实测值。
        ramTotalGB: metric.ramTotalGB,
        gpuPercent: metric.gpuPercent,
        gpuTemp: metric.gpuTemp,
        vramUsedGB: metric.vramUsedGB,
        vramTotalGB: metric.vramTotalGB,
        diskUsedGB: metric.diskUsedGB,
        diskTotalGB: metric.diskTotalGB,
        netDownloadMBs: metric.netDownloadMBs,
        netUploadMBs: metric.netUploadMBs,
        pingMs: metric.pingMs,
        // T-21：原为 `min(100, healthScore + 4)`——每次整理内存凭空
        // 加 4 分，**没有任何评分依据**。现交由下一次真实采样按
        // 「CPU 占用 50% + 内存占用 50%」口径重算。
        healthScore: metric.healthScore,
      );
      notifyListeners();
    }
    addLog(
      result.ok ? LogLevel.success : LogLevel.warning,
      '内存整理',
      // ⚠️ 本方法现也被「一键体检」（Shell 的 quickOptimizeComplete）复用。
      // 该入口的语义是「全面优化」，但除内存整理外**没有任何其他优化项
      // 接入真实实现**。若只报「内存整理完成」，经此入口进来时用户会
      // 误以为「一键优化」已完成全部项目。故明确标注未接入的范围。
      result.ok
          ? '${result.message}（注：除内存工作集回收外，本工具尚未接入'
              '其他优化项的真实实现，「一键体检」不代表已完成全面优化）'
          : result.message,
    );
    onMessage?.call(
      result.ok
          ? '内存深度整理完成，释放 ${result.freedGB.toStringAsFixed(2)} GB 物理内存。'
          : '内存整理失败：${result.message}',
    );
  }
}
