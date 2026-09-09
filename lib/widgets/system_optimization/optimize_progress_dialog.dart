// 一键优化 5 步进度对话框。
import 'package:flutter/material.dart';

/// 一键优化进度对话框：逐步骤显示当前阶段与整体进度。
class OptimizeProgressDialog extends StatefulWidget {
  /// 步骤列表：标签与图标。
  final List<(String, IconData)> steps;

  const OptimizeProgressDialog({super.key, required this.steps});

  @override
  State<OptimizeProgressDialog> createState() => _OptimizeProgressDialogState();
}

class _OptimizeProgressDialogState extends State<OptimizeProgressDialog> {
  int _currentStep = 0;
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _runSteps();
  }

  Future<void> _runSteps() async {
    for (var i = 0; i < widget.steps.length; i++) {
      if (!mounted) return;
      setState(() {
        _currentStep = i;
        _progress = (i + 0.5) / widget.steps.length;
      });
      await Future<void>.delayed(
        Duration(milliseconds: 600 + (i % 2) * 200),
      );
    }
    if (!mounted) return;
    setState(() {
      _currentStep = widget.steps.length;
      _progress = 1.0;
    });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _currentStep >= widget.steps.length
                  ? '优化完成'
                  : '正在优化系统…（${_currentStep + 1}/${widget.steps.length}）',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '请稍候，正在应用推荐优化项',
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            ...List.generate(widget.steps.length, (i) {
              final (label, icon) = widget.steps[i];
              final isDone = i < _currentStep;
              final isActive = i == _currentStep;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isDone
                            ? const Color(0xFF22C55E).withValues(alpha: 0.15)
                            : isActive
                            ? theme.colorScheme.primary.withValues(alpha: 0.15)
                            : theme.colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isDone ? Icons.check : icon,
                        size: 12,
                        color: isDone
                            ? const Color(0xFF22C55E)
                            : isActive
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isDone
                            ? const Color(0xFF22C55E)
                            : isActive
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _progress,
                minHeight: 6,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}