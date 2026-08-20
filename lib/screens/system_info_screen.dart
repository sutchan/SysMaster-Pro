// lib/screens/system_info_screen.dart v1.7.1
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../l10n/app_localizations.dart';
import '../modules/system_info_monitor.dart';
import '../models/system_info.dart';
import '../widgets/sysmaster_widgets.dart';

class SystemInfoScreen extends StatefulWidget {
  const SystemInfoScreen({super.key});

  @override
  State<SystemInfoScreen> createState() => _SystemInfoScreenState();
}

class _SystemInfoScreenState extends State<SystemInfoScreen>
    with SingleTickerProviderStateMixin {
  final SystemInfoMonitor _monitor = SystemInfoMonitor();

  TabController? _tabController;
  SystemOverview? _overview;
  CpuInfo? _cpuInfo;
  MemoryInfo? _memoryInfo;
  List<SystemDiskInfo> _disks = [];
  MotherboardInfo? _motherboardInfo;
  List<GpuInfo> _gpus = [];
  List<NetworkAdapter> _networkAdapters = [];
  List<InstalledProgram> _programs = [];
  List<SystemService> _services = [];
  SystemHealthStatus? _healthStatus;
  bool _isLoading = false;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 8, vsync: this);
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    try {
      final overview = await _monitor.getSystemOverview();
      final cpuInfo = await _monitor.getCpuInfo();
      final memoryInfo = await _monitor.getMemoryInfo();
      final disks = await _monitor.getDisksInfo();
      final motherboardInfo = await _monitor.getMotherboardInfo();
      final gpus = await _monitor.getGpusInfo();
      final networkAdapters = await _monitor.getNetworkAdapters();
      final programs = await _monitor.getInstalledPrograms();
      final services = await _monitor.getSystemServices();
      final healthStatus = await _monitor.getSystemHealthStatus();

      if (mounted) {
        setState(() {
          _overview = overview;
          _cpuInfo = cpuInfo;
          _memoryInfo = memoryInfo;
          _disks = disks;
          _motherboardInfo = motherboardInfo;
          _gpus = gpus;
          _networkAdapters = networkAdapters;
          _programs = programs;
          _services = services;
          _healthStatus = healthStatus;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError(l10n.loadSystemInfoFailed(e.toString()));
      }
    }
  }

  void _showError(String message) {
    SysToast.show(context, message, type: SysToastType.error);
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    // 限制单位索引在数组范围内，避免超大数值导致 units[i] 越界崩溃
    final digitGroups = math.min(
        (math.log(bytes.toDouble()) / math.log(1024)).floor(),
        units.length - 1);
    return '${(bytes / math.pow(1024, digitGroups)).toStringAsFixed(2)} ${units[digitGroups]}';
  }

  String _getStatusText(String status, AppLocalizations l10n) {
    switch (status) {
      case 'normal':
        return l10n.statusNormal;
      case 'warning':
        return l10n.statusWarning;
      case 'high':
        return l10n.statusHigh;
      default:
        return status;
    }
  }

  Color _getStatusColorForStatus(String status) {
    switch (status) {
      case 'normal':
        return Colors.green;
      case 'warning':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: const Key('screen-system-info'),
      appBar: AppBar(
        title: Text(l10n.systemInfo),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: _isRefreshing
                ? null
                : () async {
                    setState(() => _isRefreshing = true);
                    await _loadAllData();
                    if (mounted) {
                      setState(() => _isRefreshing = false);
                    }
                  },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(text: l10n.overview),
            const Tab(text: 'CPU'),
            Tab(text: l10n.memory),
            Tab(text: l10n.disk),
            Tab(text: l10n.motherboard),
            Tab(text: l10n.graphicsCard),
            Tab(text: l10n.network),
            Tab(text: l10n.software),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: SysSkeleton())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildCpuTab(),
                _buildMemoryTab(),
                _buildDiskTab(),
                _buildMotherboardTab(),
                _buildGpuTab(),
                _buildNetworkTab(),
                _buildSoftwareTab(),
              ],
            ),
    );
  }

  Widget _buildOverviewTab() {
    final l10n = AppLocalizations.of(context)!;
    if (_overview == null) {
      return const Center(child: Text(l10n.noData));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildHealthStatusSysCard(),
        const SizedBox(height: 16),
        _buildInfoSysCard(
          l10n.systemInfo,
          Icons.computer,
          [
            _buildInfoRow(l10n.operatingSystem, _overview!.osName),
            _buildInfoRow(l10n.version, _overview!.osVersion),
            _buildInfoRow(l10n.architecture, _overview!.architecture),
            _buildInfoRow(l10n.buildNumber, _overview!.buildNumber),
            _buildInfoRow(l10n.computerName, _overview!.computerName),
            _buildInfoRow(l10n.currentUser, _overview!.currentUser),
            _buildInfoRow(l10n.uptime, _overview!.uptime),
            _buildInfoRow(l10n.deviceType, _overview!.isLaptop ? l10n.laptop : l10n.desktop),
          ],
        ),
      ],
    );
  }

  Widget _buildHealthStatusSysCard() {
    final l10n = AppLocalizations.of(context)!;
    if (_healthStatus == null) return const SizedBox.shrink();

    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.health_and_safety, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                Text(l10n.systemHealthStatus,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: _getStatusColorForStatus(_healthStatus!.overallStatus),
                  child: Text(
                    '${_healthStatus!.performanceScore}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatusIndicator('CPU', _healthStatus!.cpuStatus),
                _buildStatusIndicator(l10n.memory, _healthStatus!.memoryStatus),
                _buildStatusIndicator(l10n.disk, _healthStatus!.diskStatus),
                _buildStatusIndicator(l10n.network, _healthStatus!.networkStatus),
              ],
            ),
            if (_healthStatus!.healthSuggestions.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Text(l10n.optimizationSuggestions, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._healthStatus!.healthSuggestions.map((suggestion) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb, color: Colors.amber, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(suggestion)),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(String name, String status) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Icon(
          status == 'normal' ? Icons.check_circle : Icons.warning,
          color: _getStatusColorForStatus(status),
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(name, style: const TextStyle(fontSize: 12)),
        Text(_getStatusText(status, l10n),
            style: TextStyle(
                fontSize: 12, color: _getStatusColorForStatus(status), fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCpuTab() {
    final l10n = AppLocalizations.of(context)!;
    if (_cpuInfo == null) {
      return const Center(child: Text(l10n.noData));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildInfoSysCard(
          l10n.processorInfo,
          Icons.memory,
          [
            _buildInfoRow(l10n.model, _cpuInfo!.model),
            _buildInfoRow(l10n.manufacturer, _cpuInfo!.manufacturer),
            _buildInfoRow(l10n.cores, '${_cpuInfo!.cores} ${l10n.coresUnit}'),
            _buildInfoRow(l10n.threads, '${_cpuInfo!.threads} ${l10n.threadsUnit}'),
            _buildInfoRow(l10n.baseFrequency, '${_cpuInfo!.baseFrequency.toStringAsFixed(0)} MHz'),
            _buildInfoRow(l10n.maxFrequency, '${_cpuInfo!.maxFrequency.toStringAsFixed(0)} MHz'),
            _buildInfoRow(l10n.l2Cache, '${_cpuInfo!.cacheSize} KB'),
            _buildInfoRow(l10n.currentTemperature, _cpuInfo!.temperature > 0 ? '${_cpuInfo!.temperature.toStringAsFixed(1)}°C' : l10n.notSupported),
          ],
        ),
      ],
    );
  }

  Widget _buildMemoryTab() {
    final l10n = AppLocalizations.of(context)!;
    if (_memoryInfo == null) {
      return const Center(child: Text(l10n.noData));
    }

    final usedMemory = _memoryInfo!.totalMemory - _memoryInfo!.availableMemory;
    final usagePercent = _memoryInfo!.totalMemory > 0
        ? (usedMemory / _memoryInfo!.totalMemory) * 100
        : 0.0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SysCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.storage, color: Colors.blue),
                    const SizedBox(width: 12),
                    Text(l10n.memoryUsageStatus,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: usagePercent.toInt(),
                      child: Semantics(
                        identifier: 'memory_usage_bar_used',
                        child: Container(
                          height: 32,
                          decoration: BoxDecoration(
                            color: usagePercent > 80
                                ? Colors.red.shade300
                                : usagePercent > 60
                                    ? Colors.orange.shade300
                                    : Colors.blue.shade300,
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(4)),
                          ),
                          child: Center(
                            child: Text('${usagePercent.toStringAsFixed(1)}%',
                                style: TextStyle(
                                    color: usagePercent > 80
                                        ? Colors.red.shade900
                                        : usagePercent > 60
                                            ? Colors.orange.shade900
                                            : Colors.blue.shade900,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: (100 - usagePercent).toInt(),
                      child: Semantics(
                        identifier: 'memory_usage_bar_free',
                        child: Container(
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.green.shade200,
                            borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${l10n.used}: ${_formatBytes(usedMemory)}'),
                    Text('${l10n.free}: ${_formatBytes(_memoryInfo!.availableMemory)}'),
                    Text('${l10n.total}: ${_formatBytes(_memoryInfo!.totalMemory)}'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildInfoSysCard(
          l10n.memoryDetails,
          Icons.info,
          [
            _buildInfoRow(l10n.memoryType, _memoryInfo!.memoryType),
            _buildInfoRow(l10n.memoryFrequency, '${_memoryInfo!.frequency} MHz'),
            _buildInfoRow(l10n.memoryModules, '${_memoryInfo!.modulesCount} ${l10n.modulesUnit}'),
            _buildInfoRow(l10n.virtualMemoryTotal, _formatBytes(_memoryInfo!.virtualMemoryTotal)),
            _buildInfoRow(l10n.virtualMemoryAvailable, _formatBytes(_memoryInfo!.virtualMemoryAvailable)),
          ],
        ),
      ],
    );
  }

  Widget _buildDiskTab() {
    final l10n = AppLocalizations.of(context)!;
    if (_disks.isEmpty) {
      return const Center(child: Text(l10n.noData));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: _disks.map((disk) {
        final usagePercent = disk.totalSize > 0
            ? (disk.usedSize / disk.totalSize) * 100
            : 0.0;
        return SysCard(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.storage, color: Colors.blue),
                    const SizedBox(width: 12),
                    Text(
                      '${disk.driveLetter} (${disk.name.isEmpty ? l10n.localDisk : disk.name})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: usagePercent.toInt(),
                      child: Semantics(
                        identifier: 'disk_usage_bar_used',
                        child: Container(
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade200,
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(4)),
                          ),
                          child: Center(
                            child: Text('${usagePercent.toStringAsFixed(1)}%',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.blue.shade900)),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: (100 - usagePercent).toInt(),
                      child: Semantics(
                        identifier: 'disk_usage_bar_free',
                        child: Container(
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.green.shade200,
                            borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                          ),
                          child: Center(
                            child: Text(
                                '${l10n.free} ${_formatBytes(disk.freeSize)}',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.green.shade900)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInfoRow(l10n.fileSystem, disk.fileSystem),
                _buildInfoRow(l10n.totalCapacity, _formatBytes(disk.totalSize)),
                _buildInfoRow(l10n.usedSpace, _formatBytes(disk.usedSize)),
                _buildInfoRow(l10n.availableSpace, _formatBytes(disk.freeSize)),
                _buildInfoRow(l10n.diskModel, disk.model),
                _buildInfoRow(l10n.manufacturer, disk.manufacturer),
                _buildInfoRow(l10n.interfaceType, disk.interfaceType),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMotherboardTab() {
    final l10n = AppLocalizations.of(context)!;
    if (_motherboardInfo == null) {
      return const Center(child: Text(l10n.noData));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildInfoSysCard(
          l10n.motherboardInfo,
          Icons.developer_board,
          [
            _buildInfoRow(l10n.model, _motherboardInfo!.model),
            _buildInfoRow(l10n.manufacturer, _motherboardInfo!.manufacturer),
            _buildInfoRow(l10n.chipset, _motherboardInfo!.chipset),
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoSysCard(
          l10n.biosInfo,
          Icons.settings,
          [
            _buildInfoRow(l10n.biosVersion, _motherboardInfo!.biosVersion),
            _buildInfoRow(l10n.releaseDate, _motherboardInfo!.biosDate),
          ],
        ),
      ],
    );
  }

  Widget _buildGpuTab() {
    final l10n = AppLocalizations.of(context)!;
    if (_gpus.isEmpty) {
      return const Center(child: Text(l10n.noGpuDetected));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: _gpus.map((gpu) {
        return SysCard(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.videogame_asset, color: Colors.blue),
                    const SizedBox(width: 12),
                    Text(gpu.model,
                        style:
                            const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInfoRow(l10n.manufacturer, gpu.manufacturer),
                _buildInfoRow(l10n.videoMemory, _formatBytes(gpu.memorySize)),
                _buildInfoRow(l10n.driverVersion, gpu.driverVersion),
                _buildInfoRow(l10n.currentTemperature,
                    gpu.temperature > 0 ? '${gpu.temperature.toStringAsFixed(1)}°C' : l10n.notSupported),
                _buildInfoRow(l10n.usageRate, '${gpu.usage.toStringAsFixed(1)}%'),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNetworkTab() {
    final l10n = AppLocalizations.of(context)!;
    if (_networkAdapters.isEmpty) {
      return const Center(child: Text(l10n.noNetworkAdapter));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: _networkAdapters.map((adapter) {
        return SysCard(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wifi, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(adapter.name,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInfoRow(l10n.manufacturer, adapter.manufacturer),
                _buildInfoRow(l10n.interfaceType, adapter.interfaceType),
                _buildInfoRow(l10n.ipAddress, adapter.ipAddress),
                _buildInfoRow(l10n.macAddress, adapter.macAddress),
                _buildInfoRow(l10n.status, adapter.status),
                _buildInfoRow(l10n.speed,
                    adapter.speed > 0 ? '${(adapter.speed / 1000000).toStringAsFixed(0)} Mbps' : l10n.unknown),
                _buildInfoRow(l10n.driverVersion, adapter.driverVersion),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSoftwareTab() {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l10n.installedPrograms),
              Tab(text: l10n.systemServices),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildProgramsTab(),
                _buildServicesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgramsTab() {
    final l10n = AppLocalizations.of(context)!;
    return _programs.isEmpty
        ? const Center(child: Text(l10n.noProgramData))
        : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _programs.length,
            itemBuilder: (context, index) {
              final program = _programs[index];
              return SysCard(
                child: ListTile(
                  leading: const Icon(Icons.apps, color: Colors.blue),
                  title: Text(program.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l10n.versionLabel} ${program.version}'),
                      Text('${l10n.publisherLabel} ${program.publisher}'),
                      Text('${l10n.installDate} ${program.installDate}'),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
  }

  Widget _buildServicesTab() {
    final l10n = AppLocalizations.of(context)!;
    return _services.isEmpty
        ? const Center(child: Text(l10n.noServiceData))
        : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _services.length,
            itemBuilder: (context, index) {
              final service = _services[index];
              final isRunning = service.status.toLowerCase() == 'running';
              return SysCard(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isRunning ? Colors.green : Colors.grey,
                    child: Icon(
                      isRunning ? Icons.play_arrow : Icons.stop,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  title: Text(service.displayName.isEmpty ? service.name : service.displayName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(service.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                      Row(
                        children: [
                          Text('${l10n.statusLabel} ${service.status}',
                              style: TextStyle(
                                  color: isRunning ? Colors.green : Colors.grey,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(width: 16),
                          Text('${l10n.startType} ${service.startType}'),
                        ],
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
  }

  Widget _buildInfoSysCard(String title, IconData icon, List<Widget> rows) {
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue),
                const SizedBox(width: 12),
                Text(title,
                    style:
                        const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
