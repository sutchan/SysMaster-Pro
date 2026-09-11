// 系统信息页·硬件卡片组：GPU/磁盘/网络信息卡片。
part of 'system_info_parts.dart';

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
  final List<SystemNetworkAdapter> adapters;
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
