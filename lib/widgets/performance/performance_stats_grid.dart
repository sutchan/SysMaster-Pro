// 实时性能统计网格：展示 CPU/内存/磁盘/网络 指标卡片。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 实时性能统计网格组件。
class PerformanceStatsGrid extends StatelessWidget {
  /// 性能优化状态数据。
  final PerformanceOptimizerState state;

  const PerformanceStatsGrid({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.latestStatistics == null) {
      return const Center(child: SysSkeleton());
    }

    final stats = state.latestStatistics!;
    final tokens = Theme.of(context).extension<ExtraTokens>()!;

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _StatCard(
          title: 'CPU使用率',
          value: '${stats.cpuUsage.toStringAsFixed(1)}%',
          icon: Icons.memory,
          color: tokens.info,
        ),
        _StatCard(
          title: '内存使用率',
          value: '${stats.memoryUsage.usagePercentage.toStringAsFixed(1)}%',
          icon: Icons.memory,
          color: tokens.success,
        ),
        _StatCard(
          title: '磁盘使用率',
          value: '${stats.diskUsage.toStringAsFixed(1)}%',
          icon: Icons.storage,
          color: tokens.warning,
        ),
        _StatCard(
          title: '网络速度',
          value:
              '${(stats.networkSpeed.download / 1024 / 1024).toStringAsFixed(1)} MB/s',
          icon: Icons.network_check,
          color: tokens.info,
        ),
      ],
    );
  }
}

/// 单个性能指标卡片。
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'perf_feature_card',
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withAlpha(26), color.withAlpha(13)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(77)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Semantics(
                identifier: 'perf_feature_icon',
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withAlpha(51),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 28, color: color),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}