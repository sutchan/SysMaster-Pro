// 清理结果卡片：汇总释放空间、清理数量与失败详情。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/widgets/c_drive_cleaner/stat_card.dart';

/// 清理结果展示卡片。
class CleanupResultsCard extends StatelessWidget {
  const CleanupResultsCard({required this.result, super.key});

  final CDriveCleanupResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.cleanupResult,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                StatCard(l10n.freedSpace, result.freedSpaceString),
                StatCard(l10n.cleanedCount, '${result.totalFilesCleaned}'),
                StatCard(l10n.cleanupTimeLabel, '${result.cleanupTime.inSeconds}'),
              ],
            ),
            if (result.totalFailed > 0)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  l10n.failedFiles(result.totalFailed),
                  style: TextStyle(color: cs.error),
                ),
              ),
            if (result.errors.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ExpansionTile(
                  title: Text(l10n.errorDetails, style: TextStyle(color: cs.error)),
                  children: result.errors.map((error) => Text(error)).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}