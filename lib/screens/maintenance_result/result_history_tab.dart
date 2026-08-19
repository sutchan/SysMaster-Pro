// lib/screens/maintenance_result/result_history_tab.dart v1.6.7
import 'package:flutter/material.dart';
import '../../models/maintenance_result.dart';
import '../../widgets/sysmaster_widgets.dart';
import 'result_formatters.dart';

/// 历史记录 Tab：展示最近的维护结果列表，支持查看与删除。
class ResultHistoryTab extends StatelessWidget {
  final List<MaintenanceResult> historyResults;
  final ValueChanged<MaintenanceResult> onView;
  final ValueChanged<String> onDelete;

  const ResultHistoryTab({
    super.key,
    required this.historyResults,
    required this.onView,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (historyResults.isEmpty) {
      return const Center(
        key: Key('empty-maintenance-history'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无历史记录',
                style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      key: const Key('list-maintenance-history'),
      padding: const EdgeInsets.all(8),
      itemCount: historyResults.length,
      itemBuilder: (context, index) {
        final result = historyResults[index];
        return _HistoryTile(
          result: result,
          onView: () => onView(result),
          onDelete: () => onDelete(result.id),
        );
      },
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final MaintenanceResult result;
  final VoidCallback onView;
  final VoidCallback onDelete;

  const _HistoryTile({
    required this.result,
    required this.onView,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final score = result.performanceMetrics['performanceScore'];

    return SysCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: ResultFormatters.statusColor(result.status),
          child: Icon(
            ResultFormatters.historyAvatarIcon(result.status),
            color: Colors.white,
          ),
        ),
        title: Text(
          '维护结果 - ${ResultFormatters.formatDateTime(result.timestamp)}',
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '状态: ${ResultFormatters.statusName(result.status)}'
              ' | 任务数: ${result.taskResults.length}',
            ),
            if (result.performanceMetrics.isNotEmpty)
              Text('性能评分: ${score ?? 'N/A'}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          tooltip: '更多操作',
          onSelected: (value) {
            switch (value) {
              case 'view':
                onView();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'view', child: Text('查看详情')),
            PopupMenuItem(value: 'delete', child: Text('删除')),
          ],
        ),
        onTap: onView,
      ),
    );
  }
}
