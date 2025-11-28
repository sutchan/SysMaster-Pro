// 锟侥硷拷锟斤拷: progress_dialog.dart
// 锟芥本: 1.0.6
// 锟斤拷锟斤拷锟斤拷锟斤拷: 2024-01-15
// 锟斤拷锟斤拷: Sut
// 锟斤拷锟斤拷: 锟斤拷锟饺对伙拷锟斤拷锟斤拷锟斤拷锟斤拷锟斤拷锟斤拷锟绞撅拷锟斤拷锟斤拷锟斤拷群锟阶刺?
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
    required this.actions,
    this.showProgressBar = true,
  });

  @override
  Widget build(BuildContext context) {
    // Ensure progress value is between 0 and 1 and is a double type
    final double displayProgress = (progress < 0 ? 0.0 : (progress > 1 ? 1.0 : progress)).toDouble();
    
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
