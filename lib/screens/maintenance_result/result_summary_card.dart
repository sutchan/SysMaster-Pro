// lib/screens/maintenance_result/result_summary_card.dart v1.6.7
import 'package:flutter/material.dart';
import '../../models/maintenance_result.dart';
import '../../widgets/sysmaster_widgets.dart';
import 'result_formatters.dart';

/// 结果摘要卡片：状态徽章 + 执行时间 + 任务计数汇总。
class ResultSummaryCard extends StatelessWidget {
  final MaintenanceResult result;

  const ResultSummaryCard({super.key, required this.result});

  static int _countBy(List<TaskResult> list, TaskStatus status) =>
      list.where((t) => t.status == status).length;

  @override
  Widget build(BuildContext context) {
    final statusColor = ResultFormatters.statusColor(result.status);
    final taskResults = result.taskResults;

    return SysCard(
      key: const Key('card-result-summary'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assignment_turned_in, color: statusColor, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '维护结果摘要',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '执行时间: '
                      '${ResultFormatters.formatDateTime(result.timestamp)}',
                    ),
                  ],
                ),
              ),
              Semantics(
                identifier: 'result_status_badge',
                child: Container(
                  key: const Key('badge-result-status'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    ResultFormatters.statusName(result.status),
                    style: TextStyle(
                        color: statusColor, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            key: const Key('row-result-counters'),
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SummaryItem(
                icon: Icons.task_alt,
                label: '总任务',
                value: '${taskResults.length}',
              ),
              _SummaryItem(
                icon: Icons.check_circle,
                label: '成功',
                value: '${_countBy(taskResults, TaskStatus.success)}',
              ),
              _SummaryItem(
                icon: Icons.warning,
                label: '警告',
                value: '${_countBy(taskResults, TaskStatus.warning)}',
              ),
              _SummaryItem(
                icon: Icons.error,
                label: '失败',
                value: '${_countBy(taskResults, TaskStatus.failed)}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 4),
        Text(value,
            style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
