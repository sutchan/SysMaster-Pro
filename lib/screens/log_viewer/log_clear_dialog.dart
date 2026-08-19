// lib/screens/log_viewer/log_clear_dialog.dart v1.7.1
// 清空日志的确认对话框（从 log_viewer_screen.dart 抽离）。
import 'package:flutter/material.dart';

/// 弹出清空日志的二次确认对话框，确认后回调 [onClear]。
void showClearLogDialog(BuildContext context, VoidCallback onClear) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('清理日志'),
      content: const Text('确定要清除所有日志吗？此操作不可恢复。'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            onClear();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('确定'),
        ),
      ],
    ),
  );
}
