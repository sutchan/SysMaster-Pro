// 性能优化页面（瘦壳）：组装各业务区段组件。
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/widgets/performance/optimization_actions.dart';
import 'package:sysmaster_pro/widgets/performance/optimization_results.dart';
import 'package:sysmaster_pro/widgets/performance/optimization_status_card.dart';
import 'package:sysmaster_pro/widgets/performance/optimization_suggestions.dart';
import 'package:sysmaster_pro/widgets/performance/performance_charts.dart';
import 'package:sysmaster_pro/widgets/performance/performance_stats_grid.dart';

class PerformanceOptimizerScreen extends StatefulWidget {
  const PerformanceOptimizerScreen({super.key});

  @override
  State<PerformanceOptimizerScreen> createState() =>
      _PerformanceOptimizerScreenState();
}

class _PerformanceOptimizerScreenState
    extends State<PerformanceOptimizerScreen> {
  // 初始化性能优化Provider
  @override
  void initState() {
    super.initState();
    // 初始化性能优化服务
    final optimizerProvider = Provider.of<PerformanceOptimizerProvider>(
      context,
      listen: false,
    );
    optimizerProvider.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('screen-performance-optimizer'),
      appBar: AppBar(
        title: const Text('性能优化'),
        centerTitle: true,
        actions: [
          // 刷新按钮
          Consumer<PerformanceOptimizerProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () async {
                  await provider.updatePerformanceStatistics();
                },
                tooltip: '刷新性能数据',
              );
            },
          ),
        ],
      ),
      body: Consumer<PerformanceOptimizerProvider>(
        builder: (context, provider, child) {
          final state = provider.state;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 优化状态卡片
                OptimizationStatusCard(state: state),
                const SizedBox(height: 20),

                // 实时性能统计
                const Text(
                  '实时性能统计',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                PerformanceStatsGrid(state: state),
                const SizedBox(height: 20),

                // 性能图表
                const Text(
                  '性能监控图表',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                PerformanceCharts(state: state),
                const SizedBox(height: 20),

                // 优化操作按钮
                OptimizationActions(provider: provider),
                const SizedBox(height: 20),

                // 优化建议
                const Text(
                  '优化建议',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                OptimizationSuggestions(
                  state: state,
                  onExecute: provider.executeSuggestionAction,
                ),
                const SizedBox(height: 20),

                // 最近优化结果
                const Text(
                  '最近优化结果',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                OptimizationResults(state: state),
              ],
            ),
          );
        },
      ),
    );
  }
}