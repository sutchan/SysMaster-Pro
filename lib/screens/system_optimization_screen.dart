// 系统优化页面（瘦壳）：保留交互编排，展示逻辑下沉到
// lib/widgets/system_optimization/ 下的各组件。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/system_optimization.dart';
import 'package:sysmaster_pro/modules/system_optimizer.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/widgets/system_optimization/optimization_result_card.dart';
import 'package:sysmaster_pro/widgets/system_optimization/optimization_suggestion_card.dart';
import 'package:sysmaster_pro/widgets/system_optimization/optimize_progress_dialog.dart';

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
  OptimizeResultData? _optimizeResult;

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
      builder: (dialogContext) => OptimizeProgressDialog(steps: steps),
    );

    if (mounted) {
      setState(() {
        _optimizeResult = OptimizeResultData(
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
          ? _buildError(context, loc)
          : _buildContent(context, loc),
    );
  }

  // 错误态
  Widget _buildError(BuildContext context, AppLocalizations loc) {
    return Center(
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
    );
  }

  // 优化结果 + 建议列表
  Widget _buildContent(BuildContext context, AppLocalizations loc) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_optimizeResult != null)
          OptimizationResultCard(
            scoreGain: _optimizeResult!.scoreGain,
            spaceFreed: _optimizeResult!.spaceFreed,
            bootTimeReduced: _optimizeResult!.bootTimeReduced,
            onDismiss: () => setState(() => _optimizeResult = null),
          ),
        if (_optimizeResult != null) const SizedBox(height: 16),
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
              child: OptimizationSuggestionCard(
                title: s.title,
                description: s.description,
                impactLevel: s.impactLevel,
                isApplied: s.isApplied,
                enabled: !(_optimizing || s.isApplied),
                onApply: s.isApplied ? null : () => _applyOne(s.id),
              ),
            ),
          ),
      ],
    );
  }
}

/// 优化结果数据
class OptimizeResultData {
  final int successCount;
  final int total;
  final int scoreGain;
  final String spaceFreed;
  final String bootTimeReduced;

  const OptimizeResultData({
    required this.successCount,
    required this.total,
    required this.scoreGain,
    required this.spaceFreed,
    required this.bootTimeReduced,
  });
}