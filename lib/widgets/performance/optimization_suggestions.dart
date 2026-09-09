// 优化建议列表：按优先级展示建议并支持执行操作。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 优化建议列表组件。
class OptimizationSuggestions extends StatelessWidget {
  /// 性能优化状态数据。
  final PerformanceOptimizerState state;

  /// 执行建议操作回调。
  final ValueChanged<String> onExecute;

  const OptimizationSuggestions({
    super.key,
    required this.state,
    required this.onExecute,
  });

  @override
  Widget build(BuildContext context) {
    if (state.optimizationSuggestions.isEmpty) {
      return const Center(child: SysCard(child: Text('无优化建议')));
    }

    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: state.optimizationSuggestions.map((suggestion) {
            return Column(
              children: [
                ListTile(
                  leading: Icon(
                    getPriorityIcon(suggestion.priority),
                    color: getPriorityColor(context, suggestion.priority),
                  ),
                  title: Text(
                    suggestion.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(suggestion.description),
                  trailing: SysButton(
                    onPressed: () => onExecute(suggestion.action),
                    label: '执行',
                  ),
                ),
                const Divider(height: 1),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

// 获取优先级图标
IconData getPriorityIcon(int priority) {
  switch (priority) {
    case 1:
      return Icons.error_outline;
    case 2:
      return Icons.warning_outlined;
    case 3:
      return Icons.info_outline;
    default:
      return Icons.info_outline;
  }
}

// 获取优先级颜色
Color getPriorityColor(BuildContext context, int priority) {
  switch (priority) {
    case 1:
      return Colors.red;
    case 2:
      return Theme.of(context).extension<ExtraTokens>()!.warning;
    case 3:
      return Theme.of(context).extension<ExtraTokens>()!.info;
    default:
      return Colors.grey;
  }
}