// 进程资源统计栏：总进程/运行中/CPU/内存 指标卡片。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'process_helpers.dart';

/// 进程资源统计栏组件。
class ProcessStatsBar extends StatelessWidget {
  /// 进程资源统计数据。
  final ProcessResourceStats? stats;

  const ProcessStatsBar({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final items = [
      _Stat(
        '总进程',
        stats?.totalProcesses.toString() ?? '—',
        Icons.list_alt,
        SysMetricStatus.normal,
      ),
      _Stat(
        '运行中',
        stats?.runningProcesses.toString() ?? '—',
        Icons.play_circle,
        SysMetricStatus.normal,
      ),
      _Stat(
        'CPU 合计',
        '${(stats?.totalCpuUsage ?? 0).toStringAsFixed(1)}%',
        Icons.speed,
        SysMetricStatus.warning,
      ),
      _Stat(
        '内存合计',
        stats != null ? formatProcessMemory(stats!.totalMemoryUsage) : '—',
        Icons.memory,
        SysMetricStatus.normal,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.4,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => SysMetricCard(
          label: items[i].label,
          value: items[i].value,
          icon: items[i].icon,
          status: items[i].status,
        ),
      ),
    );
  }
}

class _Stat {
  final String label;
  final String value;
  final IconData icon;
  final SysMetricStatus status;
  const _Stat(this.label, this.value, this.icon, this.status);
}