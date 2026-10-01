// 系统信息页·健康评分卡片（从 system_info_parts.dart 抽离，独立 library）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

class SystemInfoHealthCard extends StatelessWidget {
  final SystemHealthStatus health;
  const SystemInfoHealthCard({super.key, required this.health});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    if (!health.isAvailable) {
      return SysCard(
        title: l10n.healthScore,
        icon: const Icon(Icons.health_and_safety),
        child: Text(
          '检测暂不可用，请稍后重试',
          style: TextStyle(fontSize: 14, color: extra.mutedForeground),
        ),
      );
    }
    final score = health.performanceScore;
    final color = score >= 80
        ? extra.success
        : score >= 60
        ? extra.warning
        : cs.error;
    return SysCard(
      title: l10n.healthScore,
      icon: const Icon(Icons.health_and_safety),
      child: Row(
        children: [
          Semantics(
            identifier: 'health_score',
            child: Text(
              '$score',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SysBadge(label: health.overallStatus),
                const SizedBox(height: 6),
                Text(
                  '${l10n.cpu}: ${health.cpuStatus} · ${l10n.memory}: ${health.memoryStatus} · ${l10n.disk}: ${health.diskStatus}',
                  style: TextStyle(fontSize: 12, color: extra.mutedForeground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
