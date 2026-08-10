// lib/screens/performance_monitor_screen.dart v1.5.1 (shadcn/ui)
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/performance_data.dart';
import '../modules/performance_monitor.dart';
import '../l10n/app_localizations.dart';
import '../widgets/sysmaster_widgets.dart';

/// 性能监控页面
/// 实时展示 CPU / 内存 / 磁盘 / 网络 / GPU 指标（对齐 shadcn/ui 组件库）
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
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_monitoring ? Icons.pause : Icons.play_arrow),
            tooltip: _monitoring ? loc.stop : loc.start,
            onPressed: _toggle,
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
        ),
        itemCount: 5,
        itemBuilder: (context, index) => _buildMetric(index, loc),
      ),
    );
  }

  Widget _buildMetric(int index, AppLocalizations loc) {
    switch (index) {
      case 0:
        return SysMetricCard(
          label: loc.cpu,
          value: _cpu == null ? '—' : '${_cpu!.usage.toStringAsFixed(1)}%',
          subtitle: _cpu == null
              ? '${loc.colStatus}: ${loc.noData}'
              : '${loc.temperature}: ${_cpu!.temperature.toStringAsFixed(0)}°C',
          icon: Icons.memory,
          progress: _cpu == null ? null : _cpu!.usage / 100,
          status: _cpu == null
              ? SysMetricStatus.normal
              : _cpu!.usage >= 90
                  ? SysMetricStatus.critical
                  : _cpu!.usage >= 75
                      ? SysMetricStatus.warning
                      : SysMetricStatus.normal,
        );
      case 1:
        return SysMetricCard(
          label: loc.memory,
          value:
              _memory == null ? '—' : '${_memory!.usage.toStringAsFixed(1)}%',
          subtitle: _memory == null
              ? '${loc.colStatus}: ${loc.noData}'
              : '${_formatBytes(_memory!.usedPhysical)} / ${_formatBytes(_memory!.totalPhysical)}',
          icon: Icons.storage,
          progress: _memory == null ? null : _memory!.usage / 100,
        );
      case 2:
        return SysMetricCard(
          label: loc.disk,
          value: _disk == null
              ? '—'
              : '${_disk!.utilization.toStringAsFixed(1)}%',
          subtitle: _disk == null
              ? '${loc.colStatus}: ${loc.noData}'
              : 'R:${_disk!.readSpeed.toStringAsFixed(1)} W:${_disk!.writeSpeed.toStringAsFixed(1)} MB/s',
          icon: Icons.savings,
          progress: _disk == null ? null : _disk!.utilization / 100,
        );
      case 3:
        return SysMetricCard(
          label: loc.network,
          value: _network == null
              ? '—'
              : '↓${_network!.downloadSpeed.toStringAsFixed(1)} ↑${_network!.uploadSpeed.toStringAsFixed(1)} MB/s',
          subtitle: _network == null ? '${loc.colStatus}: ${loc.noData}' : null,
          icon: Icons.wifi,
        );
      case 4:
        return SysMetricCard(
          label: loc.gpu,
          value: _gpu == null ? '—' : '${_gpu!.usage.toStringAsFixed(1)}%',
          subtitle: _gpu == null
              ? '${loc.colStatus}: ${loc.noData}'
              : '${loc.temperature}: ${_gpu!.temperature.toStringAsFixed(0)}°C',
          icon: Icons.video_card,
          progress: _gpu == null ? null : _gpu!.usage / 100,
        );
      default:
        return const SizedBox.shrink();
    }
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
