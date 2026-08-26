// lib/screens/system_info_parts.dart v1.8.50
// 系统信息 screen 的子卡片与信息网格部件（从 system_info_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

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
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final score = health.performanceScore;
    final color = score >= 80
        ? extra.success
        : score >= 60
        ? extra.warning
        : cs.error;
    return SysCard(
      title: '综合健康评分',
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
                  'CPU: ${health.cpuStatus} · 内存: ${health.memoryStatus} · 磁盘: ${health.diskStatus}',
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
  Widget build(BuildContext context) => SysCard(
    title: '系统概览',
    icon: const Icon(Icons.computer),
    child: SystemInfoGrid([
      ('操作系统', overview.osName),
      ('版本', overview.osVersion),
      ('架构', overview.architecture),
      ('计算机名', overview.computerName),
      ('当前用户', overview.currentUser),
      ('运行时长', overview.uptime),
    ]),
  );
}

class SystemInfoCpuCard extends StatelessWidget {
  final CpuInfo cpu;
  const SystemInfoCpuCard({super.key, required this.cpu});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    child: SysCard(
      title: '处理器',
      icon: const Icon(Icons.memory),
      child: SystemInfoGrid([
        ('型号', cpu.model),
        ('厂商', cpu.manufacturer),
        ('核心 / 线程', '${cpu.cores} / ${cpu.threads}'),
        ('基础频率', '${cpu.baseFrequency} GHz'),
        ('最大频率', '${cpu.maxFrequency} GHz'),
        ('温度', '${cpu.temperature.toStringAsFixed(1)} °C'),
      ]),
    ),
  );
}

class SystemInfoMemoryCard extends StatelessWidget {
  final MemoryInfo memory;
  const SystemInfoMemoryCard({super.key, required this.memory});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    child: SysCard(
      title: '内存',
      icon: const Icon(Icons.storage),
      child: SystemInfoGrid([
        ('总容量', '${(memory.totalMemory / 1024).toStringAsFixed(1)} GB'),
        ('可用', '${(memory.availableMemory / 1024).toStringAsFixed(1)} GB'),
        ('类型', memory.memoryType),
        ('频率', '${memory.frequency} MHz'),
        ('模块数', '${memory.modulesCount}'),
      ]),
    ),
  );
}

class SystemInfoMotherboardCard extends StatelessWidget {
  final MotherboardInfo mb;
  const SystemInfoMotherboardCard({super.key, required this.mb});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    child: SysCard(
      title: '主板',
      icon: const Icon(Icons.developer_board),
      child: SystemInfoGrid([
        ('型号', mb.model),
        ('厂商', mb.manufacturer),
        ('芯片组', mb.chipset),
        ('BIOS', mb.biosVersion),
        ('BIOS 日期', mb.biosDate),
      ]),
    ),
  );
}

class SystemInfoGpuCard extends StatelessWidget {
  final List<GpuInfo> gpus;
  const SystemInfoGpuCard({super.key, required this.gpus});

  @override
  Widget build(BuildContext context) => SysCard(
    title: '显卡',
    icon: const Icon(Icons.videogame_asset),
    child: Column(
      children: gpus
          .map(
            (g) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SystemInfoGrid([
                ('型号', g.model),
                ('厂商', g.manufacturer),
                ('显存', '${g.memorySize} MB'),
                ('驱动', g.driverVersion),
                ('温度', '${g.temperature.toStringAsFixed(1)} °C'),
              ]),
            ),
          )
          .toList(),
    ),
  );
}

class SystemInfoDiskCard extends StatelessWidget {
  final List<SystemDiskInfo> disks;
  const SystemInfoDiskCard({super.key, required this.disks});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SysCard(
      title: '磁盘',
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
                      ('文件系统', d.fileSystem),
                      ('总容量', '${(d.totalSize / 1024).toStringAsFixed(0)} GB'),
                      ('已用', '${(d.usedSize / 1024).toStringAsFixed(0)} GB'),
                      ('接口', d.interfaceType),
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
  final List<NetworkAdapter> adapters;
  const SystemInfoNetworkCard({super.key, required this.adapters});

  @override
  Widget build(BuildContext context) => SysCard(
    title: '网络适配器',
    icon: const Icon(Icons.network_check),
    child: Column(
      children: adapters
          .map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SystemInfoGrid([
                ('名称', a.name),
                ('IP', a.ipAddress),
                ('MAC', a.macAddress),
                ('状态', a.status),
              ]),
            ),
          )
          .toList(),
    ),
  );
}
