// 文件: network_monitor_screen.dart
// 版本: 1.0.1
// 更新日期: 2025-12-29
// 作者: Sut
// 描述: 网络监控屏幕组件，实时监控网络速度和流量

import 'dart:async';
import 'package:flutter/material.dart';
import '../modules/network_monitor.dart';
import '../modules/log_manager.dart';
import '../models/network_monitor.dart';
import 'dart:math' as math;

class NetworkMonitorScreen extends StatefulWidget {
  const NetworkMonitorScreen({Key? key}) : super(key: key);

  @override
  NetworkMonitorScreenState createState() => NetworkMonitorScreenState();
}

class NetworkMonitorScreenState extends State<NetworkMonitorScreen> {
  final NetworkMonitorService _networkMonitor = NetworkMonitorService();
  final LogManager _logManager = LogManager();

  NetworkSpeed _currentSpeed = NetworkSpeed(
    uploadSpeed: 0,
    downloadSpeed: 0,
    timestamp: DateTime.now(),
    interfaceName: '',
  );

  List<NetworkConnection> _connections = [];
  List<NetworkAdapter> _adapters = [];
  List<PortOccupancy> _portOccupancies = [];

  bool _isMonitoring = false;
  bool _isLoading = true;
  String? _errorMessage;

  int _selectedTab = 0;
  final List<String> _tabs = ['实时速度', '连接列表', '端口占用', '网络适配器'];

  Timer? _monitorTimer;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  @override
  void dispose() {
    _monitorTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeService() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _loadNetworkData();
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = '初始化网络监控服务失败: $e';
      });
      await _logManager.logError('Failed to initialize network monitor: $e', 'NetworkMonitorScreen');
    }
  }

  Future<void> _loadNetworkData() async {
    try {
      final speed = await _networkMonitor.getNetworkSpeed();
      final connections = await _networkMonitor.getNetworkConnections();
      final adapters = await _networkMonitor.getNetworkAdapters();
      final occupancies = await _networkMonitor.getPortOccupancies();

      setState(() {
        _currentSpeed = speed;
        _connections = connections;
        _adapters = adapters;
        _portOccupancies = occupancies;
      });
    } catch (e) {
      await _logManager.logError('Failed to load network data: $e', 'NetworkMonitorScreen');
    }
  }

  void _startMonitoring() {
    if (_isMonitoring) return;

    setState(() {
      _isMonitoring = true;
    });

    _monitorTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      try {
        final speed = await _networkMonitor.getNetworkSpeed();
        setState(() {
          _currentSpeed = speed;
        });
      } catch (e) {
        await _logManager.logError('Failed to get network speed: $e', 'NetworkMonitorScreen');
      }
    });
  }

  void _stopMonitoring() {
    _monitorTimer?.cancel();
    setState(() {
      _isMonitoring = false;
    });
  }

  String _formatSpeed(double bytesPerSecond) {
    if (bytesPerSecond <= 0) return '0 B/s';

    const k = 1024.0;
    final units = ['B/s', 'KB/s', 'MB/s', 'GB/s'];
    final i = (math.log(bytesPerSecond.abs()) / math.log(k)).floor();

    return '${(bytesPerSecond.abs() / math.pow(k, i)).toStringAsFixed(2)} ${units[i]}';
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';

    const k = 1024;
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (math.log(bytes.abs().toDouble()) / math.log(k)).floor();

    return '${(bytes.abs() / math.pow(k, i)).toStringAsFixed(2)} ${units[i]}';
  }

  Widget _buildSpeedCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeedMonitor() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '实时网络速度',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: _isMonitoring ? _stopMonitoring : _startMonitoring,
                    icon: Icon(
                      _isMonitoring ? Icons.pause : Icons.play_arrow,
                    ),
                    tooltip: _isMonitoring ? '停止监控' : '开始监控',
                  ),
                  IconButton(
                    onPressed: () async {
                      await _loadNetworkData();
                    },
                    icon: const Icon(Icons.refresh),
                    tooltip: '刷新',
                  ),
                ],
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildSpeedCard(
                title: '下载速度',
                value: _formatSpeed(_currentSpeed.downloadSpeed),
                icon: Icons.arrow_downward,
                color: Colors.green,
              ),
            ),
            Expanded(
              child: _buildSpeedCard(
                title: '上传速度',
                value: _formatSpeed(_currentSpeed.uploadSpeed),
                icon: Icons.arrow_upward,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSpeedCard(
                title: '下载总量',
                value: _formatBytes(_currentSpeed.downloadSpeed.toInt()),
                icon: Icons.cloud_download,
                color: Colors.teal,
              ),
            ),
            Expanded(
              child: _buildSpeedCard(
                title: '上传总量',
                value: _formatBytes(_currentSpeed.uploadSpeed.toInt()),
                icon: Icons.cloud_upload,
                color: Colors.purple,
              ),
            ),
          ],
        ),
        if (_currentSpeed.interfaceName.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.wifi, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    '当前网络接口: ${_currentSpeed.interfaceName}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildConnectionsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '网络连接 (${_connections.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              TextButton(
                onPressed: () async {
                  final connections = await _networkMonitor.getNetworkConnections();
                  setState(() {
                    _connections = connections;
                  });
                },
                child: const Text('刷新'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _connections.isEmpty
              ? Center(
                  child: Text(
                    '暂无网络连接',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                )
              : ListView.builder(
                  itemCount: _connections.length,
                  itemBuilder: (context, index) {
                    final conn = _connections[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: Icon(
                          conn.state == 'ESTABLISHED'
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: conn.state == 'ESTABLISHED' ? Colors.green : Colors.grey,
                        ),
                        title: Text(conn.localAddress),
                        subtitle: Text('远程: ${conn.remoteAddress}'),
                        trailing: Text(
                          conn.protocol,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPortOccupanciesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '端口占用 (${_portOccupancies.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              TextButton(
                onPressed: () async {
                  final occupancies = await _networkMonitor.getPortOccupancies();
                  setState(() {
                    _portOccupancies = occupancies;
                  });
                },
                child: const Text('刷新'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _portOccupancies.isEmpty
              ? Center(
                  child: Text(
                    '暂无端口占用信息',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                )
              : ListView.builder(
                  itemCount: _portOccupancies.length,
                  itemBuilder: (context, index) {
                    final occ = _portOccupancies[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ExpansionTile(
                        title: Text('${occ.protocol} : ${occ.port}'),
                        subtitle: Text(occ.processName),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('进程ID: ${occ.processId}'),
                                Text('本地地址: ${occ.localAddress}'),
                                Text('占用时间: ${occ.occupyTime}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAdaptersList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '网络适配器 (${_adapters.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              TextButton(
                onPressed: () async {
                  final adapters = await _networkMonitor.getNetworkAdapters();
                  setState(() {
                    _adapters = adapters;
                  });
                },
                child: const Text('刷新'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _adapters.isEmpty
              ? Center(
                  child: Text(
                    '暂无网络适配器信息',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                )
              : ListView.builder(
                  itemCount: _adapters.length,
                  itemBuilder: (context, index) {
                    final adapter = _adapters[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ExpansionTile(
                        leading: Icon(
                          adapter.connectionState == 'Up' ? Icons.wifi : Icons.wifi_off,
                          color: adapter.connectionState == 'Up' ? Colors.green : Colors.red,
                        ),
                        title: Text(adapter.name),
                        subtitle: Text(adapter.ipAddresses.isNotEmpty ? adapter.ipAddresses[0] : '无IP地址'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('制造商: ${adapter.description}'),
                                Text('MAC地址: ${adapter.macAddress}'),
                                Text('速度: ${adapter.speed > 0 ? _formatBytes(adapter.speed) : '未知'}'),
                                Text('状态: ${adapter.connectionState}'),
                                if (adapter.ipAddresses.isNotEmpty)
                                  Text('IP地址: ${adapter.ipAddresses.join(', ')}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 2,
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _tabs.asMap().entries.map((entry) {
            final index = entry.key;
            final tab = entry.value;
            final isSelected = _selectedTab == index;
            return InkWell(
              onTap: () => setState(() {
                _selectedTab = index;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? Colors.blue : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    color: isSelected ? Colors.blue : Colors.grey[600],
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    if (_errorMessage == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: Colors.red[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(color: Colors.red[700]),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _errorMessage = null),
            icon: Icon(Icons.close, color: Colors.red[700]),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '网络监控',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              Row(
                children: [
                  if (!_isMonitoring)
                    IconButton(
                      onPressed: _startMonitoring,
                      icon: const Icon(Icons.play_arrow),
                      tooltip: '开始监控',
                    ),
                  if (_isMonitoring)
                    IconButton(
                      onPressed: _stopMonitoring,
                      icon: const Icon(Icons.pause),
                      tooltip: '停止监控',
                    ),
                  IconButton(
                    onPressed: () async {
                      await _loadNetworkData();
                    },
                    icon: const Icon(Icons.refresh),
                    tooltip: '刷新',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildErrorMessage(),
          _buildTabBar(),
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                _buildSpeedMonitor(),
                _buildConnectionsList(),
                _buildPortOccupanciesList(),
                _buildAdaptersList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
