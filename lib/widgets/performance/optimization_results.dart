// 最近优化结果：展示上次系统优化的详细结果。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 最近优化结果组件。
class OptimizationResults extends StatelessWidget {
  /// 性能优化状态数据。
  final PerformanceOptimizerState state;

  const OptimizationResults({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.lastSystemOptimizationResult == null) {
      return const Center(child: SysCard(child: Text('无优化结果')));
    }

    final result = state.lastSystemOptimizationResult!;

    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '上次系统优化',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  result.timestamp.toString().substring(0, 19),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('状态: ${result.success ? '成功' : '失败'}'),
            ...[
              Text(
                '释放内存: ${(result.memoryCleanupResult.freedMemory / 1024 / 1024).toStringAsFixed(1)} MB',
              ),
            ],
            Text('优化启动项: ${result.startupItemsOptimized} 个'),
            Text('优化视觉效果: ${result.visualEffectsOptimized ? '是' : '否'}'),
            Text('优化电源设置: ${result.powerSettingsOptimized ? '是' : '否'}'),
          ],
        ),
      ),
    );
  }
}