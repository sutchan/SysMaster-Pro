import 'package:flutter/material.dart';

/// 缁存姢缁撴灉鍗＄墖缁勪欢
class ResultCard extends StatelessWidget {
  final Map<String, dynamic> result;
  final VoidCallback? onTap;

  const ResultCard({super.key, required this.result, this.onTap});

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
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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

  String _getTaskName(dynamic type) {
    final Map<String, String> taskNames = {
      'memoryCleanup': '鍐呭瓨娓呯悊',
      'diskCleanup': '纾佺洏娓呯悊',
      'systemOptimization': '绯荤粺浼樺寲',
      'fullMaintenance': '鍏ㄩ潰缁存姢',
    };
    return taskNames[type?.toString() ?? ''] ?? '鏈煡浠诲姟';
  }

  String _formatDate(dynamic dateValue) {
    DateTime date;
    if (dateValue is String && dateValue.isNotEmpty) {
      try {
        date = DateTime.parse(dateValue);
      } catch (_) {
        return '鏈煡鏃堕棿';
      }
    } else if (dateValue is DateTime) {
      date = dateValue;
    } else {
      return '鏈煡鏃堕棿';
    }

    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays > 0) {
      return '${diff.inDays}澶╁墠';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}灏忔椂鍓?;
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}鍒嗛挓鍓?;
    } else {
      return '鍒氬垰';
    }
  }

  Widget _buildDetailsButton() {
    if (onTap == null) {
      return const SizedBox.shrink();
    }
    return TextButton(
      onPressed: onTap,
      child: const Text('鏌ョ湅璇︽儏'),
    );
  }
}
