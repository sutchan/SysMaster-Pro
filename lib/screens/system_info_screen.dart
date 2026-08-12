// lib/screens/system_info_screen.dart v1.6.3
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../modules/system_info_monitor.dart';
import '../models/system_info.dart';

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
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('加载系统信息失败: $e');
      }
    }
  }

  void _showError(String message) {
    SysToast.show(context, message, type: SysToastType.error);
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    final digitGroups = (math.log(bytes.toDouble()) / math.log(1024)).floor();
    return '${(bytes / math.pow(1024, digitGroups)).toStringAsFixed(2)} ${units[digitGroups]}';
  }

  String _getStatusColor(String status) {
    switch (status) {
      case 'normal':
        return '正常';
      case 'warning':
        return '警告';
      case 'high':
        return '过高';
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
    return Scaffold(
      key: const Key('screen-system-info'),
      appBar: AppBar(
        title: const Text('系统信息'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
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
          tabs: const [
            Tab(text: '概览'),
            Tab(text: 'CPU'),
            Tab(text: '内存'),
            Tab(text: '磁盘'),
            Tab(text: '主板'),
            Tab(text: '显卡'),
            Tab(text: '网络'),
            Tab(text: '软件'),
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
    if (_overview == null) {
      return const Center(child: Text('无数据'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildHealthStatusSysCard(),
        const SizedBox(height: 16),
        _buildInfoSysCard(
          '系统信息',
          Icons.computer,
          [
            _buildInfoRow('操作系统', _overview!.osName),
            _buildInfoRow('版本', _overview!.osVersion),
            _buildInfoRow('架构', _overview!.architecture),
            _buildInfoRow('构建号', _overview!.buildNumber),
            _buildInfoRow('计算机名', _overview!.computerName),
            _buildInfoRow('当前用户', _overview!.currentUser),
            _buildInfoRow('运行时间', _overview!.uptime),
            _buildInfoRow('设备类型', _overview!.isLaptop ? '笔记本电脑' : '台式电脑'),
          ],
        ),
      ],
    );
  }

  Widget _buildHealthStatusSysCard() {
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
                const Text('系统健康状态',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                _buildStatusIndicator('内存', _healthStatus!.memoryStatus),
                _buildStatusIndicator('磁盘', _healthStatus!.diskStatus),
                _buildStatusIndicator('网络', _healthStatus!.networkStatus),
              ],
            ),
            if (_healthStatus!.healthSuggestions.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              const Text('优化建议', style: TextStyle(fontWeight: FontWeight.bold)),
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
    return Column(
      children: [
        Icon(
          status == 'normal' ? Icons.check_circle : Icons.warning,
          color: _getStatusColorForStatus(status),
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(name, style: const TextStyle(fontSize: 12)),
        Text(_getStatusColor(status),
            style: TextStyle(
                fontSize: 12, color: _getStatusColorForStatus(status), fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCpuTab() {
    if (_cpuInfo == null) {
      return const Center(child: Text('无数据'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildInfoSysCard(
          '处理器信息',
          Icons.memory,
          [
            _buildInfoRow('型号', _cpuInfo!.model),
            _buildInfoRow('制造商', _cpuInfo!.manufacturer),
            _buildInfoRow('核心数', '${_cpuInfo!.cores} 核'),
            _buildInfoRow('线程数', '${_cpuInfo!.threads} 线程'),
            _buildInfoRow('基础频率', '${_cpuInfo!.baseFrequency.toStringAsFixed(0)} MHz'),
            _buildInfoRow('最大频率', '${_cpuInfo!.maxFrequency.toStringAsFixed(0)} MHz'),
            _buildInfoRow('二级缓存', '${_cpuInfo!.cacheSize} KB'),
            _buildInfoRow('当前温度', _cpuInfo!.temperature > 0 ? '${_cpuInfo!.temperature.toStringAsFixed(1)}°C' : '不支持'),
          ],
        ),
      ],
    );
  }

  Widget _buildMemoryTab() {
    if (_memoryInfo == null) {
      return const Center(child: Text('无数据'));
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
                const Row(
                  children: [
                    Icon(Icons.storage, color: Colors.blue),
                    SizedBox(width: 12),
                    Text('内存使用状态',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                    Text('已用: ${_formatBytes(usedMemory)}'),
                    Text('可用: ${_formatBytes(_memoryInfo!.availableMemory)}'),
                    Text('总计: ${_formatBytes(_memoryInfo!.totalMemory)}'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildInfoSysCard(
          '内存详细信息',
          Icons.info,
          [
            _buildInfoRow('内存类型', _memoryInfo!.memoryType),
            _buildInfoRow('内存频率', '${_memoryInfo!.frequency} MHz'),
            _buildInfoRow('内存模块数', '${_memoryInfo!.modulesCount} 个'),
            _buildInfoRow('虚拟内存总计', _formatBytes(_memoryInfo!.virtualMemoryTotal)),
            _buildInfoRow('虚拟内存可用', _formatBytes(_memoryInfo!.virtualMemoryAvailable)),
          ],
        ),
      ],
    );
  }

  Widget _buildDiskTab() {
    if (_disks.isEmpty) {
      return const Center(child: Text('无数据'));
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
                      '${disk.driveLetter} (${disk.name.isEmpty ? '本地磁盘' : disk.name})',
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
                                '可用 ${_formatBytes(disk.freeSize)}',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.green.shade900)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInfoRow('文件系统', disk.fileSystem),
                _buildInfoRow('总容量', _formatBytes(disk.totalSize)),
                _buildInfoRow('已用空间', _formatBytes(disk.usedSize)),
                _buildInfoRow('可用空间', _formatBytes(disk.freeSize)),
                _buildInfoRow('磁盘型号', disk.model),
                _buildInfoRow('制造商', disk.manufacturer),
                _buildInfoRow('接口类型', disk.interfaceType),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMotherboardTab() {
    if (_motherboardInfo == null) {
      return const Center(child: Text('无数据'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildInfoSysCard(
          '主板信息',
          Icons.developer_board,
          [
            _buildInfoRow('型号', _motherboardInfo!.model),
            _buildInfoRow('制造商', _motherboardInfo!.manufacturer),
            _buildInfoRow('芯片组', _motherboardInfo!.chipset),
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoSysCard(
          'BIOS信息',
          Icons.settings,
          [
            _buildInfoRow('BIOS版本', _motherboardInfo!.biosVersion),
            _buildInfoRow('发布日期', _motherboardInfo!.biosDate),
          ],
        ),
      ],
    );
  }

  Widget _buildGpuTab() {
    if (_gpus.isEmpty) {
      return const Center(child: Text('未检测到显卡'));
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
                _buildInfoRow('制造商', gpu.manufacturer),
                _buildInfoRow('显存', _formatBytes(gpu.memorySize)),
                _buildInfoRow('驱动版本', gpu.driverVersion),
                _buildInfoRow('当前温度',
                    gpu.temperature > 0 ? '${gpu.temperature.toStringAsFixed(1)}°C' : '不支持'),
                _buildInfoRow('使用率', '${gpu.usage.toStringAsFixed(1)}%'),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNetworkTab() {
    if (_networkAdapters.isEmpty) {
      return const Center(child: Text('未检测到网络适配器'));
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
                _buildInfoRow('制造商', adapter.manufacturer),
                _buildInfoRow('接口类型', adapter.interfaceType),
                _buildInfoRow('IP地址', adapter.ipAddress),
                _buildInfoRow('MAC地址', adapter.macAddress),
                _buildInfoRow('状态', adapter.status),
                _buildInfoRow('速度',
                    adapter.speed > 0 ? '${(adapter.speed / 1000000).toStringAsFixed(0)} Mbps' : '未知'),
                _buildInfoRow('驱动版本', adapter.driverVersion),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSoftwareTab() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: '已安装程序'),
              Tab(text: '系统服务'),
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
    return _programs.isEmpty
        ? const Center(child: Text('无程序数据'))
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
                      Text('版本: ${program.version}'),
                      Text('发行商: ${program.publisher}'),
                      Text('安装日期: ${program.installDate}'),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
  }

  Widget _buildServicesTab() {
    return _services.isEmpty
        ? const Center(child: Text('无服务数据'))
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
                          Text('状态: ${service.status}',
                              style: TextStyle(
                                  color: isRunning ? Colors.green : Colors.grey,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(width: 16),
                          Text('启动类型: ${service.startType}'),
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
