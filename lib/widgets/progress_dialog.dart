import 'package:flutter/material.dart';

/// 杩涘害瀵硅瘽妗嗙粍浠?class ProgressDialog extends StatelessWidget {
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
    // 纭繚杩涘害鍊煎湪0鍒?涔嬮棿骞朵笖鏄痙ouble绫诲瀷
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