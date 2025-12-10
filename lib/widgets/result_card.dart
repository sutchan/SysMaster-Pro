/// 文件名: result_card.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-03

/// 作者: Sut

/// 描述: Result card widget for displaying task results

import 'package:flutter/material.dart';

/// Result card widget for displaying task results

class ResultCard extends StatelessWidget {

  /// Task result data

  final Map<String, dynamic> result;

  /// On tap callback

  final VoidCallback? onTap;

  /// Creates a result card widget

  /// [result]: Task result data

  /// [onTap]: Callback when details button is tapped

  const ResultCard({

    super.key,

    required this.result,

    this.onTap,

  });

  @override

  Widget build(BuildContext context) {

    return Card(

      elevation: 3,

      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Row(

              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [

                Text(

                  _getTaskName(result['taskType']),

                  style: const TextStyle(

                      fontSize: 18, fontWeight: FontWeight.bold),

                ),

                _getStatusIndicator(result['success'] ?? false),

              ],

            ),

            const SizedBox(height: 8),

            Text(

              (result['message'] ?? '').toString(),

              style: TextStyle(color: Colors.grey[700]),

            ),

            const SizedBox(height: 8),

            Row(

              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [

                Text(

                  _formatDate(result['timestamp']),

                  style: TextStyle(color: Colors.grey[500], fontSize: 12),

                ),

                _buildDetailsButton(),

              ],

            ),

          ],

        ),

      ),

    );

  }

  ///

  ///

  /// [success]

  ///

  Widget _getStatusIndicator(bool success) {

    return Container(

      width: 12,

      height: 12,

      decoration: BoxDecoration(

        shape: BoxShape.circle,

        color: success ? Colors.green : Colors.red,

      ),

    );

  }

  ///

  ///

  /// [type] ?  ///

  String _getTaskName(dynamic type) {

    final Map<String, String> taskNames = {

      'memoryCleanup': 'Memory Cleanup',

      'diskCleanup': 'Disk Cleanup',

      'systemOptimization': 'System Optimization',

      'fullMaintenance': 'Full Maintenance',

    };

    return taskNames[type?.toString() ?? ''] ?? 'Unknown Task';

  }

  /// ?  ///

  /// [dateValue] ?DateTime

  ///  "3 days ago" ?"Just now"

  String _formatDate(dynamic dateValue) {

    DateTime formattedDate;

    if (dateValue is String && dateValue.isNotEmpty) {

      try {

        formattedDate = DateTime.parse(dateValue);

      } catch (_) {

        return 'Unknown Time';

      }

    } else if (dateValue is DateTime) {

      formattedDate = dateValue;

    } else {

      return 'Unknown Time';

    }

    final now = DateTime.now();

    final diff = now.difference(formattedDate);

    if (diff.inDays > 0) {

      return '${diff.inDays} days ago';

    } else if (diff.inHours > 0) {

      return '${diff.inHours} hours ago';

    } else if (diff.inMinutes > 0) {

      return '${diff.inMinutes} minutes ago';

    } else {

      return 'Just now';

    }

  }

  ///

  ///

  ///  [onTap] ?""

  Widget _buildDetailsButton() {

    if (onTap == null) {

      return const SizedBox.shrink();

    }

    return TextButton(

      onPressed: onTap,

      child: const Text(''),

    );

  }

}
