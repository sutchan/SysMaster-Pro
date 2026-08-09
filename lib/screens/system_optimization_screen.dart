// lib/screens/system_optimization_screen.dart v1.5.0

import 'package:flutter/material.dart';
import '../models/system_optimization.dart';
import '../modules/system_optimizer.dart';
import '../l10n/app_localizations.dart';

/// 系统优化页面
/// 展示优化建议并支持逐项或一键优化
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
  String? _lastResult;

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
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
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
        setState(() {
          _lastResult = result.message;
          _optimizing = false;
        });
        _load();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _lastResult = e.toString();
          _optimizing = false;
        });
      }
    }
  }

  Future<void> _applyAll() async {
    setState(() => _optimizing = true);
    try {
      final results = await _optimizer.applyAllOptimizationSuggestions();
      if (mounted) {
        final success = results.where((r) => r.success).length;
        setState(() {
          _lastResult = '${AppLocalizations.of(context).success}: $success';
          _optimizing = false;
        });
        _load();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _lastResult = e.toString();
          _optimizing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.systemOptimization),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: loc.refresh,
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _optimizing ? null : _applyAll,
        label: Text(loc.oneClickOptimize),
        icon: const Icon(Icons.bolt),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('${loc.error}: $_error'))
              : Column(
                  children: [
                    if (_lastResult != null)
                      Container(
                        width: double.infinity,
                        color: Theme.of(context).colorScheme.primaryContainer,
                        padding: const EdgeInsets.all(12),
                        child: Text(_lastResult!),
                      ),
                    Expanded(
                      child: _suggestions.isEmpty
                          ? Center(child: Text(loc.noData))
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _suggestions.length,
                              separatorBuilder: (_, __) => const Divider(),
                              itemBuilder: (context, index) {
                                final s = _suggestions[index];
                                return ListTile(
                                  leading: const Icon(Icons.tune),
                                  title: Text(s.title),
                                  subtitle: Text(s.description),
                                  trailing: ElevatedButton(
                                    onPressed: _optimizing || s.isApplied
                                        ? null
                                        : () => _applyOne(s.id),
                                    child: Text(loc.optimize),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
