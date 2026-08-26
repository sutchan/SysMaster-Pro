// lib/screens/system_info_screen.dart v1.8.50
// 系统信息 screen：对齐原型「系统信息」侧栏项。
// 复用 SystemInfoMonitor 模块聚合展示 CPU/主板/内存/显卡/磁盘/OS/网络/健康评分。
// 子卡片与信息网格见 system_info_parts.dart。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/modules/system_info_monitor.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/screens/system_info_parts.dart';

// 聚合数据快照，避免在各子部件间透传大量参数。
class _SystemInfoSnapshot {
  final SystemOverview overview;
  final CpuInfo cpu;
  final MotherboardInfo motherboard;
  final MemoryInfo memory;
  final List<GpuInfo> gpus;
  final List<SystemDiskInfo> disks;
  final List<NetworkAdapter> adapters;
  final SystemHealthStatus health;

  const _SystemInfoSnapshot({
    required this.overview,
    required this.cpu,
    required this.motherboard,
    required this.memory,
    required this.gpus,
    required this.disks,
    required this.adapters,
    required this.health,
  });
}

class SystemInfoScreen extends StatefulWidget {
  const SystemInfoScreen({super.key});

  @override
  State<SystemInfoScreen> createState() => _SystemInfoScreenState();
}

class _SystemInfoScreenState extends State<SystemInfoScreen> {
  Future<_SystemInfoSnapshot>? _future;

  Future<_SystemInfoSnapshot> _load() {
    final monitor = SystemInfoMonitor();
    return Future.wait([
      monitor.getSystemOverview(),
      monitor.getCpuInfo(),
      monitor.getMotherboardInfo(),
      monitor.getMemoryInfo(),
      monitor.getGpusInfo(),
      monitor.getDisksInfo(),
      monitor.getNetworkAdapters(),
      monitor.getSystemHealthStatus(),
    ]).then((r) => _SystemInfoSnapshot(
          overview: r[0] as SystemOverview,
          cpu: r[1] as CpuInfo,
          motherboard: r[2] as MotherboardInfo,
          memory: r[3] as MemoryInfo,
          gpus: r[4] as List<GpuInfo>,
          disks: r[5] as List<SystemDiskInfo>,
          adapters: r[6] as List<NetworkAdapter>,
          health: r[7] as SystemHealthStatus,
        ),);
  }

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.systemInfo),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
      ),
      body: FutureBuilder<_SystemInfoSnapshot>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError || !snap.hasData) {
            return Center(
              child: SysEmptyState(
                icon: Icons.error_outline,
                title: l10n.cannotReadSystemInfo,
                description: snap.error?.toString() ?? l10n.loadFailed,
                actionLabel: l10n.refresh,
                onAction: () => setState(() => _future = _load()),
              ),
            );
          }
          final s = snap.data!;
          return SingleChildScrollView(
            key: const Key('screen-system-info'),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SystemInfoHealthCard(health: s.health),
                const SizedBox(height: 16),
                SystemInfoOverviewCard(overview: s.overview),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SystemInfoCpuCard(cpu: s.cpu),
                    SystemInfoMemoryCard(memory: s.memory),
                    SystemInfoMotherboardCard(mb: s.motherboard),
                  ],
                ),
                const SizedBox(height: 16),
                SystemInfoGpuCard(gpus: s.gpus),
                const SizedBox(height: 16),
                SystemInfoDiskCard(disks: s.disks),
                const SizedBox(height: 16),
                SystemInfoNetworkCard(adapters: s.adapters),
              ],
            ),
          );
        },
      ),
    );
  }
}
