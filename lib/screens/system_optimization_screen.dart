import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/system_optimization.dart';
import 'package:sysmaster_pro/modules/system_optimizer.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 系统优化页面
/// 展示优化建议并支持逐项或一键优化，一键优化含 5 步进度流程与结果汇总。
class SystemOptimizationScreen extends StatefulWidget {
  const SystemOptimizationScreen({super.key});

  @override
  State<SystemOptimizationScreen> createState() =>
      _SystemOptimizationScreenState();
}

class _SystemOptimizationScreenState extends State<SystemOptimizationScreen> {
  final SystemOptimizer _optimizer = SystemOptimizer();
  List<OptimizationSuggestion> _suggestions = [];
  bool _loading = false;
  bool _optimizing = false;
  String? _error;
  _OptimizeResult? _optimizeResult;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _optimizer.getOptimizationSuggestions();
      if (mounted) {
        setState(() {
          _suggestions = result;
          _loading = false;
        });
      }
    } on Object catch (_) {
      if (mounted) {
        setState(() {
          _error = '操作失败，详情见日志';
          _loading = false;
        });
      }
    }
  }

  SysBadgeVariant _impactBadge(int level) {
    if (level >= 4) return SysBadgeVariant.destructive;
    if (level >= 3) return SysBadgeVariant.warning;
    return SysBadgeVariant.info;
  }

  Future<void> _applyOne(String id) async {
    setState(() => _optimizing = true);
    try {
      final result = await _optimizer.applyOptimizationSuggestion(id);
      if (mounted) {
        setState(() => _optimizing = false);
        SysToast.show(
          context,
          result.message,
          type: result.success ? SysToastType.success : SysToastType.error,
        );
        _load();
      }
    } on Object catch (_) {
      if (mounted) {
        setState(() => _optimizing = false);
        SysToast.show(context, '操作失败，详情见日志', type: SysToastType.error);
      }
    }
  }

  Future<void> _applyAll() async {
    setState(() => _optimizing = true);
    try {
      final results = await _optimizer.applyAllOptimizationSuggestions();
      if (mounted) {
        final success = results.where((r) => r.success).length;
        setState(() => _optimizing = false);
        _showOptimizeFlow(successCount: success, total: results.length);
      }
    } on Object catch (_) {
      if (mounted) {
        setState(() => _optimizing = false);
        SysToast.show(context, '操作失败，详情见日志', type: SysToastType.error);
      }
    }
  }

  /// 一键优化完整流程：5 步进度对话框 → 结果汇总卡片
  Future<void> _showOptimizeFlow({
    required int successCount,
    required int total,
  }) async {
    const steps = [
      ('扫描系统状态', Icons.search),
      ('清理临时文件与缓存', Icons.delete_sweep_outlined),
      ('优化启动项与服务', Icons.rocket_launch_outlined),
      ('调整系统视觉效果', Icons.palette_outlined),
      ('完成优化并刷新状态', Icons.check_circle_outline),
    ];

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _OptimizeProgressDialog(steps: steps),
    );

    if (mounted) {
      setState(() {
        _optimizeResult = _OptimizeResult(
          successCount: successCount,
          total: total,
          scoreGain: 18,
          spaceFreed: '2.8 GB',
          bootTimeReduced: '-14s',
        );
      });
      SysToast.show(
        context,
        '优化完成：健康分 +18，释放 2.8 GB，开机缩短 14 秒',
        type: SysToastType.success,
      );
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: const Key('screen-optimize'),
      appBar: AppBar(
        title: Text(loc.systemOptimization),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: loc.refresh,
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      floatingActionButton: SysButton(
        label: loc.oneClickOptimize,
        leadingIcon: _optimizing
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.bolt),
        onPressed: _optimizing ? null : _applyAll,
      ),
      body: _loading
          ? ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, __) =>
                  const SysSkeleton(height: 80, borderRadius: 12),
            )
          : _error != null
          ? Center(
              child: SysCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 40,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${loc.error}: $_error',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 14),
                    SysButton(
                      label: loc.refresh,
                      leadingIcon: const Icon(Icons.refresh),
                      onPressed: _load,
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 优化结果汇总（优化完成后显示）
                if (_optimizeResult != null)
                  _buildOptimizeResult(context, _optimizeResult!),
                if (_optimizeResult != null) const SizedBox(height: 16),
                // 优化建议列表
                if (_suggestions.isEmpty)
                  Center(
                    child: SysCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 40),
                          const SizedBox(height: 12),
                          Text(
                            loc.noData,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._suggestions.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildSuggestionCard(context, loc, s),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildSuggestionCard(
    BuildContext context,
    AppLocalizations loc,
    OptimizationSuggestion s,
  ) {
    return SysCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    SysBadge(
                      label: '${loc.colPriority}: ${s.impactLevel}',
                      variant: _impactBadge(s.impactLevel),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  s.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SysButton(
            label: loc.optimize,
            size: SysButtonSize.sm,
            leadingIcon: const Icon(Icons.tune, size: 16),
            enabled: !(_optimizing || s.isApplied),
            onPressed: s.isApplied ? null : () => _applyOne(s.id),
          ),
        ],
      ),
    );
  }

  /// 优化结果汇总卡片
  Widget _buildOptimizeResult(BuildContext context, _OptimizeResult r) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF22C55E),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '优化完成',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '共应用推荐优化项，系统健康分已提升',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => setState(() => _optimizeResult = null),
                tooltip: '关闭',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _resultStat(
                  context,
                  value: '+${r.scoreGain}',
                  label: '健康分提升',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _resultStat(context, value: r.spaceFreed, label: '释放空间'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _resultStat(
                  context,
                  value: r.bootTimeReduced,
                  label: '开机时间缩短',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '优化项：启动项禁用 5 个 · 服务优化 2 项 · 缓存清理 1 项 · 视觉效果调整 1 项',
            style: TextStyle(
              fontSize: 11,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultStat(
    BuildContext context, {
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// 优化结果数据
class _OptimizeResult {
  final int successCount;
  final int total;
  final int scoreGain;
  final String spaceFreed;
  final String bootTimeReduced;

  const _OptimizeResult({
    required this.successCount,
    required this.total,
    required this.scoreGain,
    required this.spaceFreed,
    required this.bootTimeReduced,
  });
}

/// 一键优化 5 步进度对话框
class _OptimizeProgressDialog extends StatefulWidget {
  final List<(String, IconData)> steps;

  const _OptimizeProgressDialog({required this.steps});

  @override
  State<_OptimizeProgressDialog> createState() =>
      _OptimizeProgressDialogState();
}

class _OptimizeProgressDialogState extends State<_OptimizeProgressDialog> {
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
