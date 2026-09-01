import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/widgets/metric_card.dart';

class DashboardMetricGrid extends StatelessWidget {
  final PerformanceMonitorProvider pm;

  const DashboardMetricGrid({super.key, required this.pm});

  static SysMetricStatus _metricStatus(double v) => v >= 85
      ? SysMetricStatus.danger
      : v >= 70
      ? SysMetricStatus.warning
      : SysMetricStatus.normal;

  @override
  Widget build(BuildContext context) {
    final hasData =
        pm.cpuData != null &&
        pm.memoryData != null &&
        pm.diskData != null &&
        pm.networkData != null;

    final cpu = pm.cpuData?.usage ?? 0;
    final mem = pm.memoryData?.usage ?? 0;
    final disk = pm.diskData?.utilization ?? 0;
    final netDown = pm.networkData?.downloadSpeed ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 900
            ? 4
            : w >= 600
            ? 2
            : 1;
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2.4,
          children: [
            SysMetricCard(
              label: 'CPU',
              value: cpu.toStringAsFixed(0),
              unit: '%',
              icon: Icons.memory,
              status: _metricStatus(cpu),
              isLoading: !hasData,
              sparkline: pm.getCpuHistory().map((e) => e.usage).toList(),
            ),
            SysMetricCard(
              label: '内存',
              value: mem.toStringAsFixed(0),
              unit: '%',
              icon: Icons.storage,
              status: _metricStatus(mem),
              isLoading: !hasData,
              sparkline: pm.getMemoryHistory().map((e) => e.usage).toList(),
            ),
            SysMetricCard(
              label: '磁盘',
              value: disk.toStringAsFixed(0),
              unit: '%',
              icon: Icons.disc_full,
              status: _metricStatus(disk),
              isLoading: !hasData,
              sparkline: pm.getDiskHistory().map((e) => e.utilization).toList(),
            ),
            SysMetricCard(
              label: '网络',
              value: netDown.toStringAsFixed(1),
              unit: 'MB/s',
              icon: Icons.wifi,
              status: SysMetricStatus.normal,
              isLoading: !hasData,
              sparkline: pm
                  .getNetworkHistory()
                  .map((e) => e.downloadSpeed)
                  .toList(),
            ),
          ],
        );
      },
    );
  }
}
