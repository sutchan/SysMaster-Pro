// lib/screens/cleanup_history/cleanup_history_card.dart v1.7.1
// 清理历史条目卡片组件（从 cleanup_history_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/screens/cleanup_history/cleanup_history_utils.dart';

/// 单条清理历史的卡片展示。
class CleanupHistoryCard extends StatelessWidget {
  final CleanupHistory history;
  final bool isDark;

  const CleanupHistoryCard({
    super.key,
    required this.history,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SysCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Semantics(
                    identifier: 'history_type_icon',
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cleanupTypeColor(history.type).withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        cleanupTypeIcon(history.type),
                        color: cleanupTypeColor(history.type),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cleanupTitle(history.type),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          cleanupDescription(history.type, history.level),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(history.success ? '成功' : '失败'),
                    backgroundColor: history.success
                        ? Colors.green[100]
                        : Colors.red[100],
                    labelStyle: TextStyle(
                      color: history.success
                          ? Colors.green[700]
                          : Colors.red[700],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: Colors.grey[200]),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatDuration(history.duration),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  if (history.freedSpace > 0) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 14,
                          color: Colors.green[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '释放 ${formatBytes(history.freedSpace)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatTimestamp(history.timestamp),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
