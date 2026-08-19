// lib/screens/maintenance_result/confirm_delete_dialog.dart v1.7.0
import 'package:flutter/material.dart';

/// 弹出通用二次确认对话框，返回 `true` 表示用户确认。
///
/// 从 `maintenance_result_screen.dart` 抽离，供删除结果等危险操作复用。
/// 对应 openspec `maintenance-tasks` 规范「删除走二次确认」要求。
Future<bool?> showConfirmDialog(
  BuildContext context,
  String title,
  String content, {
  Key dialogKey = const Key('dialog-confirm-delete-result'),
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: dialogKey,
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('确定'),
        ),
      ],
    ),
  );
}
