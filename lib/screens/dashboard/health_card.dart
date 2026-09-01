import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class DashboardHealthCard extends StatelessWidget {
  final PerformanceMonitorProvider pm;

  const DashboardHealthCard({super.key, required this.pm});

  static SysBadgeVariant _healthBadge(double v) => v >= 85
      ? SysBadgeVariant.destructive
      : v >= 70
      ? SysBadgeVariant.warning
      : SysBadgeVariant.success;

  static String _healthText(double v) => v >= 85
      ? 'Critical'
      : v >= 70
      ? 'Warning'
      : 'Good';

  @override
  Widget build(BuildContext context) {
    final cpu = pm.cpuData?.usage ?? 0;
    final mem = pm.memoryData?.usage ?? 0;
    final disk = pm.diskData?.utilization ?? 0;

    return SysCard(
      child: Column(
        children: [
          _healthRow(context, 'CPU 健康', cpu),
          const Divider(),
          _healthRow(context, '内存健康', mem),
          const Divider(),
          _healthRow(context, '磁盘健康', disk),
          const Divider(),
          _healthRow(context, '网络健康', 0, fixed: 'Good'),
        ],
      ),
    );
  }

  Widget _healthRow(
    BuildContext context,
    String title,
    double usage, {
    String? fixed,
  }) {
    final v = fixed != null ? 0.0 : usage;
    final badge = fixed != null ? SysBadgeVariant.success : _healthBadge(v);
    final text = fixed ?? _healthText(v);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          SysBadge(label: text, variant: badge),
        ],
      ),
    );
  }
}
