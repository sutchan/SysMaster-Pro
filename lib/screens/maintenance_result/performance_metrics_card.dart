// lib/screens/maintenance_result/performance_metrics_card.dart v1.7.0
import 'package:flutter/material.dart';
import '../../widgets/sysmaster_widgets.dart';

/// 性能指标对比卡片：以键值对列表展示本次维护前后的性能指标对比。
///
/// 从 `task_results_card.dart` 中独立拆分，保持单一职责。
/// 对应 openspec `maintenance-tasks` 规范的性能指标展示。
class PerformanceMetricsCard extends StatelessWidget {
  final Map<String, dynamic> performanceMetrics;

  const PerformanceMetricsCard({super.key, required this.performanceMetrics});

  @override
  Widget build(BuildContext context) {
    return SysCard(
      key: const Key('card-performance-metrics'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics, color: Colors.blue),
              SizedBox(width: 12),
              Text('性能指标对比',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ...performanceMetrics.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      entry.key,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(flex: 2, child: Text('${entry.value}')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
