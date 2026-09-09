// 优化状态卡片：展示当前优化进度与完成状态。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 优化状态卡片组件。
class OptimizationStatusCard extends StatelessWidget {
  /// 性能优化状态数据。
  final PerformanceOptimizerState state;

  const OptimizationStatusCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ExtraTokens>()!;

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
                  '优化状态',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (state.isOptimizing) ...[
                  const CircularProgressIndicator(strokeWidth: 2),
                ] else if (state.optimizationComplete) ...[
                  Icon(Icons.check_circle, color: tokens.success),
                ] else ...[
                  Icon(Icons.info_outline, color: tokens.info),
                ],
              ],
            ),
            const SizedBox(height: 10),
            SysProgress(value: state.optimizationProgress),
            const SizedBox(height: 10),
            Text(
              state.isOptimizing
                  ? '正在优化: ${state.currentOptimizationStep}'
                  : state.optimizationComplete
                  ? '优化完成'
                  : '准备就绪',
              style: TextStyle(
                color: state.isOptimizing
                    ? tokens.info
                    : state.optimizationComplete
                    ? tokens.success
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}