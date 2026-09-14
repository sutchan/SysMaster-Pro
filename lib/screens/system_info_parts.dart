// 系统信息 screen 的子卡片与信息网格部件（从 system_info_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/utils/file_size_format.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

part 'system_info_parts_devices.dart';

// 两列键值信息网格，统一规格展示样式。
class SystemInfoGrid extends StatelessWidget {
  final List<(String, String)> items;
  const SystemInfoGrid(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return Column(
      children: items
          .map(
            (e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 84,
                    child: Text(
                      e.$1,
                      style: TextStyle(
                        fontSize: 13,
                        color: extra.mutedForeground,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      e.$2,
                      style: const TextStyle(fontSize: 13),
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class SystemInfoHealthCard extends StatelessWidget {
  final SystemHealthStatus health;
  const SystemInfoHealthCard({super.key, required this.health});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    if (!health.isAvailable) {
      return SysCard(
        title: l10n.healthScore,
        icon: const Icon(Icons.health_and_safety),
        child: Text(
          '检测暂不可用，请稍后重试',
          style: TextStyle(fontSize: 14, color: extra.mutedForeground),
        ),
      );
    }
    final score = health.performanceScore;
    final color = score >= 80
        ? extra.success
        : score >= 60
        ? extra.warning
        : cs.error;
    return SysCard(
      title: l10n.healthScore,
      icon: const Icon(Icons.health_and_safety),
      child: Row(
        children: [
          Semantics(
            identifier: 'health_score',
            child: Text(
              '$score',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SysBadge(label: health.overallStatus),
                const SizedBox(height: 6),
                Text(
                  '${l10n.cpu}: ${health.cpuStatus} · ${l10n.memory}: ${health.memoryStatus} · ${l10n.disk}: ${health.diskStatus}',
                  style: TextStyle(fontSize: 12, color: extra.mutedForeground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SystemInfoOverviewCard extends StatelessWidget {
  final SystemOverview overview;
  const SystemInfoOverviewCard({super.key, required this.overview});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SysCard(
      title: l10n.systemOverview,
      icon: const Icon(Icons.computer),
      child: SystemInfoGrid([
        (l10n.operatingSystem, overview.osName),
        (l10n.version, overview.osVersion),
        (l10n.architecture, overview.architecture),
        (l10n.computerName, overview.computerName),
        (l10n.currentUser, overview.currentUser),
        (l10n.uptime, overview.uptime),
      ]),
    );
  }
}

class SystemInfoCpuCard extends StatelessWidget {
  final CpuInfo cpu;
  const SystemInfoCpuCard({super.key, required this.cpu});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 320,
      child: SysCard(
        title: l10n.processor,
        icon: const Icon(Icons.memory),
        child: SystemInfoGrid([
          (l10n.model, cpu.model),
          (l10n.manufacturer, cpu.manufacturer),
          ('${l10n.cores} / ${l10n.threads}', '${cpu.cores} / ${cpu.threads}'),
          (l10n.baseFrequency, '${cpu.baseFrequency} GHz'),
          (l10n.maxFrequency, '${cpu.maxFrequency} GHz'),
          (l10n.temperature, '${cpu.temperature.toStringAsFixed(1)} °C'),
        ]),
      ),
    );
  }
}

// MemoryInfo 的容量字段单位为字节，统一走 formatFileSize 展示（含自适应单位）。
class SystemInfoMemoryCard extends StatelessWidget {
  final MemoryInfo memory;
  const SystemInfoMemoryCard({super.key, required this.memory});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 320,
      child: SysCard(
        title: l10n.memory,
        icon: const Icon(Icons.storage),
        child: SystemInfoGrid([
          (l10n.totalCapacity, formatFileSize(memory.totalMemory)),
          (l10n.free, formatFileSize(memory.availableMemory)),
          (l10n.memoryType, memory.memoryType),
          (l10n.memoryFrequency, '${memory.frequency} MHz'),
          (l10n.memoryModules, '${memory.modulesCount}'),
        ]),
      ),
    );
  }
}

class SystemInfoMotherboardCard extends StatelessWidget {
  final MotherboardInfo mb;
  const SystemInfoMotherboardCard({super.key, required this.mb});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 320,
      child: SysCard(
        title: l10n.motherboard,
        icon: const Icon(Icons.developer_board),
        child: SystemInfoGrid([
          (l10n.model, mb.model),
          (l10n.manufacturer, mb.manufacturer),
          (l10n.chipset, mb.chipset),
          ('BIOS', mb.biosVersion),
          (l10n.biosDate, mb.biosDate),
        ]),
      ),
    );
  }
}
