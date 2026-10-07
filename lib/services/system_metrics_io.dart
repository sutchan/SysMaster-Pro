// 实时系统指标采集 · 原生平台实现（PowerShell CIM / PerfFormattedData）
// path: lib/services/system_metrics_io.dart v1.8.157
//
// 对应任务 T-21。设计要点：
// - **真实采集**：CPU 负载取 `Win32_Processor.LoadPercentage` 与
//   `Win32_PerfFormattedData_PerfOS_Processor` 的逐核占用；内存 / 磁盘取
//   `Win32_OperatingSystem` 与 `Win32_LogicalDisk`；网络吞吐取
//   `Win32_PerfFormattedData_Tcpip_NetworkInterface` 的收发速率；
// - **缺键 ≠ 零**：脚本对取不到的项**不输出该键**，Dart 侧据此判定
//   「未测得」，避免把「读不到」误当「真的是 0」；
// - **不伪造温度 / GPU / 显存**：本机无可靠来源的字段一律缺省，由UI 渲染
//   为「未接入」。旧实现用 `45 + cpu/100*25` 反推 CPU 温度、用写死的
//   `32GB / 12GB / 512GB` 充当容量，属编造数据，一律废弃；
// - **核心数自适应**：核心负载按实测逻辑核数返回，不再固定 16。
import 'dart:io';

import '../models/system_models.dart';
import 'system_metrics.dart';

class SystemMetricsService {
  /// 采集一次真实系统指标快照。
  ///
  /// 返回的[SystemMetric] 中，`null` 数值字段表示「本次未测得该指标」。
  static Future<SystemMetric> sample() async {
    if (!Platform.isWindows) {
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

    Map<String, String> kv = const <String, String>{};
    try {
      final ProcessResult result = await Process.run(
        'powershell',
        const <String>[
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          _script,
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 8));
      if (result.exitCode == 0) {
        kv = _parse((result.stdout as String? ?? '').trim());
      }
    } on Object {
      // 采集失败即「全部未测得」，不fallback 到任何演示数值。
      kv = const <String, String>{};
    }

    return _build(kv);
  }

  /// 由 KEY=VALUE 字典构建指标快照；缺失键一律留 null。
  static SystemMetric _build(Map<String, String> kv) {
    final double? totalRam = _d(kv, 'RAM_TOTAL_GB');
    final double? freeRam = _d(kv, 'RAM_FREE_GB');
    final double? totalDisk = _d(kv, 'DISK_TOTAL_GB');
    final double? freeDisk = _d(kv, 'DISK_FREE_GB');
    final double? cpuMhz = _d(kv, 'CPU_MHZ');
    final double? cpuMaxMhz = _d(kv, 'CPU_MAXMHZ');

    final List<double> coreLoads = _coreLoads(kv);

    // 健康分：仅在 CPU 与内存**都测得**时才计算，否则返回 null（不编造）。
    final double? cpu = _d(kv, 'CPU_LOAD');
    double? health;
    final double? ramUsed = (totalRam != null && freeRam != null)
        ? (totalRam - freeRam)
        : null;
    if (cpu != null && ramUsed != null && totalRam != null && totalRam > 0) {
      // 明确的评分口径：CPU 占用权重 0.5，内存占用权重 0.5。
      final double cpuScore = (100 - cpu).clamp(0.0, 100.0);
      final double ramScore = (100 - (ramUsed / totalRam) * 100).clamp(0.0, 100.0);
      health = cpuScore * 0.5 + ramScore * 0.5;
    }

    return SystemMetric(
      cpuPercent: cpu,
      cpuTemp: null, // 未接入：Windows 无可靠跨厂商 CPU 温度来源
      cpuFreqGHz: cpuMhz != null ? (cpuMhz / 1000.0) : null,
      cpuCoreUsages: coreLoads,
      ramUsedGB: ramUsed,
      ramTotalGB: totalRam,
      gpuPercent: null, // 未接入
      gpuTemp: null, // 未接入
      vramUsedGB: null, // 未接入
      vramTotalGB: null, // 未接入
      diskUsedGB: (totalDisk != null && freeDisk != null)
          ? (totalDisk - freeDisk)
          : null,
      diskTotalGB: totalDisk,
      netDownloadMBs: _d(kv, 'NET_DOWN_MBS'),
      netUploadMBs: _d(kv, 'NET_UP_MBS'),
      pingMs: null, // 由PingService 单独提供，不在此伪造
      healthScore: health != null ? health.round() : null,
    );
  }

  static double? _d(Map<String, String> kv, String key) {
    final double? v = double.tryParse(kv[key] ?? '');
    if (v == null || v.isNaN || v.isInfinite) return null;
    return v;
  }

  /// 解析逐核负载；实测核数为准，不足 8 个时补齐到 8 以免布局塌缩。
  static List<double> _coreLoads(Map<String, String> kv) {
    final String raw = kv['CPU_CORE_LOADS'] ?? '';
    if (raw.isEmpty) return const <double>[];
    final List<double> values = raw
        .split(',')
        .map((String s) => double.tryParse(s.trim()))
        .whereType<double>()
        .toList();
    if (values.isEmpty) return const <double>[];
    return values;
  }

  static Map<String, String> _parse(String out) {
    final Map<String, String> map = <String, String>{};
    for (final String line in out.split(RegExp(r'\r?\n'))) {
      final String t = line.trim();
      if (t.isEmpty) continue;
      final int idx = t.indexOf('=');
      if (idx > 0) map[t.substring(0, idx)] = t.substring(idx + 1).trim();
    }
    return map;
  }
}

/// 一次性采集脚本：**取不到的项不输出该键**。
const String _script = r'''
$ErrorActionPreference = 'SilentlyContinue'
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
if ($cpu) {
  $lp = $cpu.LoadPercentage
  if ($null -ne $lp) { Write-Output ('CPU_LOAD=' + $lp) }
  if ($cpu.NumberOfLogicalProcessors) { Write-Output ('CPU_LOGICAL=' + $cpu.NumberOfLogicalProcessors) }
  if ($cpu.CurrentClockSpeed -gt 0) { Write-Output ('CPU_MHZ=' + $cpu.CurrentClockSpeed) }
  if ($cpu.MaxClockSpeed -gt 0) { Write-Output ('CPU_MAXMHZ=' + $cpu.MaxClockSpeed) }
}
$perf = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -ne '_Total' } | Sort-Object -Property Name
if ($perf) {
  $vals = @()
  foreach ($p in $perf) {
    if ($null -ne $p.PercentProcessorTime) { $vals += [string]$p.PercentProcessorTime }
  }
  if ($vals.Count -gt 0) { Write-Output ('CPU_CORE_LOADS=' + ($vals -join ',')) }
}
$os = Get-CimInstance Win32_OperatingSystem
if ($os) {
  if ($os.TotalVisibleMemorySize -gt 0) { Write-Output ('RAM_TOTAL_GB=' + [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)) }
  if ($null -ne $os.FreePhysicalMemory -and $os.FreePhysicalMemory -gt 0) { Write-Output ('RAM_FREE_GB=' + [math]::Round($os.FreePhysicalMemory / 1MB, 2)) }
}
$sysDrive = $env:SystemDrive
if (-not $sysDrive) { $sysDrive = 'C:' }
$ld = Get-CimInstance Win32_LogicalDisk -Filter ("DeviceID='" + $sysDrive + "'") -ErrorAction SilentlyContinue
if (-not $ld) { $ld = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'" -ErrorAction SilentlyContinue }
if ($ld) {
  if ($ld.Size -gt 0) { Write-Output ('DISK_TOTAL_GB=' + [math]::Round($ld.Size / 1GB, 2)) }
  if ($null -ne $ld.FreeSpace -and $ld.FreeSpace -gt 0) { Write-Output ('DISK_FREE_GB=' + [math]::Round($ld.FreeSpace / 1GB, 2)) }
}
$net = Get-CimInstance Win32_PerfFormattedData_Tcpip_NetworkInterface -ErrorAction SilentlyContinue |
       Where-Object { $_.Name -ne '_Total' -and $_.BytesTotalPersec -gt 0 }
if ($net) {
  $down = 0; $up = 0
  foreach ($n in $net) {
    if ($n.ReceiveBytesPersec) { $down += [double]$n.ReceiveBytesPersec }
    if ($n.SentBytesPersec)   { $up += [double]$n.SentBytesPersec }
  }
  Write-Output ('NET_DOWN_MBS=' + [math]::Round($down / 1MB, 3))
  Write-Output ('NET_UP_MBS=' + [math]::Round($up / 1MB, 3))
}
''';