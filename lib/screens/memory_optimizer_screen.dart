// lib/screens/memory_optimizer_screen.dart v1.8.48

import 'package:flutter/material.dart';
import 'package:sysmaster_pro/modules/system_info_monitor.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/screens/memory_optimizer_parts.dart';

/// 内存优化页面
/// 展示当前内存使用概况，提供优化建议说明
class MemoryOptimizerScreen extends StatefulWidget {
  const MemoryOptimizerScreen({super.key});

  @override
  State<MemoryOptimizerScreen> createState() => _MemoryOptimizerScreenState();
}

class _MemoryOptimizerScreenState extends State<MemoryOptimizerScreen> {
  final SystemInfoMonitor _monitor = SystemInfoMonitor();
  double? _memoryUsage;
  bool _loading = false;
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
      final usage = await _monitor.getMemoryUsage();
      if (mounted) {
        setState(() {
          _memoryUsage = usage;
          _loading = false;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _error = '操作失败，详情见日志';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: const Key('screen-memory'),
      appBar: AppBar(
        title: Text(loc.memoryOptimizer),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: loc.refresh,
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: SysSkeleton())
          : _error != null
              ? Center(child: SysCard(child: Text('${loc.error}: $_error')))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    SysCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.memory,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            SysProgress(
                              value: (_memoryUsage ?? 0) / 100,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _memoryUsage == null
                                  ? loc.noData
                                  : '${_memoryUsage!.toStringAsFixed(1)}%',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SysCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.optimizationSuggestions,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(loc.memoryOptimizationTip),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    MemoryReclaimCard(onReclaimed: _load),
                    const SizedBox(height: 12),
                    MemoryMaintenanceCard(onDone: _load),
                  ],
                ),
    );
  }
}
