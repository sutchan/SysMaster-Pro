// lib/screens/log_viewer/log_clear_dialog.dart v1.8.47
// 清空日志的确认对话框（从 log_viewer_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 弹出清空日志的二次确认对话框，确认后回调 [onClear]。
void showClearLogDialog(BuildContext context, VoidCallback onClear) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('清理日志'),
      content: const Text('确定要清除所有日志吗？此操作不可恢复。'),
      actions: [
        SysButton(
          label: '取消',
          variant: SysButtonVariant.outline,
          size: SysButtonSize.md,
          onPressed: () => Navigator.pop(context),
        ),
        SysButton(
          label: '确定',
          variant: SysButtonVariant.destructive,
          size: SysButtonSize.md,
          onPressed: () {
            Navigator.pop(context);
            onClear();
          },
        ),
      ],
    ),
  );
}
