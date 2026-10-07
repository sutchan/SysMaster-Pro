// Web 平台桩 · 如实返回「全部未测得」，不伪造任何数值
// path: lib/services/system_metrics_web.dart v1.8.157
//
// Web 平台无 dart:io，无法调用 PowerShell/CIM 采集真实系统指标。
//
// ⚠️ **不得在此返回任何演示数值**：本服务的目的正是消灭「用 Random() 和
// 写死常量冒充本机实测」的缺陷（T-21）。任何在此处填写 32GB / 12GB /
// 88分之类的默认值，都会让 Web 端重新出现同一个问题。
import '../models/system_models.dart';
import 'system_metrics.dart';

class SystemMetricsService {
  static Future<SystemMetric> sample() async {
    return const SystemMetric(
      cpuPercent: null,
      cpuTemp: null,
      cpuFreqGHz: null,
      cpuCoreUsages: <double>[],
      ramUsedGB: null,
      ramTotalGB: null,
      gpuPercent: null,
      gpuTemp: null,
      vramUsedGB: null,
      vramTotalGB: null,
      diskUsedGB: null,
      diskTotalGB: null,
      netDownloadMBs: null,
      netUploadMBs: null,
      pingMs: null,
      healthScore: null,
    );
  }
}