// lib/screens/system_optimization_screen.dart v1.8.50 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/system_optimization.dart';
import 'package:sysmaster_pro/modules/system_optimizer.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 系统优化页面
/// 展示优化建议并支持逐项或一键优化（对齐 shadcn/ui 组件库）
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
    } on Exception catch (_) {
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
        SysToast.show(context, result.message,
            type: result.success ? SysToastType.success : SysToastType.error,);
        _load();
      }
    } on Exception catch (_) {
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
        SysToast.show(context, '${AppLocalizations.of(context)!.success}: $success',
            type: SysToastType.success,);
        _load();
      }
    } on Exception catch (_) {
      if (mounted) {
        setState(() => _optimizing = false);
        SysToast.show(context, '操作失败，详情见日志', type: SysToastType.error);
      }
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
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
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
                        Icon(Icons.error_outline,
                            size: 40,
                            color: Theme.of(context).colorScheme.error,)
                        const SizedBox(height: 12),
                        Text('${loc.error}: $_error',
                            style: const TextStyle(fontSize: 14),)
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
              : _suggestions.isEmpty
                  ? Center(
                      child: SysCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline, size: 40),
                            const SizedBox(height: 12),
                            Text(loc.noData, style: const TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _suggestions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final s = _suggestions[index];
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
                                          child: Text(s.title,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,))
                                        ),
                                        SysBadge(
                                          label: '${loc.colPriority}: ${s.impactLevel}',
                                          variant: _impactBadge(s.impactLevel),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(s.description,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,))
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              SysButton(
                                label: loc.optimize,
                                size: SysButtonSize.sm,
                                leadingIcon: const Icon(Icons.tune, size: 16),
                                enabled: !(_optimizing || s.isApplied),
                                onPressed: s.isApplied
                                    ? null
                                    : () => _applyOne(s.id),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }
}
