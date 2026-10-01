// 系统信息页·硬件卡片组：GPU/磁盘/网络信息卡片（独立 library）。
// 键值网格复用 system_info_parts_grid.dart，由 system_info_parts.dart 聚合导出。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

import 'system_info_parts_grid.dart';

class SystemInfoGpuCard extends StatelessWidget {
  final List<GpuInfo> gpus;
  const SystemInfoGpuCard({super.key, required this.gpus});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SysCard(
      title: l10n.graphicsCard,
      icon: const Icon(Icons.videogame_asset),
      child: Column(
        children: gpus
            .map(
              (g) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SystemInfoGrid([
                  (l10n.model, g.model),
                  (l10n.manufacturer, g.manufacturer),
                  (l10n.videoMemory, '${g.memorySize} MB'),
                  (l10n.driverVersion, g.driverVersion),
                  (l10n.temperature, '${g.temperature.toStringAsFixed(1)} °C'),
                ]),
              ),
            )
            .toList(),
      ),
    );
  }
}

class SystemInfoDiskCard extends StatelessWidget {
  final List<SystemDiskInfo> disks;
  const SystemInfoDiskCard({super.key, required this.disks});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return SysCard(
      title: l10n.disk,
      icon: const Icon(Icons.storage),
      child: Column(
        children: disks
            .map(
              (d) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${d.driveLetter}  ${d.name}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SystemInfoGrid([
                      (l10n.fileSystem, d.fileSystem),
                      (l10n.totalCapacity, '${(d.totalSize / 1024).toStringAsFixed(0)} GB'),
                      (l10n.used, '${(d.usedSize / 1024).toStringAsFixed(0)} GB'),
                      (l10n.interfaceType, d.interfaceType),
                    ]),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class SystemInfoNetworkCard extends StatelessWidget {
  final List<SystemNetworkAdapter> adapters;
  const SystemInfoNetworkCard({super.key, required this.adapters});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SysCard(
      title: l10n.networkAdapter,
      icon: const Icon(Icons.network_check),
      child: Column(
        children: adapters
            .map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SystemInfoGrid([
                  (l10n.colName, a.name),
                  (l10n.ipAddress, a.ipAddress),
                  (l10n.macAddress, a.macAddress),
                  (l10n.status, a.status),
                ]),
              ),
            )
            .toList(),
      ),
    );
  }
}
