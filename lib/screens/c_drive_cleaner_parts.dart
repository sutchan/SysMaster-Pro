import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/providers/c_drive_cleaner_provider.dart';
import 'package:sysmaster_pro/utils/file_size_format.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

// C 盘清理界面的纯展示组件与对话框（按职责从 c_drive_cleaner_screen 抽离）。
// 所有组件均为 StatelessWidget，数据通过构造函数注入，交互通过回调上抛。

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

class ScanSectionCard extends StatelessWidget {
  const ScanSectionCard({
    required this.isScanning,
    required this.scanProgress,
    required this.onScan,
    super.key,
  });

  final bool isScanning;
  final double scanProgress;
  final VoidCallback onScan;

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
              l10n.scanCDrive,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(l10n.scanDescription),
            const SizedBox(height: 20),
            if (isScanning)
              Column(
                children: [
                  Semantics(
                    identifier: 'c_drive_scan_progress',
                    child: SysProgress(value: scanProgress),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${l10n.scanning}${(scanProgress * 100).toStringAsFixed(0)}%',
                  ),
                ],
              )
            else
              Center(
                child: SysButton(
                  onPressed: onScan,
                  leadingIcon: const Icon(Icons.search),
                  label: l10n.startScanCDrive,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    required this.title,
    required this.value,
    super.key,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: TextStyle(color: cs.primary, fontSize: 13)),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FileCategoryRow extends StatelessWidget {
  const FileCategoryRow({
    required this.name,
    required this.size,
    required this.count,
    super.key,
  });

  final String name;
  final int size;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name),
          Text('${formatFileSize(size)} (${l10n.fileCount(count)})'),
        ],
      ),
    );
  }
}

class ScanResultsCard extends StatelessWidget {
  const ScanResultsCard({required this.result, super.key});

  final CDriveScanResult result;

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
              l10n.scanResults,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                StatCard(l10n.totalFiles, '${result.totalFiles}'),
                StatCard(
                  l10n.releasableSpace,
                  formatFileSize(result.totalJunkSize),
                ),
                StatCard(l10n.scanTime, '${result.scanTime.inSeconds}'),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.fileCategories,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            FileCategoryRow(l10n.tempFiles, result.tempFilesSize, result.tempFiles.length),
            FileCategoryRow(l10n.cacheFiles, result.cacheFilesSize, result.cacheFiles.length),
            FileCategoryRow(l10n.logFiles, result.logFilesSize, result.logFiles.length),
            FileCategoryRow(l10n.browserCache, result.browserCacheSize, result.browserCache.length),
            FileCategoryRow(
              l10n.windowsUpdateTemp,
              result.windowsUpdateTempSize,
              result.windowsUpdateTemp.length,
            ),
            FileCategoryRow(l10n.appTempFiles, result.appTempFilesSize, result.appTempFiles.length),
            FileCategoryRow(l10n.largeFilesLabel, result.largeFilesSize, result.largeFiles.length),
            FileCategoryRow(
              l10n.duplicateFilesLabel,
              result.duplicateFilesSize,
              result.duplicateFiles.length,
            ),
            FileCategoryRow(l10n.recycleBin, result.recycleBinSize, 0),
          ],
        ),
      ),
    );
  }
}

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
              onChanged: (v) => _onChanged(CDriveCleanOption.windowsUpdateTemp, v!),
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
              onChanged: (v) => _onChanged(CDriveCleanOption.duplicateFiles, v!),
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
                  Text(
                    '${l10n.cleaning}${(cleanProgress * 100).toStringAsFixed(0)}%',
                  ),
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

void showLargeFilesDialog(BuildContext context, CDriveCleanerProvider provider) {
  final l10n = AppLocalizations.of(context)!;
  if (provider.scanResult?.largeFiles.isEmpty ?? true) {
    SysToast.show(context, l10n.noLargeFiles, type: SysToastType.error);
    return;
  }

  showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: Text(l10n.selectLargeFiles),
        content: SizedBox(
          width: 600,
          height: 400,
          child: ListView.builder(
            itemCount: provider.scanResult!.largeFiles.length,
            itemBuilder: (ctx, index) {
              final file = provider.scanResult!.largeFiles[index];
              final isSelected = provider.selectedLargeFiles.contains(file);
              return CheckboxListTile(
                title: Text(file.name),
                subtitle: Text('${formatFileSize(file.size)} - ${file.path}'),
                value: isSelected,
                onChanged: (value) =>
                    provider.setLargeFileSelected(file, value == true),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.confirm),
          ),
        ],
      );
    },
  );
}

void showDuplicateFilesDialog(
  BuildContext context,
  CDriveCleanerProvider provider,
) {
  final l10n = AppLocalizations.of(context)!;
  if (provider.scanResult?.duplicateFiles.isEmpty ?? true) {
    SysToast.show(context, l10n.noDuplicateFiles, type: SysToastType.error);
    return;
  }

  showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: Text(l10n.selectDuplicateFiles),
        content: SizedBox(
          width: 600,
          height: 400,
          child: ListView.builder(
            itemCount: provider.scanResult!.duplicateFiles.length,
            itemBuilder: (ctx, index) {
              final group = provider.scanResult!.duplicateFiles[index];
              final isSelected = provider.selectedDuplicateFiles.contains(group);
              return ExpansionTile(
                title: Text(
                  '${l10n.fileGroupTitle(index + 1)} '
                  '(${l10n.fileCount(group.files.length)}, '
                  '${formatFileSize(group.size)})',
                ),
                subtitle: Text('${l10n.hashValue}${group.hash}'),
                leading: Checkbox(
                  value: isSelected,
                  onChanged: (value) =>
                      provider.setDuplicateFileSelected(group, value == true),
                ),
                children: group.files
                    .map(
                      (file) => Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 4.0,
                        ),
                        child: Text('${file.name} - ${file.path}'),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.confirm),
          ),
        ],
      );
    },
  );
}
