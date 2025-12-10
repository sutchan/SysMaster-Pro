/// 文件名: progress_dialog.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-03

/// 作者: Sut

/// 描述: Progress dialog widget for displaying progress information to users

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

    final double displayProgress =

        progress < 0 ? 0.0 : (progress > 1 ? 1.0 : progress);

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
