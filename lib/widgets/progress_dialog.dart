// 文件名: progress_dialog.dart
// 版本: 1.0.6
// 更新日期: 2024-01-15
// 作者: Sut
// 描述: 进度对话框组件，用于显示操作进度和状态信息
import 'package:flutter/material.dart';

/// Progress dialog widget
class ProgressDialog extends StatelessWidget {
  final String title;
  final String message;
  final double progress;
  final List<Widget> actions;
  final bool showProgressBar;

  const ProgressDialog({
    super.key,
    required this.title,
    required this.message,
    required this.progress,
    this.actions = const [],
    this.showProgressBar = true,
  });

  @override
  Widget build(BuildContext context) {
    // Ensure progress value is between 0 and 1
    final double displayProgress = progress < 0 ? 0.0 : (progress > 1 ? 1.0 : progress);
    
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message),
          if (showProgressBar) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: LinearProgressIndicator(
                value: displayProgress,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(displayProgress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.right,
            ),
          ],
        ],
      ),
      actions: actions,
    );
  }
}

