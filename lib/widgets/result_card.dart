// 文件名: result_card.dart
// 版本: 1.0.6
// 更新日期: 2024-01-15
// 作者: Sut
// 描述: 维护结果卡片组件，用于显示系统维护任务的执行结果

import 'package:flutter/material.dart';

/// 维护结果卡片组件
///
/// 用于显示系统维护任务的执行结果，包括任务类型、状态、消息和时间等信息
class ResultCard extends StatelessWidget {
  /// 维护结果数据
  final Map<String, dynamic> result;
  
  /// 点击事件回调
  final VoidCallback? onTap;

  /// 构造函数
  ///
  /// [result] 是维护结果数据，包含任务类型、状态、消息和时间等信息
  /// [onTap] 是点击事件回调，用于查看详细信息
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

  /// 获取状态指示器
  ///
  /// [success] 表示任务是否成功执行
  /// 返回一个圆形指示器，成功为绿色，失败为红色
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

  /// 获取任务名称
  ///
  /// [type] 是任务类型
  /// 返回对应的任务名称字符串
  String _getTaskName(dynamic type) {
    final Map<String, String> taskNames = {
      'memoryCleanup': 'Memory Cleanup',
      'diskCleanup': 'Disk Cleanup',
      'systemOptimization': 'System Optimization',
      'fullMaintenance': 'Full Maintenance',
    };
    return taskNames[type?.toString() ?? ''] ?? 'Unknown Task';
  }

  /// 格式化日期
  ///
  /// [dateValue] 是日期值，可以是字符串或 DateTime 对象
  /// 返回格式化后的相对时间字符串，如 "3 days ago" 或 "Just now"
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

  /// 构建详情按钮
  ///
  /// 如果 [onTap] 不为空，返回一个 "View Details" 按钮，否则返回空组件
  Widget _buildDetailsButton() {
    if (onTap == null) {
      return const SizedBox.shrink();
    }
    return TextButton(
      onPressed: onTap,
      child: const Text('查看详情'),
    );
  }
}
