// 清理选项卡片：选择要清理的文件类别。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/providers/c_drive_cleaner_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 清理选项选择卡片。
class CleanupOptionsCard extends StatelessWidget {
  const CleanupOptionsCard({
    required this.provider,
    required this.onSelectLarge,
    required this.onSelectDuplicate,
    super.key,
  });

  final CDriveCleanerProvider provider;
  final VoidCallback onSelectLarge;
  final VoidCallback onSelectDuplicate;

  void _onChanged(CDriveCleanOption option, bool value) {
    provider.setCleanOption(option, value);
    if (option == CDriveCleanOption.largeFiles && value) onSelectLarge();
    if (option == CDriveCleanOption.duplicateFiles && value) onSelectDuplicate();
  }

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
              l10n.cleanupOptions,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              title: Text(l10n.cleanTempFiles),
              value: provider.cleanTempFiles,
              onChanged: (v) => _onChanged(CDriveCleanOption.tempFiles, v!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanCacheFiles),
              value: provider.cleanCacheFiles,
              onChanged: (v) => _onChanged(CDriveCleanOption.cacheFiles, v!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanLogFiles),
              value: provider.cleanLogFiles,
              onChanged: (v) => _onChanged(CDriveCleanOption.logFiles, v!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanBrowserCache),
              value: provider.cleanBrowserCache,
              onChanged: (v) => _onChanged(CDriveCleanOption.browserCache, v!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanWindowsUpdateTemp),
              value: provider.cleanWindowsUpdateTemp,
              onChanged: (v) =>
                  _onChanged(CDriveCleanOption.windowsUpdateTemp, v!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanAppTempFiles),
              value: provider.cleanAppTempFiles,
              onChanged: (v) => _onChanged(CDriveCleanOption.appTempFiles, v!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanLargeFiles),
              value: provider.cleanLargeFiles,
              onChanged: (v) => _onChanged(CDriveCleanOption.largeFiles, v!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanDuplicateFiles),
              value: provider.cleanDuplicateFiles,
              onChanged: (v) =>
                  _onChanged(CDriveCleanOption.duplicateFiles, v!),
            ),
            CheckboxListTile(
              title: Text(l10n.emptyRecycleBin),
              value: provider.emptyRecycleBin,
              onChanged: (v) => _onChanged(CDriveCleanOption.recycleBin, v!),
            ),
          ],
        ),
      ),
    );
  }
}