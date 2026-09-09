// 大文件/重复文件选择对话框。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/providers/c_drive_cleaner_provider.dart';
import 'package:sysmaster_pro/utils/file_size_format.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 大文件选择对话框（供清理时筛选）。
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

/// 重复文件选择对话框（按分组勾选）。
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