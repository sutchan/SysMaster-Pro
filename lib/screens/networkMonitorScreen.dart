import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/networkMonitorProvider.dart';

/// 文件名: networkMonitorScreen.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 网络监控界面，显示网络适配器信息、网络连接状态和网络流量统计

class NetworkMonitorScreen extends StatefulWidget {
  const NetworkMonitorScreen({Key? key}) : super(key: key);

  @override
  State<NetworkMonitorScreen> createState() => _NetworkMonitorScreenState();
}

class _NetworkMonitorScreenState extends State<NetworkMonitorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Timer _refreshTimer;
  bool _isMonitoring = false;
  List<Map<String, dynamic>> _networkHistory = [];
  final ScrollController _scrollController = ScrollController();

  // 网络状态变量
  bool _isConnected = false;
  String _connectionType = '未知';
  double _downloadSpeed = 0.0;
  double _uploadSpeed = 0.0;
  int _totalDownload = 0;
  int _totalUpload = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _initializeNetworkData();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _refreshTimer.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  // 初始化网络数据
  void _initializeNetworkData() {
    _updateNetworkData();
    setState(() {
      _isMonitoring = true;
    });
  }

  // 开始自动刷新
  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _updateNetworkData();
      }
    });
  }

  // 更新网络数据
  void _updateNetworkData() {
    final networkProvider =
        Provider.of<NetworkMonitorProvider>(context, listen: false);

    // 获取网络状态
    final status = networkProvider.getNetworkStatus();
    if (mounted) {
      setState(() {
        _isConnected = status['isConnected'] ?? false;
        _connectionType = status['connectionType'] ?? '未知';
      });
    }

    // 获取流量数据
    final trafficData = networkProvider.getTrafficData();
    if (mounted) {
      setState(() {
        _downloadSpeed = trafficData['downloadSpeed']?.toDouble() ?? 0.0;
        _uploadSpeed = trafficData['uploadSpeed']?.toDouble() ?? 0.0;
        _totalDownload = trafficData['totalDownload'] ?? 0;
        _totalUpload = trafficData['totalUpload'] ?? 0;

        // 添加到历史记录
        _networkHistory.add({
          'timestamp': DateTime.now(),
          'downloadSpeed': _downloadSpeed,
          'uploadSpeed': _uploadSpeed,
        });

        // 保持历史记录不超过20条
        if (_networkHistory.length > 20) {
          _networkHistory.removeAt(0);
        }
      });
    }
  }

  // 格式化网络速度
  String _formatNetworkSpeed(double speed) {
    if (speed < 1024) {
      return '${speed.toStringAsFixed(2)} B/s';
    } else if (speed < 1024 * 1024) {
      return '${(speed / 1024).toStringAsFixed(2)} KB/s';
    } else {
      return '${(speed / (1024 * 1024)).toStringAsFixed(2)} MB/s';
    }
  }

  // 格式化数据量
  String _formatDataAmount(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('网络监控'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: '状态', icon: Icon(Icons.info_outline)),
            Tab(text: '流量', icon: Icon(Icons.data_usage)),
            Tab(text: '连接', icon: Icon(Icons.settings_ethernet)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_isMonitoring ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              setState(() {
                _isMonitoring = !_isMonitoring;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _updateNetworkData,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStatusTab(),
          _buildTrafficTab(),
          _buildConnectionsTab(),
        ],
      ),
    );
  }

  // 构建状态标签页
  Widget _buildStatusTab() {
    return Consumer<NetworkMonitorProvider>(
      builder: (context, networkProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 网络状态卡片
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isConnected ? Icons.wifi : Icons.wifi_off,
                            color: _isConnected ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '网络状态',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _isConnected ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '连接状态: ${_isConnected ? '已连接' : '未连接'}',
                            style: const TextStyle(fontSize: 16),
                          ),
                          Text(
                            '连接类型: $_connectionType',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 网络适配器列表
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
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
                      if (networkProvider.networkInterfaces.isEmpty)
                        const Center(child: Text('未检测到任何网络适配器'))
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: networkProvider.networkInterfaces.length,
                          itemBuilder: (context, index) {
                            final adapter =
                                networkProvider.networkInterfaces[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(adapter['name'] ?? '未知适配器'),
                                subtitle: Text(
                                    'MAC: ${adapter['macAddress'] ?? '未知'}'),
                                trailing: adapter['isActive'] == true
                                    ? const Icon(Icons.check_circle,
                                        color: Colors.green)
                                    : const Icon(Icons.error,
                                        color: Colors.red),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // DNS 服务器
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DNS 服务器',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (networkProvider.dnsServers.isEmpty)
                        const Center(child: Text('未检测到 DNS 服务器'))
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: networkProvider.dnsServers.length,
                          itemBuilder: (context, index) {
                            final dns = networkProvider.dnsServers[index];
                            return ListTile(
                              title: Text(dns),
                              leading:
                                  const Icon(Icons.dns, color: Colors.blue),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 构建流量标签页
  Widget _buildTrafficTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 实时速度卡片
          Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '实时速度',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(Icons.download,
                              color: Colors.green, size: 40),
                          const SizedBox(height: 8),
                          Text(
                            _formatNetworkSpeed(_downloadSpeed),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('下载速度'),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(Icons.upload,
                              color: Colors.blue, size: 40),
                          const SizedBox(height: 8),
                          Text(
                            _formatNetworkSpeed(_uploadSpeed),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('上传速度'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 累计流量卡片
          Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '累计流量',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(Icons.cloud_download,
                              color: Colors.green, size: 40),
                          const SizedBox(height: 8),
                          Text(
                            _formatDataAmount(_totalDownload),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('总下载'),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(Icons.cloud_upload,
                              color: Colors.blue, size: 40),
                          const SizedBox(height: 8),
                          Text(
                            _formatDataAmount(_totalUpload),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('总上传'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 流量历史图表
          Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '流量历史',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: _networkHistory.isEmpty
                        ? const Center(child: Text('暂无历史数据'))
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _networkHistory.length,
                            itemBuilder: (context, index) {
                              final data = _networkHistory[index];
                              return Container(
                                width: 60,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      height: max(
                                        20,
                                        (data['downloadSpeed'] as double) /
                                            100 *
                                            150,
                                      ),
                                      width: 20,
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(4),
                                          topRight: Radius.circular(4),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      height: max(
                                        20,
                                        (data['uploadSpeed'] as double) /
                                            100 *
                                            150,
                                      ),
                                      width: 20,
                                      decoration: BoxDecoration(
                                        color: Colors.blue,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(4),
                                          topRight: Radius.circular(4),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${(data['timestamp'] as DateTime).minute}:${(data['timestamp'] as DateTime).second.toString().padLeft(2, '0')}',
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.circle, color: Colors.green, size: 12),
                          SizedBox(width: 4),
                          Text('下载'),
                        ],
                      ),
                      SizedBox(width: 16),
                      Row(
                        children: [
                          Icon(Icons.circle, color: Colors.blue, size: 12),
                          SizedBox(width: 4),
                          Text('上传'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 操作按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _totalDownload = 0;
                    _totalUpload = 0;
                    _networkHistory.clear();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('重置统计'),
              ),
              ElevatedButton(
                onPressed: () {
                  // TODO: 实现数据导出功能
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('功能开发中')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('导出数据'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 构建连接标签页
  Widget _buildConnectionsTab() {
    return Consumer<NetworkMonitorProvider>(
      builder: (context, networkProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 活动连接
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '活动连接',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (networkProvider.networkConnections.isEmpty)
                        const Center(child: Text('未检测到连接'))
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: networkProvider.networkConnections.length,
                          itemBuilder: (context, index) {
                            final connection =
                                networkProvider.networkConnections[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title:
                                    Text(connection['processName'] ?? '未知进程'),
                                subtitle: Text(
                                  '${connection['localAddress']}:${connection['localPort']} → ${connection['remoteAddress']}:${connection['remotePort']}',
                                ),
                                trailing: Text(connection['protocol'] ?? '未知'),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 网络适配器详细信息
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '网络适配器详细信息',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (networkProvider.networkInterfaces.isEmpty)
                        const Center(child: Text('未检测到任何网络适配器'))
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: networkProvider.networkInterfaces.length,
                          itemBuilder: (context, index) {
                            final adapter =
                                networkProvider.networkInterfaces[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          adapter['name'] ?? '未知适配器',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: adapter['isActive'] == true
                                                ? Colors.green
                                                : Colors.grey,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            adapter['isActive'] == true
                                                ? '已连接'
                                                : '未连接',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                        'MAC地址: ${adapter['macAddress'] ?? '未知'}'),
                                    Text(
                                        'IPv4地址: ${adapter['ipv4Address'] ?? '未知'}'),
                                    Text(
                                        'IPv6地址: ${adapter['ipv6Address'] ?? '未知'}'),
                                    Text('MTU: ${adapter['mtu'] ?? '未知'}'),
                                    Text('速率: ${adapter['speed'] ?? '未知'}'),
                                    Text('类型: ${adapter['type'] ?? '未知'}'),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
