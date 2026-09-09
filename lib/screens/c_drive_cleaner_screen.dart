import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/providers/c_drive_cleaner_provider.dart';
import 'package:sysmaster_pro/widgets/c_drive_cleaner/cleanup_options_card.dart';
import 'package:sysmaster_pro/widgets/c_drive_cleaner/cleanup_results_card.dart';
import 'package:sysmaster_pro/widgets/c_drive_cleaner/cleanup_section_card.dart';
import 'package:sysmaster_pro/widgets/c_drive_cleaner/scan_results_card.dart';
import 'package:sysmaster_pro/widgets/c_drive_cleaner/scan_section_card.dart';
import 'package:sysmaster_pro/widgets/c_drive_cleaner/select_files_dialog.dart';
import 'package:sysmaster_pro/widgets/c_drive_cleaner/usage_card.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

// C 盘清理界面（瘦壳）：仅负责消费 CDriveCleanerProvider 并组装展示组件，
// 全部状态与动作逻辑下沉至 provider，纯展示组件下沉至 lib/widgets/c_drive_cleaner/。
class CDriveCleanerScreen extends StatefulWidget {
  const CDriveCleanerScreen({super.key});

  @override
  State<CDriveCleanerScreen> createState() => _CDriveCleanerScreenState();
}

class _CDriveCleanerScreenState extends State<CDriveCleanerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<CDriveCleanerProvider>(
        context,
        listen: false,
      );
      unawaited(provider.initialize());
      unawaited(provider.refreshUsage());
    });
  }

  Future<void> _onScan(CDriveCleanerProvider provider) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await provider.startScan();
    if (!ok && mounted) {
      SysToast.show(
        context,
        l10n.scanCDriveFailed('详情见日志'),
        type: SysToastType.error,
      );
    }
  }

  Future<void> _onCleanup(CDriveCleanerProvider provider) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await provider.startCleanup();
    if (!mounted) return;
    if (ok) {
      SysToast.show(
        context,
        l10n.cleanupComplete(provider.cleanupResult?.freedSpaceString ?? ''),
        type: SysToastType.success,
      );
    } else {
      SysToast.show(
        context,
        l10n.cleanupFailed('详情见日志'),
        type: SysToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<CDriveCleanerProvider>(context);

    return Scaffold(
      key: const Key('screen-c-drive-cleaner'),
      appBar: AppBar(
        title: Text(l10n.cDriveCleaner),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CDriveUsageCard(usage: provider.cDriveUsage),
              const SizedBox(height: 20),
              ScanSectionCard(
                isScanning: provider.isScanning,
                scanProgress: provider.scanProgress,
                onScan: () => _onScan(provider),
              ),
              const SizedBox(height: 20),
              if (provider.scanResult != null) ...[
                ScanResultsCard(result: provider.scanResult!),
                const SizedBox(height: 20),
                CleanupOptionsCard(
                  provider: provider,
                  onSelectLarge: () => showLargeFilesDialog(context, provider),
                  onSelectDuplicate: () =>
                      showDuplicateFilesDialog(context, provider),
                ),
                const SizedBox(height: 20),
                CleanupSectionCard(
                  isCleaning: provider.isCleaning,
                  cleanProgress: provider.cleanProgress,
                  onCleanup: () => _onCleanup(provider),
                ),
                const SizedBox(height: 20),
              ],
              if (provider.cleanupResult != null)
                CleanupResultsCard(result: provider.cleanupResult!),
            ],
          ),
        ),
      ),
    );
  }
}
