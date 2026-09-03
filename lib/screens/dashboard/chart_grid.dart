import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/chart_widget.dart';

class DashboardChartGrid extends StatelessWidget {
  final PerformanceMonitorProvider pm;

  const DashboardChartGrid({super.key, required this.pm});

  @override
  Widget build(BuildContext context) {
    final extra = Theme.of(context).extension<ExtraTokens>()!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 700 ? 2 : 1;
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.6,
          children: [
            SimpleLineChart(
              title: 'CPU 使用率',
              dataPoints: pm.getCpuHistory().map((e) => e.usage).toList(),
              maxY: 100,
              lineColor: extra.info,
            ),
            SimpleLineChart(
              title: '内存使用率',
              dataPoints: pm.getMemoryHistory().map((e) => e.usage).toList(),
              maxY: 100,
              lineColor: extra.brand,
            ),
          ],
        );
      },
    );
  }
}
