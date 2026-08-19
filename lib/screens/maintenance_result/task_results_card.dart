// lib/screens/maintenance_result/task_results_card.dart v1.7.0
import 'package:flutter/material.dart';
import '../../models/maintenance_result.dart';
import '../../widgets/sysmaster_widgets.dart';
import 'result_formatters.dart';

/// 任务执行详情卡片：逐条展示每个子任务的状态、时长、错误与结果数据。
class TaskResultsCard extends StatelessWidget {
  final List<TaskResult> taskResults;

  const TaskResultsCard({super.key, required this.taskResults});

  @override
  Widget build(BuildContext context) {
    return SysCard(
      key: const Key('card-task-results'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.list_alt, color: Colors.blue),
              SizedBox(width: 12),
              Text('任务执行详情',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ...taskResults.map((r) => _TaskResultTile(taskResult: r)),
        ],
      ),
    );
  }
}

class _TaskResultTile extends StatelessWidget {
  final TaskResult taskResult;

  const _TaskResultTile({required this.taskResult});

  @override
  Widget build(BuildContext context) {
    final color = ResultFormatters.taskStatusColor(taskResult.status);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SysCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ResultFormatters.taskStatusIcon(taskResult.status),
                    color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    taskResult.taskName,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Semantics(
                  identifier: 'task_result_status_badge',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      ResultFormatters.taskStatusName(taskResult.status),
                      style: TextStyle(color: color, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.timer, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '执行时长: '
                  '${ResultFormatters.formatDuration(taskResult.duration)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            if (taskResult.errorMessage.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error, size: 14, color: Colors.red),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      taskResult.errorMessage,
                      style: const TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ),
                ],
              ),
            ],
            if (taskResult.resultData.isNotEmpty) ...[
              const SizedBox(height: 8),
              _ResultDetails(resultData: taskResult.resultData),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultDetails extends StatelessWidget {
  final Map<String, dynamic> resultData;

  const _ResultDetails({required this.resultData});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: resultData.entries
          .map(
            (entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: Text(
                      '${entry.key}:',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${entry.value}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
