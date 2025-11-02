import 'package:flutter/material.dart';
import '../modules/system_maintenance_scheduler.dart';

/// 维护结果卡片组件
class ResultCard extends StatelessWidget {
  final MaintenanceResult result;
  final void Function()? onTap;

  const ResultCard({super.key, required this.result, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 状态图标
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: result.success ? Colors.green.shade100 : Colors.red.shade100,
                ),
                child: Icon(
                  result.success ? Icons.check : Icons.error,
                  size: 20,
                  color: result.success ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              // 结果信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.success ? '维护成功' : '维护失败',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // 显示结果详情
                    _buildResultDetails(),
                    if (!result.success && result.errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '错误: ${result.errorMessage}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // 时间戳（这里假设可以从结果中获取，或者使用当前时间作为示例）
              Text(
                _formatTime(DateTime.now()), // 实际应用中应该从结果中获取时间
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 构建结果详情
  Widget _buildResultDetails() {
    final details = <String>[];
    
    // 添加释放空间信息
    if (result.totalFreedSpaceMB > 0) {
      details.add('释放空间: ${result.totalFreedSpaceMB} MB');
    }
    
    // 添加清理文件数信息
    if (result.totalCleanedFiles > 0) {
      details.add('清理文件: ${result.totalCleanedFiles} 个');
    }
    
    // 添加各任务结果信息
    result.results.forEach((key, value) {
      if (value is Map && value.containsKey('success') && value['success'] == true) {
        details.add('${_getTaskName(key)}: 完成');
      }
    });
    
    // 如果没有详细信息，显示默认消息
    if (details.isEmpty) {
      return Text(
        result.success ? '维护任务已完成' : '维护任务未完成',
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 14,
        ),
      );
    }
    
    // 显示详细信息列表
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: details.map((detail) {
        return Text(
          detail,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        );
      }).toList(),
    );
  }

  /// 获取任务名称
  String _getTaskName(String key) {
    switch (key) {
      case 'memoryCleanup':
        return '内存清理';
      case 'systemOptimization':
        return '系统优化';
      case 'diskCleanup':
        return '磁盘清理';
      case 'performanceMonitor':
        return '性能监控';
      default:
        return key;
    }
  }

  /// 格式化时间
  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    
    if (difference.inMinutes < 1) {
      return '刚刚';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} 分钟前';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} 小时前';
    } else {
      return '${difference.inDays} 天前';
    }
  }
}
