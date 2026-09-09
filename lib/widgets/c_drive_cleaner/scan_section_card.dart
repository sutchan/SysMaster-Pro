// 扫描启动卡片：展示扫描说明与进度。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 扫描 C 盘入口与进度展示卡片。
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
                  Text('${l10n.scanning}${(scanProgress * 100).toStringAsFixed(0)}%'),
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