// lib/screens/performance_monitor_screen.dart v1.5.0

import 'dart:async';
import 'package:flutter/material.dart';
import '../models/performance_data.dart';
import '../modules/performance_monitor.dart';
import '../l10n/app_localizations.dart';

/// 性能监控页面
/// 实时展示 CPU / 内存 / 磁盘 / 网络 / GPU 指标
class PerformanceMonitorScreen extends StatefulWidget {
  const PerformanceMonitorScreen({super.key});

  @override
  State<PerformanceMonitorScreen> createState() =>
      _PerformanceMonitorScreenState();
}

class _PerformanceMonitorScreenState extends State<PerformanceMonitorScreen> {
  final PerformanceMonitor _monitor = PerformanceMonitor();
  CpuPerformanceData? _cpu;
  MemoryPerformanceData? _memory;
  DiskPerformanceData? _disk;
  NetworkPerformanceData? _network;
  GpuPerformanceData? _gpu;
  bool _monitoring = false;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    _subscriptions.add(_monitor.cpuDataStream.listen((d) {
      if (mounted) setState(() => _cpu = d);
    }));
    _subscriptions.add(_monitor.memoryDataStream.listen((d) {
      if (mounted) setState(() => _memory = d);
    }));
    _subscriptions.add(_monitor.diskDataStream.listen((d) {
      if (mounted) setState(() => _disk = d);
    }));
    _subscriptions.add(_monitor.networkDataStream.listen((d) {
      if (mounted) setState(() => _network = d);
    }));
    _subscriptions.add(_monitor.gpuDataStream.listen((d) {
      if (mounted) setState(() => _gpu = d);
    }));
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_monitoring) {
      await _monitor.stopMonitoring();
    } else {
      await _monitor.initialize();
      await _monitor.startMonitoring();
    }
    if (mounted) setState(() => _monitoring = !_monitoring);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.performanceMonitor),
        actions: [
          IconButton(
            icon: Icon(_monitoring ? Icons.pause : Icons.play_arrow),
            tooltip: _monitoring ? loc.stop : loc.start,
            onPressed: _toggle,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MetricCard(
            title: loc.cpu,
            value: _cpu == null ? loc.noData : '${_cpu!.usage.toStringAsFixed(1)}%',
            subtitle: _cpu == null
                ? null
                : '${loc.temperature}: ${_cpu!.temperature.toStringAsFixed(0)}°C',
          ),
          _MetricCard(
            title: loc.memory,
            value: _memory == null
                ? loc.noData
                : '${_memory!.usage.toStringAsFixed(1)}%',
            subtitle: _memory == null
                ? null
                : '${_formatBytes(_memory!.usedPhysical)} / ${_formatBytes(_memory!.totalPhysical)}',
          ),
          _MetricCard(
            title: loc.disk,
            value: _disk == null
                ? loc.noData
                : '${_disk!.utilization.toStringAsFixed(1)}%',
            subtitle: _disk == null
                ? null
                : 'R:${_disk!.readSpeed.toStringAsFixed(1)} W:${_disk!.writeSpeed.toStringAsFixed(1)} MB/s',
          ),
          _MetricCard(
            title: loc.network,
            value: _network == null
                ? loc.noData
                : '↓${_network!.downloadSpeed.toStringAsFixed(1)} ↑${_network!.uploadSpeed.toStringAsFixed(1)} MB/s',
          ),
          _MetricCard(
            title: loc.gpu,
            value: _gpu == null
                ? loc.noData
                : '${_gpu!.usage.toStringAsFixed(1)}%',
            subtitle: _gpu == null
                ? null
                : '${loc.temperature}: ${_gpu!.temperature.toStringAsFixed(0)}°C',
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  const _MetricCard({required this.title, required this.value, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!),
            ],
          ],
        ),
      ),
    );
  }
}
