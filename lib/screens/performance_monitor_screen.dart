// lib/screens/performance_monitor_screen.dart v1.8.0 (shadcn/ui)
// 重构：移除直连 PerformanceMonitor 单例与双路订阅，改为消费 PerformanceMonitorProvider
// （代码审查 §4：业务下沉、不直接调用数据源；消除与 Provider 的重复订阅/状态冗余）。
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/performance_data.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 性能监控页面
/// 实时展示 CPU / 内存 / 磁盘 / 网络 / GPU 指标（对齐 shadcn/ui 组件库）
class PerformanceMonitorScreen extends StatefulWidget {
  const PerformanceMonitorScreen({super.key});

  @override
  State<PerformanceMonitorScreen> createState() =>
      _PerformanceMonitorScreenState();
}

class _PerformanceMonitorScreenState extends State<PerformanceMonitorScreen> {
  @override
  void initState() {
    super.initState();
    // 进入页面即启动监控（Provider 统一管理 5 路流订阅与 dispose，避免双路订阅）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PerformanceMonitorProvider>().startMonitoring();
      }
    });
  }

  Future<void> _toggle() async {
    final provider = context.read<PerformanceMonitorProvider>();
    if (provider.isMonitoring) {
      await provider.stopMonitoring();
    } else {
      await provider.startMonitoring();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final provider = context.watch<PerformanceMonitorProvider>();
    return Scaffold(
      key: const Key('screen-monitoring'),
      appBar: AppBar(
        title: Text(loc.performanceMonitor),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(provider.isMonitoring ? Icons.pause : Icons.play_arrow),
            tooltip: provider.isMonitoring ? loc.stop : loc.start,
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
        itemBuilder: (context, index) => _buildMetric(index, loc, provider),
      ),
    );
  }

  Widget _buildMetric(int index, AppLocalizations loc, PerformanceMonitorProvider provider) {
    switch (index) {
      case 0:
        final cpu = provider.cpuData;
        return SysMetricCard(
          label: loc.cpu,
          value: cpu == null ? '—' : '${cpu.usage.toStringAsFixed(1)}%',
          subtitle: cpu == null
              ? '${loc.colStatus}: ${loc.noData}'
              : '${loc.temperature}: ${cpu.temperature.toStringAsFixed(0)}°C',
          icon: Icons.memory,
          status: cpu == null
              ? SysMetricStatus.normal
              : cpu.usage >= 90
                  ? SysMetricStatus.danger
                  : cpu.usage >= 75
                      ? SysMetricStatus.warning
                      : SysMetricStatus.normal,
        );
      case 1:
        final mem = provider.memoryData;
        return SysMetricCard(
          label: loc.memory,
          value: mem == null ? '—' : '${mem.usage.toStringAsFixed(1)}%',
          subtitle: mem == null
              ? '${loc.colStatus}: ${loc.noData}'
              : '${_formatBytes(mem.usedPhysical)} / ${_formatBytes(mem.totalPhysical)}',
          icon: Icons.storage,
        );
      case 2:
        final disk = provider.diskData;
        return SysMetricCard(
          label: loc.disk,
          value: disk == null ? '—' : '${disk.utilization.toStringAsFixed(1)}%',
          subtitle: disk == null
              ? '${loc.colStatus}: ${loc.noData}'
              : 'R:${disk.readSpeed.toStringAsFixed(1)} W:${disk.writeSpeed.toStringAsFixed(1)} MB/s',
          icon: Icons.savings,
        );
      case 3:
        final net = provider.networkData;
        return SysMetricCard(
          label: loc.network,
          value: net == null
              ? '—'
              : '↓${net.downloadSpeed.toStringAsFixed(1)} ↑${net.uploadSpeed.toStringAsFixed(1)} MB/s',
          subtitle: net == null ? '${loc.colStatus}: ${loc.noData}' : null,
          icon: Icons.wifi,
        );
      case 4:
        final gpu = provider.gpuData;
        return SysMetricCard(
          label: loc.gpu,
          value: gpu == null ? '—' : '${gpu.usage.toStringAsFixed(1)}%',
          subtitle: gpu == null
              ? '${loc.colStatus}: ${loc.noData}'
              : '${loc.temperature}: ${gpu.temperature.toStringAsFixed(0)}°C',
          icon: Icons.memory,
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
