// C 盘用量卡片：展示已用/剩余/占用率。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/utils/file_size_format.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// C 盘使用情况卡片。
class CDriveUsageCard extends StatelessWidget {
  const CDriveUsageCard({required this.usage, super.key});

  final DiskUsage? usage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (usage == null) {
      return const Center(child: SysSkeleton());
    }

    final usedPercentage = usage!.totalSize > 0
        ? (usage!.usedSize / usage!.totalSize) * 100
        : 0;

    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              identifier: 'c_drive_usage_title',
              child: Text(
                l10n.cDriveUsage,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 24,
              child: Semantics(
                identifier: 'c_drive_usage_bar',
                child: SysProgress(value: usedPercentage / 100),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${l10n.used}: ${formatFileSize(usage!.usedSize)}'),
                Text('${l10n.free}: ${formatFileSize(usage!.freeSize)}'),
                Text('${l10n.total}: ${formatFileSize(usage!.totalSize)}'),
              ],
            ),
            Text('${l10n.usageRate}${usedPercentage.toStringAsFixed(1)}%'),
          ],
        ),
      ),
    );
  }
}