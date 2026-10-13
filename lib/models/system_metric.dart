// lib/models/system_metric.dart v1.8.161
// 实时系统指标快照。由 SystemMetricsService 周期性刷新，DashboardScreen 消费。

/// 某一时刻的 CPU / 内存 / GPU / 磁盘 / 网络综合指标。
///
/// ## T-21：字段为何全部可空
///
/// 旧版本所有字段都是**非空** `double`。这在结构上**迫使**调用方必须给出
/// 数字——于是未接入真实来源的指标（GPU 占用 / CPU 温度 / 显存）只能靠
/// 「由 CPU 负载反推」（`45 + cpu/100*25`）或「写死常量」（32GB / 12GB /
/// 512GB）来填满。**编造数据由此成为类型层面的必然选择**，而非作者疏忽：
/// 非空字段根本无法表达「这项没测到」。
///
/// 现全部改为可空，语义严格二分：
/// - `null` = **本次未测得**（无数据来源 / 采集失败）——UI 必须显示「--」
///   或「未接入」，**绝不可**用 0 或任何默认值代替；
/// - 数值 = 真实采集到的实测值。
///
/// 这是 T-19「禁止把 failed 折叠成 ok + 占位数据」在模型层的落地，
/// 也是 T-21 能够真正修掉编造数据的前提。
class SystemMetric {
  final double? cpuPercent;

  /// CPU 温度。Windows 无跨厂商可靠来源，当前恒为 null（未接入）。
  final double? cpuTemp;

  final double? cpuFreqGHz;

  /// 逐核心负载。长度以**实测逻辑核数**为准（不再是固定 16）。
  final List<double> cpuCoreUsages;

  final double? ramUsedGB;
  final double? ramTotalGB;

  /// GPU 指标当前均未接入真实来源，恒为 null。
  final double? gpuPercent;
  final double? gpuTemp;
  final double? vramUsedGB;
  final double? vramTotalGB;

  final double? diskUsedGB;
  final double? diskTotalGB;

  final double? netDownloadMBs;
  final double? netUploadMBs;

  /// 由 PingService 单独提供，指标采样不负责，恒为 null。
  final int? pingMs;

  /// 健康分。仅在 CPU 与内存**均测得**时计算，否则为 null。
  final int? healthScore;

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

  /// 全部字段均未测得的空快照（Web 桩 / 采集失败的统一表示）。
  static const SystemMetric unavailable = SystemMetric(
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

  /// 内存占用百分比；未测得或总量为 0 时返回 null。
  double? get ramPercent {
    final double? total = ramTotalGB;
    final double? used = ramUsedGB;
    if (total == null || used == null || total <= 0) return null;
    return (used / total) * 100.0;
  }

  double? get vramPercent {
    final double? total = vramTotalGB;
    final double? used = vramUsedGB;
    if (total == null || used == null || total <= 0) return null;
    return (used / total) * 100.0;
  }

  double? get diskPercent {
    final double? total = diskTotalGB;
    final double? used = diskUsedGB;
    if (total == null || used == null || total <= 0) return null;
    return (used / total) * 100.0;
  }

  double? get ramFreeGB {
    final double? total = ramTotalGB;
    final double? used = ramUsedGB;
    if (total == null || used == null || total <= 0) return null;
    return total - used;
  }

  double? get diskFreeGB {
    final double? total = diskTotalGB;
    final double? used = diskUsedGB;
    // 与 ramPercent / diskPercent 保持同一口径：总量为 0 表示「容量未测得」，
    // 此时算出的 0 会把「没数据」伪装成「0 GB 可用」，属同一反模式。
    if (total == null || used == null || total <= 0) return null;
    return total - used;
  }
}

/// 「未测得」在 UI 上的统一占位文本。
///
/// 单点定义，避免各屏各写一个 `'--'` / `'未接入'` 而在文案上再次分裂。
/// ⚠️ 这是**「无数据」的显式表达**，不是默认值：它绝不可参与任何算术运算。
const String kMetricUnavailable = '--';