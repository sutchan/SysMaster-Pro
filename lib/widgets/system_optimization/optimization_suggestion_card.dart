// 优化建议卡片：展示单条优化建议并提供一键应用。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 系统优化建议卡片。
class OptimizationSuggestionCard extends StatelessWidget {
  /// 建议标题。
  final String title;
  /// 建议描述。
  final String description;
  /// 影响等级（1-5）。
  final int impactLevel;
  /// 是否已应用（已应用则禁用操作）。
  final bool isApplied;
  /// 是否能操作（整体优化进行中时为 false）。
  final bool enabled;
  /// 应用该建议回调。
  final VoidCallback? onApply;

  const OptimizationSuggestionCard({
    super.key,
    required this.title,
    required this.description,
    required this.impactLevel,
    required this.isApplied,
    required this.enabled,
    required this.onApply,
  });

  // 影响等级颜色
  SysBadgeVariant _impactBadge(int level) {
    if (level >= 4) return SysBadgeVariant.destructive;
    if (level >= 3) return SysBadgeVariant.warning;
    return SysBadgeVariant.info;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return SysCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    SysBadge(
                      label: '${loc.colPriority}: $impactLevel',
                      variant: _impactBadge(impactLevel),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SysButton(
            label: loc.optimize,
            size: SysButtonSize.sm,
            leadingIcon: const Icon(Icons.tune, size: 16),
            enabled: enabled,
            onPressed: onApply,
          ),
        ],
      ),
    );
  }
}