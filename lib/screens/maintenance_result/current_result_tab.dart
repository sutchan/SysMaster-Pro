// lib/screens/maintenance_result/current_result_tab.dart v1.7.0
import 'package:flutter/material.dart';
import '../../models/maintenance_result.dart';
import '../../widgets/sysmaster_widgets.dart';
import 'performance_metrics_card.dart';
import 'result_summary_card.dart';
import 'task_results_card.dart';

/// 「当前结果」Tab 的内容：结果摘要、任务执行详情、性能指标对比与优化建议。
///
/// 从 `maintenance_result_screen.dart` 抽离，专注渲染单个 [MaintenanceResult]。
/// 对应 openspec `maintenance-tasks` 规范的 `RunResultSummary` /
/// `OptimizationSuggestionList` 展示。
class CurrentResultTab extends StatelessWidget {
  final MaintenanceResult result;
  final List<String> optimizationSuggestions;

  const CurrentResultTab({
    super.key,
    required this.result,
    required this.optimizationSuggestions,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const Key('scroll-current-result'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResultSummaryCard(result: result),
          const SizedBox(height: 16),
          TaskResultsCard(taskResults: result.taskResults),
          if (result.performanceMetrics.isNotEmpty) ...[
            const SizedBox(height: 16),
            PerformanceMetricsCard(
              performanceMetrics: result.performanceMetrics,
            ),
          ],
          if (optimizationSuggestions.isNotEmpty) ...[
            const SizedBox(height: 16),
            OptimizationSuggestionsCard(suggestions: optimizationSuggestions),
          ],
        ],
      ),
    );
  }
}

/// 优化建议列表卡片，对应 spec 的 `OptimizationSuggestionList` 组件契约。
class OptimizationSuggestionsCard extends StatelessWidget {
  final List<String> suggestions;

  const OptimizationSuggestionsCard({super.key, required this.suggestions});

  @override
  Widget build(BuildContext context) {
    return SysCard(
      key: const Key('card-optimization-suggestions'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Colors.orange),
              SizedBox(width: 12),
              Text('优化建议',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ...suggestions.map(
            (s) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      s,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
