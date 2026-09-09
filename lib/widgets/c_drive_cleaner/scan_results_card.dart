// 扫描结果卡片：汇总各类冗余文件的统计与明细。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/utils/file_size_format.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/widgets/c_drive_cleaner/stat_card.dart';

/// 扫描结果展示卡片。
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

/// 文件分类单行（名称 + 大小 + 数量）。
class FileCategoryRow extends StatelessWidget {
  const FileCategoryRow(this.name, this.size, this.count, {super.key});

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