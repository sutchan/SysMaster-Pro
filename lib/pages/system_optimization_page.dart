/// 文件名: system_optimization_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 系统优化页面，提供系统优化功能
/// 作者: Sut

import 'package:flutter/material.dart';
import '../services/system_optimizer_service.dart';
import '../services/system_info_service.dart';
import '../models/system_optimization.dart';

class SystemOptimizationPage extends StatefulWidget {
  const SystemOptimizationPage({Key? key}) : super(key: key);

  @override
  State<SystemOptimizationPage> createState() => _SystemOptimizationPageState();
}

class _SystemOptimizationPageState extends State<SystemOptimizationPage> {
  final SystemOptimizerService _optimizerService = SystemOptimizerService();
  int _currentTabIndex = 0;
  bool _isLoading = false;
  bool _isRefreshing = false;
  String _optimizationResult = '';
  
  // 标签页标题
  final List<String> _tabTitles = [
    '启动项优化',
    '服务优化',
    '网络优化',
    '磁盘优化',
    '系统设置优化',
  ];
  
  // 启动项列表
  List<StartupItem> _startupItems = [];
  // 服务列表
  List<ServiceItem> _services = [];
  // 网络信息
  NetworkInfo? _networkInfo;
  // 磁盘列表
  List<DiskInfo> _disks = [];
  // 系统设置
  SystemSettings? _systemSettings;
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  /// 加载数据
  Future<void> _loadData() async {
    setState(() {
      _isRefreshing = true;
    });
    
    try {
      // 并行加载所有数据
      await Future.wait([
        _loadStartupItems(),
        _loadServices(),
        _loadNetworkInfo(),
        _loadDisks(),
        _loadSystemSettings(),
      ]);
    } catch (e) {
      debugPrint('加载数据失败: $e');
    } finally {
      setState(() {
        _isRefreshing = false;
      });
    }
  }
  
  /// 加载启动项数据
  Future<void> _loadStartupItems() async {
    try {
      final items = await _optimizerService.getStartupItems();
      setState(() {
        _startupItems = items;
      });
    } catch (e) {
      debugPrint('加载启动项失败: $e');
    }
  }
  
  /// 加载服务数据
  Future<void> _loadServices() async {
    try {
      final services = await _optimizerService.getServices();
      setState(() {
        _services = services;
      });
    } catch (e) {
      debugPrint('加载服务失败: $e');
    }
  }
  
  /// 加载网络信息
  Future<void> _loadNetworkInfo() async {
    try {
      final networkInfo = await _optimizerService.getNetworkInfo();
      setState(() {
        _networkInfo = networkInfo;
      });
    } catch (e) {
      debugPrint('加载网络信息失败: $e');
    }
  }
  
  /// 加载磁盘数据
  Future<void> _loadDisks() async {
    try {
      final systemInfoService = SystemInfoService();
      final disks = await systemInfoService.getDisks();
      setState(() {
        _disks = disks;
      });
    } catch (e) {
      debugPrint('加载磁盘信息失败: $e');
    }
  }
  
  /// 加载系统设置
  Future<void> _loadSystemSettings() async {
    try {
      final settings = await _optimizerService.getSystemSettings();
      setState(() {
        _systemSettings = settings;
      });
    } catch (e) {
      debugPrint('加载系统设置失败: $e');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('系统优化'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _refreshData();
            },
            tooltip: '刷新数据',
          ),
        ],
      ),
      body: Column(
        children: [
          // 标签栏
          Container(
            color: Theme.of(context).primaryColor,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_tabTitles.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        _tabTitles[index],
                        style: TextStyle(
                          color: _currentTabIndex == index 
                              ? Theme.of(context).primaryColor
                              : Colors.white,
                        ),
                      ),
                      selected: _currentTabIndex == index,
                      selectedColor: Colors.white,
                      backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.8),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _currentTabIndex = index;
                          });
                        }
                      },
                    ),
                  );
                }),
              ),
            ),
          ),
          
          // 优化结果提示
          if (_optimizationResult.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(8.0),
              color: Colors.green.withValues(alpha: 0.1),
              child: Text(
                _optimizationResult,
                style: const TextStyle(color: Colors.green),
                textAlign: TextAlign.center,
              ),
            ),
          
          // 主要内容区域
          Expanded(
            child: _buildTabContent(),
          ),
          
          // 底部操作栏
          _buildBottomActionBar(),
        ],
      ),
    );
  }
  
  /// 构建标签页内容
  Widget _buildTabContent() {
    switch (_currentTabIndex) {
      case 0:
        return _buildStartupItemsTab();
      case 1:
        return _buildServicesTab();
      case 2:
        return _buildNetworkTab();
      case 3:
        return _buildDiskTab();
      case 4:
        return _buildSystemSettingsTab();
      default:
        return const Center(child: Text('未知标签页'));
    }
  }
  
  /// 构建启动项优化标签页
  Widget _buildStartupItemsTab() {
    if (_isRefreshing && _startupItems.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return RefreshIndicator(
      onRefresh: _loadStartupItems,
      child: ListView.builder(
        itemCount: _startupItems.length,
        itemBuilder: (context, index) {
          final item = _startupItems[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.path,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: item.isEnabled,
                        onChanged: (value) {
                          _toggleStartupItem(item, value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Chip(
                        label: Text(
                          item.type,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: Colors.blue.withOpacity(0.2),
                        labelStyle: TextStyle(color: Colors.blue[700]),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(
                          '评分: ${item.score}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: _getScoreColor(item.score).withOpacity(0.2),
                        labelStyle: TextStyle(color: _getScoreColor(item.score)),
                      ),
                    ],
                  ),
                  if (item.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.description!, 
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '大小: ${_formatFileSize(item.size)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '创建时间: ${item.createTime?.toString().substring(0, 19) ?? '未知'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  
  /// 构建服务优化标签页
  Widget _buildServicesTab() {
    if (_isRefreshing && _services.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return RefreshIndicator(
      onRefresh: _loadServices,
      child: ListView.builder(
        itemCount: _services.length,
        itemBuilder: (context, index) {
          final service = _services[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.displayName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              service.name,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Chip(
                        label: Text(
                          _getServiceStatusText(service.status),
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: _getServiceStatusColor(service.status).withOpacity(0.2),
                        labelStyle: TextStyle(color: _getServiceStatusColor(service.status)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (service.description != null) ...[
                    Text(
                      service.description!, 
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Chip(
                        label: Text(
                          _getStartupTypeText(service.startupType),
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: Colors.green.withOpacity(0.2),
                        labelStyle: TextStyle(color: Colors.green[700]),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(
                          '评分: ${service.score}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: _getScoreColor(service.score).withOpacity(0.2),
                        labelStyle: TextStyle(color: _getScoreColor(service.score)),
                      ),
                    ],
                  ),
                  if (service.path != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      service.path!, 
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  
  /// 构建网络优化标签页
  Widget _buildNetworkTab() {
    if (_isRefreshing && _networkInfo == null) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_networkInfo == null) {
      return const Center(child: Text('无法获取网络信息'));
    }
    
    return RefreshIndicator(
      onRefresh: _loadNetworkInfo,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '网络状态',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildNetworkMetricCard(
                          '连接状态',
                          _networkInfo!.isConnected ? '已连接' : '未连接',
                          _networkInfo!.isConnected ? Colors.green : Colors.red,
                        ),
                        _buildNetworkMetricCard(
                          '网络类型',
                          _networkInfo!.networkType,
                          Colors.blue,
                        ),
                        _buildNetworkMetricCard(
                          '网络评分',
                          '${_networkInfo!.score}',
                          _getScoreColor(_networkInfo!.score),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildNetworkMetricCard(
                          '下载速度',
                          '${_networkInfo!.downloadSpeed.toStringAsFixed(1)} KB/s',
                          Colors.green,
                        ),
                        _buildNetworkMetricCard(
                          '上传速度',
                          '${_networkInfo!.uploadSpeed.toStringAsFixed(1)} KB/s',
                          Colors.blue,
                        ),
                        _buildNetworkMetricCard(
                          '延迟',
                          '${_networkInfo!.latency} ms',
                          Colors.orange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '网络适配器',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final adapter in _networkInfo!.adapters) ...[
                      ListTile(
                        title: Text(adapter.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(adapter.description),
                            Text('MAC地址: ${adapter.macAddress}'),
                            Text('连接速度: ${adapter.speed} Mbps'),
                            Text('状态: ${adapter.isEnabled ? '已启用' : '已禁用'}'),
                            if (adapter.ipAddresses.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              const Text('IP地址:'),
                              for (final ip in adapter.ipAddresses) ...[
                                Text('  - $ip'),
                              ],
                            ],
                          ],
                        ),
                        trailing: Switch(
                          value: adapter.isEnabled,
                          onChanged: (value) {
                            _toggleNetworkAdapter(adapter, value);
                          },
                        ),
                      ),
                      const Divider(),
                    ],
                  ],
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _testNetworkSpeed,
              icon: const Icon(Icons.speed),
              label: const Text('测试网络速度'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建磁盘优化标签页
  Widget _buildDiskTab() {
    if (_isRefreshing && _disks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return RefreshIndicator(
      onRefresh: _loadDisks,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '磁盘列表',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            for (final disk in _disks) ...[
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${disk.driveLetter} ${disk.name}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${disk.fileSystem}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // 磁盘使用率进度条
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('使用率'),
                              Text('${disk.usagePercent.toStringAsFixed(1)}%'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: disk.usagePercent / 100,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              disk.usagePercent > 80 ? Colors.red : 
                              disk.usagePercent > 60 ? Colors.orange : Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // 磁盘大小信息
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildDiskMetric('总大小', disk.totalSize),
                          _buildDiskMetric('已用', disk.usedSize),
                          _buildDiskMetric('可用', disk.freeSize),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // 磁盘操作按钮
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _defragmentDisk(disk);
                              },
                              icon: const Icon(Icons.merge_type),
                              label: const Text('碎片整理'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _checkDisk(disk);
                              },
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('检查修复'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  /// 构建系统设置优化标签页
  Widget _buildSystemSettingsTab() {
    if (_isRefreshing && _systemSettings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_systemSettings == null) {
      return const Center(child: Text('无法获取系统设置'));
    }
    
    return RefreshIndicator(
      onRefresh: _loadSystemSettings,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 视觉效果设置
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '视觉效果设置',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('启用视觉效果'),
                        Switch(
                          value: _systemSettings!.visualEffects.enabled,
                          onChanged: (value) {
                            _toggleVisualEffects(value);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      title: const Text('视觉效果级别'),
                      subtitle: Text(_getVisualEffectsLevelText(_systemSettings!.visualEffects.level)),
                    ),
                    SwitchListTile(
                      title: const Text('窗口动画'),
                      value: _systemSettings!.visualEffects.windowAnimations,
                      onChanged: (value) {
                        _toggleWindowAnimations(value);
                      },
                    ),
                    SwitchListTile(
                      title: const Text('桌面组合'),
                      value: _systemSettings!.visualEffects.desktopComposition,
                      onChanged: (value) {
                        _toggleDesktopComposition(value);
                      },
                    ),
                    SwitchListTile(
                      title: const Text('任务栏动画'),
                      value: _systemSettings!.visualEffects.taskbarAnimations,
                      onChanged: (value) {
                        _toggleTaskbarAnimations(value);
                      },
                    ),
                    SwitchListTile(
                      title: const Text('平滑滚动'),
                      value: _systemSettings!.visualEffects.smoothScrolling,
                      onChanged: (value) {
                        _toggleSmoothScrolling(value);
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            // 电源设置
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '电源设置',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('当前电源计划:'),
                    DropdownButtonFormField<String>(
                      value: _systemSettings!.powerSettings.currentPlan,
                      onChanged: (value) {
                        _changePowerPlan(value!);
                      },
                      items: _systemSettings!.powerSettings.plans.map((plan) {
                        return DropdownMenuItem(
                          value: plan.id,
                          child: Text(plan.name),
                        );
                      }).toList(),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('启用节能模式'),
                      value: _systemSettings!.powerSettings.energySaverEnabled,
                      onChanged: (value) {
                        _toggleEnergySaver(value);
                      },
                    ),
                    ListTile(
                      title: const Text('显示器超时时间'),
                      subtitle: Text('${_systemSettings!.powerSettings.displayTimeout} 分钟'),
                    ),
                    ListTile(
                      title: const Text('硬盘超时时间'),
                      subtitle: Text('${_systemSettings!.powerSettings.hardDiskTimeout} 分钟'),
                    ),
                    ListTile(
                      title: const Text('睡眠超时时间'),
                      subtitle: Text('${_systemSettings!.powerSettings.sleepTimeout} 分钟'),
                    ),
                  ],
                ),
              ),
            ),
            
            // 虚拟内存设置
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '虚拟内存设置',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('自动管理分页文件大小'),
                      value: _systemSettings!.virtualMemory.automaticallyManage,
                      onChanged: (value) {
                        _toggleAutomaticVirtualMemory(value);
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '总大小: ${_formatFileSize(_systemSettings!.virtualMemory.totalSize * 1024 * 1024)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('分页文件设置:'),
                    for (final entry in _systemSettings!.virtualMemory.pageFiles.entries) ...[
                      ListTile(
                        title: Text(entry.key),
                        subtitle: Text(
                          '初始大小: ${entry.value.initialSize} MB, 最大大小: ${entry.value.maximumSize} MB'
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            // 系统更新设置
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '系统更新设置',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('自动检查更新'),
                      value: _systemSettings!.systemUpdates.automaticallyCheckForUpdates,
                      onChanged: (value) {
                        _toggleAutomaticUpdates(value);
                      },
                    ),
                    ListTile(
                      title: const Text('更新安装选项'),
                      subtitle: Text(_getUpdateInstallationOptionText(_systemSettings!.systemUpdates.installationOption)),
                    ),
                    ListTile(
                      title: const Text('更新检查频率'),
                      subtitle: Text('${_systemSettings!.systemUpdates.checkFrequency} 天'),
                    ),
                    SwitchListTile(
                      title: const Text('下载更新'),
                      value: _systemSettings!.systemUpdates.downloadUpdates,
                      onChanged: (value) {
                        _toggleDownloadUpdates(value);
                      },
                    ),
                    SwitchListTile(
                      title: const Text('包含推荐更新'),
                      value: _systemSettings!.systemUpdates.includeRecommendedUpdates,
                      onChanged: (value) {
                        _toggleIncludeRecommendedUpdates(value);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建底部操作栏
  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(top: BorderSide(color: Colors.grey.withValues(alpha: 0.2))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _optimizeCurrentTab,
            icon: _isLoading 
                ? const SizedBox(
                    width: 16, 
                    height: 16, 
                    child: CircularProgressIndicator(strokeWidth: 2)
                  ) 
                : const Icon(Icons.auto_awesome),
            label: const Text('优化'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
            ),
          ),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _restoreOptimization,
            icon: const Icon(Icons.restore),
            label: const Text('恢复'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
  
  /// 优化当前标签页
  Future<void> _optimizeCurrentTab() async {
    setState(() {
      _isLoading = true;
      _optimizationResult = '';
    });
    
    try {
      OptimizationResult result;
      switch (_currentTabIndex) {
        case 0:
          // 优化启动项
          final startupItems = await _optimizerService.getStartupItems();
          result = await _optimizerService.optimizeStartupItems(startupItems);
          break;
        case 1:
          // 优化服务
          final services = await _optimizerService.getServices();
          result = await _optimizerService.optimizeServices(services);
          break;
        case 2:
          // 优化网络设置
          result = await _optimizerService.optimizeNetworkSettings();
          break;
        case 3:
          // 优化磁盘
          result = await _optimizerService.optimizeDisk('C:');
          break;
        case 4:
          // 优化系统设置
          result = await _optimizerService.optimizeSystemSettings([
            SettingCategory.visualEffects,
            SettingCategory.powerSettings,
            SettingCategory.virtualMemory,
            SettingCategory.systemUpdates,
          ]);
          break;
        default:
          throw Exception('未知的标签页索引');
      }
      
      setState(() {
        _optimizationResult = '${result.message}，性能评分从 ${result.beforeScore} 提升到 ${result.afterScore}';
      });
    } catch (e) {
      setState(() {
        _optimizationResult = '优化失败: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  /// 恢复优化
  Future<void> _restoreOptimization() async {
    setState(() {
      _isLoading = true;
      _optimizationResult = '';
    });
    
    try {
      // 模拟恢复优化
      await Future.delayed(const Duration(seconds: 2));
      
      setState(() {
        _optimizationResult = '优化恢复成功';
      });
    } catch (e) {
      setState(() {
        _optimizationResult = '恢复失败: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  /// 刷新数据
  void _refreshData() {
    _loadData();
  }
  
  /// 格式化文件大小
  String _formatFileSize(int? size) {
    if (size == null) return '未知';
    if (size < 1024) {
      return '$size B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    } else if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
  
  /// 根据评分获取颜色
  Color _getScoreColor(int score) {
    if (score >= 80) {
      return Colors.green;
    } else if (score >= 60) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }
  
  /// 获取服务状态文本
  String _getServiceStatusText(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.running:
        return '运行中';
      case ServiceStatus.stopped:
        return '已停止';
      case ServiceStatus.paused:
        return '已暂停';
      case ServiceStatus.starting:
        return '启动中';
      case ServiceStatus.stopping:
        return '停止中';
      default:
        return '未知';
    }
  }
  
  /// 获取服务状态颜色
  Color _getServiceStatusColor(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.running:
        return Colors.green;
      case ServiceStatus.stopped:
        return Colors.red;
      case ServiceStatus.paused:
        return Colors.orange;
      case ServiceStatus.starting:
        return Colors.blue;
      case ServiceStatus.stopping:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
  
  /// 获取启动类型文本
  String _getStartupTypeText(ServiceStartupType type) {
    switch (type) {
      case ServiceStartupType.automatic:
        return '自动';
      case ServiceStartupType.manual:
        return '手动';
      case ServiceStartupType.disabled:
        return '禁用';
      case ServiceStartupType.delayedAutomatic:
        return '自动(延迟)';
      default:
        return '未知';
    }
  }
  
  /// 构建网络指标卡片
  Widget _buildNetworkMetricCard(String title, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 获取视觉效果级别文本
  String _getVisualEffectsLevelText(VisualEffectsLevel level) {
    switch (level) {
      case VisualEffectsLevel.none:
        return '无';
      case VisualEffectsLevel.minimal:
        return '最小';
      case VisualEffectsLevel.medium:
        return '中等';
      case VisualEffectsLevel.full:
        return '完整';
      default:
        return '未知';
    }
  }
  
  /// 获取更新安装选项文本
  String _getUpdateInstallationOptionText(UpdateInstallationOption option) {
    switch (option) {
      case UpdateInstallationOption.automatic:
        return '自动安装';
      case UpdateInstallationOption.downloadOnly:
        return '仅下载';
      case UpdateInstallationOption.notifyOnly:
        return '仅通知';
      case UpdateInstallationOption.never:
        return '从不';
      default:
        return '未知';
    }
  }
  
  /// 切换启动项状态
  void _toggleStartupItem(StartupItem item, bool value) {
    // 这里可以添加切换启动项状态的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} ${value ? '已启用' : '已禁用'}'),
      ),
    );
  }
  
  /// 切换网络适配器状态
  void _toggleNetworkAdapter(NetworkAdapter adapter, bool value) {
    // 这里可以添加切换网络适配器状态的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${adapter.name} ${value ? '已启用' : '已禁用'}'),
      ),
    );
  }
  
  /// 测试网络速度
  void _testNetworkSpeed() {
    // 这里可以添加测试网络速度的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('开始测试网络速度...'),
      ),
    );
  }
  
  /// 切换视觉效果
  void _toggleVisualEffects(bool value) {
    // 这里可以添加切换视觉效果的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('视觉效果已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 切换窗口动画
  void _toggleWindowAnimations(bool value) {
    // 这里可以添加切换窗口动画的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('窗口动画已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 切换桌面组合
  void _toggleDesktopComposition(bool value) {
    // 这里可以添加切换桌面组合的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('桌面组合已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 切换任务栏动画
  void _toggleTaskbarAnimations(bool value) {
    // 这里可以添加切换任务栏动画的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('任务栏动画已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 切换平滑滚动
  void _toggleSmoothScrolling(bool value) {
    // 这里可以添加切换平滑滚动的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('平滑滚动已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 切换电源计划
  void _changePowerPlan(String planId) {
    // 这里可以添加切换电源计划的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('电源计划已更改'),
      ),
    );
  }
  
  /// 切换节能模式
  void _toggleEnergySaver(bool value) {
    // 这里可以添加切换节能模式的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('节能模式已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 切换自动管理虚拟内存
  void _toggleAutomaticVirtualMemory(bool value) {
    // 这里可以添加切换自动管理虚拟内存的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('自动管理分页文件大小已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 切换自动更新
  void _toggleAutomaticUpdates(bool value) {
    // 这里可以添加切换自动更新的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('自动检查更新已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 切换下载更新
  void _toggleDownloadUpdates(bool value) {
    // 这里可以添加切换下载更新的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('自动下载更新已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 切换包含推荐更新
  void _toggleIncludeRecommendedUpdates(bool value) {
    // 这里可以添加切换包含推荐更新的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('包含推荐更新已${value ? '启用' : '禁用'}'),
      ),
    );
  }
  
  /// 构建磁盘指标卡片
  Widget _buildDiskMetric(String title, int size) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _formatFileSize(size),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
  
  /// 磁盘碎片整理
  void _defragmentDisk(DiskInfo disk) {
    // 这里可以添加磁盘碎片整理的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('开始对 ${disk.driveLetter} 进行碎片整理...'),
      ),
    );
  }
  
  /// 磁盘检查修复
  void _checkDisk(DiskInfo disk) {
    // 这里可以添加磁盘检查修复的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('开始对 ${disk.driveLetter} 进行检查修复...'),
      ),
    );
  }
}
