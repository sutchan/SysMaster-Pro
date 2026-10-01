// 系统信息页·概览/CPU/内存/主板卡片（从 system_info_parts.dart 抽离，独立 library）。
// 键值网格复用 system_info_parts_grid.dart，由 system_info_parts.dart 聚合导出。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/utils/file_size_format.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

import 'system_info_parts_grid.dart';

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
