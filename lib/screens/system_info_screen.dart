// 绯荤粺淇℃伅灞忓箷
// 鏂囦欢鐗堟湰: 1.0.0
// 鏇存柊鏃ユ湡: 2025-12-27 17:30
// 浣滆€? Sut
// 鍔熻兘: 灞曠ず绯荤粺璇︾粏淇℃伅锛屽寘鎷珻PU銆佸唴瀛樸€佺鐩樸€佷富鏉裤€佹樉鍗°€佺綉缁滈€傞厤鍣ㄧ瓑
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
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('鍔犺浇绯荤粺淇℃伅澶辫触: $e');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
        return '姝ｅ父';
      case 'warning':
        return '璀﹀憡';
      case 'high':
        return '杩囬珮';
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
      appBar: AppBar(
        title: const Text('绯荤粺淇℃伅'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '鍒锋柊',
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
            Tab(text: '姒傝'),
            Tab(text: 'CPU'),
            Tab(text: '鍐呭瓨'),
            Tab(text: '纾佺洏'),
            Tab(text: '涓绘澘'),
            Tab(text: '鏄惧崱'),
            Tab(text: '缃戠粶'),
            Tab(text: '杞欢'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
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
      return const Center(child: Text('鏆傛棤鏁版嵁'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildHealthStatusCard(),
        const SizedBox(height: 16),
        _buildInfoCard(
          '绯荤粺淇℃伅',
          Icons.computer,
          [
            _buildInfoRow('鎿嶄綔绯荤粺', _overview!.osName),
            _buildInfoRow('鐗堟湰', _overview!.osVersion),
            _buildInfoRow('鏋舵瀯', _overview!.architecture),
            _buildInfoRow('鏋勫缓鍙帮紝', _overview!.buildNumber),
            _buildInfoRow('璁＄畻鏈哄悕', _overview!.computerName),
            _buildInfoRow('褰撳墠鐢ㄦ埛', _overview!.currentUser),
            _buildInfoRow('杩愯鏃堕棿', _overview!.uptime),
            _buildInfoRow('璁惧绫诲瀷', _overview!.isLaptop ? '绗旇鏈數鑴帮紝' : '鍙板紡鏈帮紝'),
          ],
        ),
      ],
    );
  }

  Widget _buildHealthStatusCard() {
    if (_healthStatus == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.health_and_safety, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                const Text('绯荤粺鍋ュ悍鐘舵€?,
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
                _buildStatusIndicator('鍐呭瓨', _healthStatus!.memoryStatus),
                _buildStatusIndicator('纾佺洏', _healthStatus!.diskStatus),
                _buildStatusIndicator('缃戠粶', _healthStatus!.networkStatus),
              ],
            ),
            if (_healthStatus!.healthSuggestions.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              const Text('浼樺寲寤鸿', style: TextStyle(fontWeight: FontWeight.bold)),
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
      return const Center(child: Text('鏆傛棤鏁版嵁'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildInfoCard(
          '澶勭悊鍣ㄤ俊鎭?,
          Icons.memory,
          [
            _buildInfoRow('鍨嬪彿', _cpuInfo!.model),
            _buildInfoRow('鍒堕€犲晢', _cpuInfo!.manufacturer),
            _buildInfoRow('鏍稿績鏁?, '${_cpuInfo!.cores} 鏍?),
            _buildInfoRow('绾跨▼鏁?, '${_cpuInfo!.threads} 绾跨▼'),
            _buildInfoRow('鍩虹棰戠巼', '${_cpuInfo!.baseFrequency.toStringAsFixed(0)} MHz'),
            _buildInfoRow('鏈€澶ч鐜?, '${_cpuInfo!.maxFrequency.toStringAsFixed(0)} MHz'),
            _buildInfoRow('浜岀骇缂撳瓨', '${_cpuInfo!.cacheSize} KB'),
            _buildInfoRow('褰撳墠娓╁害', _cpuInfo!.temperature > 0 ? '${_cpuInfo!.temperature.toStringAsFixed(1)}掳C' : '涓嶆敮鎸?),
          ],
        ),
      ],
    );
  }

  Widget _buildMemoryTab() {
    if (_memoryInfo == null) {
      return const Center(child: Text('鏆傛棤鏁版嵁'));
    }

    final usedMemory = _memoryInfo!.totalMemory - _memoryInfo!.availableMemory;
    final usagePercent = _memoryInfo!.totalMemory > 0
        ? (usedMemory / _memoryInfo!.totalMemory) * 100
        : 0.0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.storage, color: Colors.blue),
                    SizedBox(width: 12),
                    Text('鍐呭瓨浣跨敤鎯呭喌',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: usagePercent.toInt(),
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
                    Expanded(
                      flex: (100 - usagePercent).toInt(),
                      child: Container(
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.green.shade200,
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('宸茬敤: ${_formatBytes(usedMemory)}'),
                    Text('鍙敤: ${_formatBytes(_memoryInfo!.availableMemory)}'),
                    Text('鎬昏: ${_formatBytes(_memoryInfo!.totalMemory)}'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildInfoCard(
          '鍐呭瓨璇︾粏淇℃伅',
          Icons.info,
          [
            _buildInfoRow('鍐呭瓨绫诲瀷', _memoryInfo!.memoryType),
            _buildInfoRow('鍐呭瓨棰戠巼', '${_memoryInfo!.frequency} MHz'),
            _buildInfoRow('鍐呭瓨妯″潡鏁?, '${_memoryInfo!.modulesCount} 涓?),
            _buildInfoRow('铏氭嫙鍐呭瓨鎬昏', _formatBytes(_memoryInfo!.virtualMemoryTotal)),
            _buildInfoRow('铏氭嫙鍐呭瓨鍙敤', _formatBytes(_memoryInfo!.virtualMemoryAvailable)),
          ],
        ),
      ],
    );
  }

  Widget _buildDiskTab() {
    if (_disks.isEmpty) {
      return const Center(child: Text('鏆傛棤鏁版嵁'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: _disks.map((disk) {
        final usagePercent = disk.totalSize > 0
            ? (disk.usedSize / disk.totalSize) * 100
            : 0.0;
        return Card(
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
                      '${disk.driveLetter} (${disk.name.isEmpty ? '鏈湴纾佺洏' : disk.name})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: usagePercent.toInt(),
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
                    Expanded(
                      flex: (100 - usagePercent).toInt(),
                      child: Container(
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.green.shade200,
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                        ),
                        child: Center(
                          child: Text(
                              '鍙敤 ${_formatBytes(disk.freeSize)}',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.green.shade900)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInfoRow('鏂囦欢绯荤粺', disk.fileSystem),
                _buildInfoRow('鎬诲閲?, _formatBytes(disk.totalSize)),
                _buildInfoRow('宸茬敤绌洪棿', _formatBytes(disk.usedSize)),
                _buildInfoRow('鍙敤绌洪棿', _formatBytes(disk.freeSize)),
                _buildInfoRow('纾佺洏鍨嬪彿', disk.model),
                _buildInfoRow('鍒堕€犲晢', disk.manufacturer),
                _buildInfoRow('鎺ュ彛绫诲瀷', disk.interfaceType),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMotherboardTab() {
    if (_motherboardInfo == null) {
      return const Center(child: Text('鏆傛棤鏁版嵁'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildInfoCard(
          '涓绘澘淇℃伅',
          Icons.developer_board,
          [
            _buildInfoRow('鍨嬪彿', _motherboardInfo!.model),
            _buildInfoRow('鍒堕€犲晢', _motherboardInfo!.manufacturer),
            _buildInfoRow('鑺墖缁帮紝', _motherboardInfo!.chipset),
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoCard(
          'BIOS淇℃伅',
          Icons.settings,
          [
            _buildInfoRow('BIOS鐗堟湰', _motherboardInfo!.biosVersion),
            _buildInfoRow('鍙戝竷鏃ユ湡', _motherboardInfo!.biosDate),
          ],
        ),
      ],
    );
  }

  Widget _buildGpuTab() {
    if (_gpus.isEmpty) {
      return const Center(child: Text('鏈娴嬪埌鏄惧崱'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: _gpus.map((gpu) {
        return Card(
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
                _buildInfoRow('鍒堕€犲晢', gpu.manufacturer),
                _buildInfoRow('鏄惧瓨', _formatBytes(gpu.memorySize)),
                _buildInfoRow('椹卞姩鐗堟湰', gpu.driverVersion),
                _buildInfoRow('褰撳墠娓╁害',
                    gpu.temperature > 0 ? '${gpu.temperature.toStringAsFixed(1)}掳C' : '涓嶆敮鎸帮紝'),
                _buildInfoRow('浣跨敤鐜帮紝', '${gpu.usage.toStringAsFixed(1)}%'),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNetworkTab() {
    if (_networkAdapters.isEmpty) {
      return const Center(child: Text('鏈娴嬪埌缃戠粶閫傞厤鍣帮紝'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: _networkAdapters.map((adapter) {
        return Card(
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
                _buildInfoRow('鍒堕€犲晢', adapter.manufacturer),
                _buildInfoRow('鎺ュ彛绫诲瀷', adapter.interfaceType),
                _buildInfoRow('IP鍦板潃', adapter.ipAddress),
                _buildInfoRow('MAC鍦板潃', adapter.macAddress),
                _buildInfoRow('鐘舵€帮紝', adapter.status),
                _buildInfoRow('閫熷害',
                    adapter.speed > 0 ? '${(adapter.speed / 1000000).toStringAsFixed(0)} Mbps' : '鏈煡'),
                _buildInfoRow('椹卞姩鐗堟湰', adapter.driverVersion),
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
              Tab(text: '宸插畨瑁呯▼搴?),
              Tab(text: '绯荤粺鏈嶅姟'),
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
        ? const Center(child: Text('鏆傛棤绋嬪簭鏁版嵁'))
        : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _programs.length,
            itemBuilder: (context, index) {
              final program = _programs[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.apps, color: Colors.blue),
                  title: Text(program.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('鐗堟湰: ${program.version}'),
                      Text('鍙戣鍟? ${program.publisher}'),
                      Text('瀹夎鏃ユ湡: ${program.installDate}'),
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
        ? const Center(child: Text('鏆傛棤鏈嶅姟鏁版嵁'))
        : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _services.length,
            itemBuilder: (context, index) {
              final service = _services[index];
              final isRunning = service.status.toLowerCase() == 'running';
              return Card(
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
                          Text('鐘舵€? ${service.status}',
                              style: TextStyle(
                                  color: isRunning ? Colors.green : Colors.grey,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(width: 16),
                          Text('鍚姩绫诲瀷: ${service.startType}'),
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

  Widget _buildInfoCard(String title, IconData icon, List<Widget> rows) {
    return Card(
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

