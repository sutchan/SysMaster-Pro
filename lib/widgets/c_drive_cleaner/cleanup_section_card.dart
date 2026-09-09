// 清理执行卡片：触发清理并展示进度。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 执行清理入口与进度展示卡片。
class CleanupSectionCard extends StatelessWidget {
  const CleanupSectionCard({
    required this.isCleaning,
    required this.cleanProgress,
    required this.onCleanup,
    super.key,
  });

  final bool isCleaning;
  final double cleanProgress;
  final VoidCallback onCleanup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.executeCleanup,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(l10n.clickToStartCleanup),
            const SizedBox(height: 20),
            if (isCleaning)
              Column(
                children: [
                  Semantics(
                    identifier: 'c_drive_cleanup_progress',
                    child: SysProgress(value: cleanProgress),
                  ),
                  const SizedBox(height: 10),
                  Text('${l10n.cleaning}${(cleanProgress * 100).toStringAsFixed(0)}%'),
                ],
              )
            else
              Center(
                child: SysButton(
                  onPressed: onCleanup,
                  leadingIcon: const Icon(Icons.delete),
                  label: l10n.startCleanup,
                  variant: SysButtonVariant.destructive,
                ),
              ),
          ],
        ),
      ),
    );
  }
}