// 优化操作按钮区：系统优化、内存清理与重置状态。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 优化操作按钮组件。
class OptimizationActions extends StatelessWidget {
  /// 性能优化状态管理 Provider。
  final PerformanceOptimizerProvider provider;

  const OptimizationActions({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SysButton(
              onPressed: provider.state.isOptimizing
                  ? null
                  : () => provider.optimizeSystem(),
              leadingIcon: const Icon(Icons.build),
              label: '全面系统优化',
            ),
            const SizedBox(height: 12),
            SysButton(
              onPressed: provider.state.isOptimizing
                  ? null
                  : () => provider.cleanupMemory(),
              leadingIcon: const Icon(Icons.cleaning_services),
              label: '内存清理',
              variant: SysButtonVariant.secondary,
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => provider.resetOptimizationState(),
              icon: const Icon(Icons.refresh),
              label: const Text('重置状态'),
            ),
          ],
        ),
      ),
    );
  }
}