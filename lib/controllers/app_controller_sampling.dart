// lib/controllers/app_controller_sampling.dart v1.8.162
// 采样分片：指标 / 进程 / 连接三类定时真实采样（原 main.dart 的
// _startMetricsSampling / _sampleOnce / _refreshProcesses / _refreshConnections）。

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/system_models.dart';
import '../services/network_connection_service.dart';
import '../services/process_service.dart';
import '../services/system_metrics.dart';
import 'app_controller.dart';

/// 定时采样与刷新逻辑（mixin）。
mixin AppControllerSampling on AppControllerBase {
  /// 指标刷新周期（秒），由 Shell 的设置页同步。
  int refreshIntervalSec = 2;

  Timer? metricsTimer;

  /// 进程列表刷新定时器（与 [metricsTimer] 独立）。
  Timer? processTimer;

  /// 网络连接表刷新定时器（与 [metricsTimer] / [processTimer] 独立）。
  Timer? connectionTimer;

  /// 指标采样是否正在进行（重入守卫）。
  ///
  /// PowerShell 单次采样最长 8s，而刷新周期可设为 1s。无守卫时每周期都会
  /// 拉起一个新 powershell，8s 内可堆积 8 个并发进程，彼此抢占 CPU 并使
  /// 各自的采集结果在返回时已过期——即「测得的值不是当下的值」。
  bool sampleInFlight = false;

  /// 进程列表采集是否正在进行（重入守卫）。
  bool processRefreshInFlight = false;

  /// 连接列表采集是否正在进行（重入守卫）。
  bool connectionRefreshInFlight = false;

  /// 进程列表刷新周期（秒）。与指标刷新**刻意错开**：进程枚举开销高于
  /// 指标采样，与指标同频会显著抬高 PowerShell 并发数。
  static const int processRefreshSec = 10;

  /// 网络连接表刷新周期（秒）。连接状态变化以「分钟级」为主，
  /// 更短周期只会持续拉起 PowerShell 而几乎不产生新信息。
  static const int connectionRefreshSec = 10;

  @override
  void syncRefreshInterval(int seconds) {
    if (refreshIntervalSec == seconds) return;
    refreshIntervalSec = seconds;
    startMetricsSampling();
  }

  @override
  void startMetricsSampling() {
    stopMetricsSampling();
    metricsTimer = Timer.periodic(Duration(seconds: refreshIntervalSec), (timer) {
      if (!isActive) return;
      unawaited(sampleOnce());
    });
    // 进程列表用**独立定时器**，与指标周期解耦。
    // 早期实现试图用 `timer.tick % processRefreshSec` 挂在同一个定时器上，
    // 但刷新周期可取 1/2/5 秒而 processRefreshSec 为 10：取模条件在某些
    // 组合下永远不成立（进程列表静默永不刷新）。两个定时器各自独立。
    processTimer = Timer.periodic(
      const Duration(seconds: processRefreshSec),
      (Timer _) {
        if (!isActive) return;
        unawaited(refreshProcesses());
      },
    );
    // 连接表同样用独立定时器：它与进程列表是两次不同的 PowerShell 调用，
    // 挂在同一 timer 上会让两个采集在同 tick 内并发拉起进程。
    connectionTimer = Timer.periodic(
      const Duration(seconds: connectionRefreshSec),
      (Timer _) {
        if (!isActive) return;
        unawaited(refreshConnections());
      },
    );
    // 立即各采一次，避免首屏长时间显示「--」/ 空进程列表 / 空连接表。
    unawaited(sampleOnce());
    unawaited(refreshProcesses());
    unawaited(refreshConnections());
  }

  @override
  void stopMetricsSampling() {
    metricsTimer?.cancel();
    processTimer?.cancel();
    connectionTimer?.cancel();
    metricsTimer = null;
    processTimer = null;
    connectionTimer = null;
  }

  /// 真实枚举本机进程并写入状态（T-21）。
  ///
  /// 失败时**保留上一次的真实列表**（不清空），并把 [processListOk] 置 false
  /// + 写入中文原因：清空会让用户误以为本机进程已全部消失，而静默保留旧数据
  /// 又会把「陈旧」伪装成「当前」。
  Future<void> refreshProcesses() async {
    if (processRefreshInFlight) return;
    processRefreshInFlight = true;
    final ProcessListResult result;
    try {
      result = await ProcessListService.list();
    } finally {
      processRefreshInFlight = false;
    }
    if (!isActive) return;
    processListOk = result.ok;
    processListMessage = result.message;
    if (result.ok) {
      processes = result.processes;
    }
    notifyListeners();
    if (!result.ok) {
      addLog(LogLevel.warning, '进程管理', result.message);
    }
  }

  /// 真实枚举本机 TCP/UDP 连接并写入状态（T-21）。
  ///
  /// 失败时**保留上一次的真实列表**（不清空）——理由与 [refreshProcesses]
  /// 完全一致。额外约束：**不对连接数做静默截断**，超出上限时由采集层在
  /// message 中显式说明（见 kMaxConnections）。
  Future<void> refreshConnections() async {
    if (connectionRefreshInFlight) return;
    connectionRefreshInFlight = true;
    final ConnectionListResult result;
    try {
      result = await NetworkConnectionService.list();
    } finally {
      connectionRefreshInFlight = false;
    }
    if (!isActive) return;
    // 必须在覆盖前取旧状态：之后再判断「是否由成功转为失败」永远为 false。
    final bool wasOk = connectionListOk;
    connectionListOk = result.ok;
    connectionListMessage = result.message;
    if (result.ok) {
      connections = result.connections;
    }
    notifyListeners();
    // 失败日志只在「由成功转为失败」时记一次，避免每 10s 刷屏。
    if (!result.ok && wasOk) {
      addLog(LogLevel.warning, '网络监控', result.message);
    }
  }

  /// 执行一次真实采样并写入状态。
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
      netHistory.add((down / 10.0 * 100.0).clamp(0.0, 100.0).toDouble());
      if (netHistory.length > 10) netHistory.removeAt(0);
    }
    notifyListeners();
  }
}
