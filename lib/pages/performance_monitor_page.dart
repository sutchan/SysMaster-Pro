/// 文件名: performance_monitor_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 性能监控页面，展示系统性能数据
/// 作者: Sut

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../services/performance_monitor_service.dart';
import '../models/performance_data.dart';
import '../widgets/chart_widget.dart';

/// 性能监控页面
class PerformanceMonitorPage extends StatefulWidget {
  const PerformanceMonitorPage({Key? key}) : super(key: key);

  @override
  State<PerformanceMonitorPage> createState() => _PerformanceMonitorPageState();
}

class _PerformanceMonitorPageState extends State<PerformanceMonitorPage> {
  /// 性能监控服务实例
  final PerformanceMonitorService _performanceService = PerformanceMonitorService();
  
  /// 性能数据
  PerformanceData? _performanceData;
  
  /// 是否正在监控
  bool _isMonitoring = false;
  
  /// 收集间隔(毫秒)
  int _interval = 1000;
  
  /// CPU使用率历史数据
  List<double> _cpuHistory = List.generate(60, (_) => 0.0);
  
  /// 内存使用率历史数据
  List<double> _memoryHistory = List.generate(60, (_) => 0.0);
  
  /// 磁盘使用率历史数据
  Map<String, List<double>> _diskHistory = {};
  
  /// 网络下载速度历史数据
  Map<String, List<double>> _networkDownloadHistory = {};
  
  /// 网络上传速度历史数据
  Map<String, List<double>> _networkUploadHistory = {};
  
  @override
  void initState() {
    super.initState();
    _startMonitoring();
  }
  
  @override
  void dispose() {
    _stopMonitoring();
    super.dispose();
  }
  
  /// 开始监控
  void _startMonitoring() {
    if (_isMonitoring) return;
    
    _performanceService.startMonitoring(
      interval: _interval,
      onPerformanceData: (data) {
        setState(() {
          _performanceData = data;
          _updateHistoryData(data);
        });
      },
    );
    
    setState(() {
      _isMonitoring = true;
    });
  }
  
  /// 停止监控
  void _stopMonitoring() {
    if (!_isMonitoring) return;
    
    _performanceService.stopMonitoring();
    
    setState(() {
      _isMonitoring = false;
    });
  }
  
  /// 更新历史数据
  void _updateHistoryData(PerformanceData data) {
    // 更新CPU历史数据
    _cpuHistory.removeAt(0);
    _cpuHistory.add(data.cpu.usage);
    
    // 更新内存历史数据
    _memoryHistory.removeAt(0);
    _memoryHistory.add(data.memory.usagePercentage);
    
    // 更新磁盘历史数据
    for (var disk in data.disks) {
      if (!_diskHistory.containsKey(disk.path)) {
        _diskHistory[disk.path] = List.generate(60, (_) => 0.0);
      }
      _diskHistory[disk.path]!.removeAt(0);
      _diskHistory[disk.path]!.add(disk.usagePercentage);
    }
    
    // 更新网络历史数据
    for (var network in data.networks) {
      if (!_networkDownloadHistory.containsKey(network.interfaceName)) {
        _networkDownloadHistory[network.interfaceName] = List.generate(60, (_) => 0.0);
        _networkUploadHistory[network.interfaceName] = List.generate(60, (_) => 0.0);
      }
      _networkDownloadHistory[network.interfaceName]!.removeAt(0);
      _networkDownloadHistory[network.interfaceName]!.add(network.downloadSpeed / (1024 * 1024)); // MB/s
      
      _networkUploadHistory[network.interfaceName]!.removeAt(0);
      _networkUploadHistory[network.interfaceName]!.add(network.uploadSpeed / (1024 * 1024)); // MB/s
    }
  }
  
  /// 格式化字节数
  String _formatBytes(num bytes) {
    final double bytesDouble = bytes.toDouble();
    if (bytesDouble <= 0) return "0 B";
    const List<String> units = ["B", "KB", "MB", "GB", "TB"];
    int i = (bytesDouble == 0 ? 0 : (bytesDouble.abs() / 1024).floor());
    return "${(bytesDouble / (1024 * i)).toStringAsFixed(2)} ${units[i]}";
  }
  
  /// 格式化速度
  String _formatSpeed(num bytesPerSecond) {
    final double bytesDouble = bytesPerSecond.toDouble();
    if (bytesDouble <= 0) return "0 B/s";
    const List<String> units = ["B/s", "KB/s", "MB/s", "GB/s"];
    int i = (bytesDouble == 0 ? 0 : (bytesDouble.abs() / 1024).floor());
    return "${(bytesDouble / (1024 * i)).toStringAsFixed(2)} ${units[i]}";
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('性能监控'),
        actions: [
          IconButton(
            icon: Icon(_isMonitoring ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              if (_isMonitoring) {
                _stopMonitoring();
              } else {
                _startMonitoring();
              }
            },
            tooltip: _isMonitoring ? '暂停监控' : '开始监控',
          ),
        ],
      ),
      body: _performanceData == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CPU监控卡片
                  _buildCpuCard(),
                  const SizedBox(height: 16.0),
                  
                  // 内存监控卡片
                  _buildMemoryCard(),
                  const SizedBox(height: 16.0),
                  
                  // 磁盘监控卡片
                  _buildDiskCard(),
                  const SizedBox(height: 16.0),
                  
                  // 网络监控卡片
                  _buildNetworkCard(),
                ],
              ),
            ),
    );
  }
  
  /// 构建CPU监控卡片
  Widget _buildCpuCard() {
    if (_performanceData == null) return const SizedBox();
    
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CPU监控',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            
            // CPU使用率图表
            SizedBox(
              height: 200.0,
              child: ChartWidget(
                data: _cpuHistory,
                title: 'CPU使用率',
                yAxisLabel: '使用率(%)',
                minY: 0,
                maxY: 100,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // CPU基本信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '总使用率: ${_performanceData!.cpu.usage.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 16.0),
                    ),
                    Text(
                      '温度: ${_performanceData!.cpu.temperature.toStringAsFixed(1)}°C',
                      style: const TextStyle(fontSize: 16.0),
                    ),
                  ],
                ),
                
                // 核心使用率
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(_performanceData!.cpu.coreUsages.length, (index) {
                    return Text(
                      '核心${index + 1}: ${_performanceData!.cpu.coreUsages[index].toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 14.0),
                    );
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建内存监控卡片
  Widget _buildMemoryCard() {
    if (_performanceData == null) return const SizedBox();
    
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '内存监控',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            
            // 内存使用率图表
            SizedBox(
              height: 200.0,
              child: ChartWidget(
                data: _memoryHistory,
                title: '内存使用率',
                yAxisLabel: '使用率(%)',
                minY: 0,
                maxY: 100,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // 内存基本信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '总使用率: ${_performanceData!.memory.usagePercentage.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 16.0),
                    ),
                    Text(
                      '已使用: ${_formatBytes(_performanceData!.memory.used)} / ${_formatBytes(_performanceData!.memory.total)}',
                      style: const TextStyle(fontSize: 16.0),
                    ),
                  ],
                ),
                
                // 虚拟内存信息
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '虚拟内存: ${_formatBytes(_performanceData!.memory.virtualUsed)} / ${_formatBytes(_performanceData!.memory.virtualTotal)}',
                      style: const TextStyle(fontSize: 16.0),
                    ),
                    Text(
                      '可用物理内存: ${_formatBytes(_performanceData!.memory.available)}',
                      style: const TextStyle(fontSize: 16.0),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建磁盘监控卡片
  Widget _buildDiskCard() {
    if (_performanceData == null || _performanceData!.disks.isEmpty) return const SizedBox();
    
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '磁盘监控',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            
            // 磁盘列表
            Column(
              children: _performanceData!.disks.map((disk) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${disk.name} (${disk.path})',
                        style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8.0),
                      
                      // 磁盘使用率图表
                      SizedBox(
                        height: 150.0,
                        child: ChartWidget(
                          data: _diskHistory[disk.path] ?? List.generate(60, (_) => 0.0),
                          title: '使用率',
                          yAxisLabel: '使用率(%)',
                          minY: 0,
                          maxY: 100,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      
                      // 磁盘基本信息
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '使用率: ${disk.usagePercentage.toStringAsFixed(1)}%',
                            style: const TextStyle(fontSize: 14.0),
                          ),
                          Text(
                            '已使用: ${_formatBytes(disk.used)} / ${_formatBytes(disk.total)}',
                            style: const TextStyle(fontSize: 14.0),
                          ),
                          Text(
                            '读写速度: ${_formatSpeed(disk.readSpeed)} / ${_formatSpeed(disk.writeSpeed)}',
                            style: const TextStyle(fontSize: 14.0),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建网络监控卡片
  Widget _buildNetworkCard() {
    if (_performanceData == null || _performanceData!.networks.isEmpty) return const SizedBox();
    
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '网络监控',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            
            // 网络接口列表
            Column(
              children: _performanceData!.networks.map((network) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${network.interfaceName} (${network.isConnected ? '已连接' : '未连接'})',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: network.isConnected ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      
                      // 网络速度图表
                      SizedBox(
                        height: 150.0,
                        child: ChartWidget(
                          dataList: [
                            _networkDownloadHistory[network.interfaceName] ?? List.generate(60, (_) => 0.0),
                            _networkUploadHistory[network.interfaceName] ?? List.generate(60, (_) => 0.0),
                          ],
                          title: '网络速度',
                          yAxisLabel: '速度(MB/s)',
                          minY: 0,
                          maxY: 100,
                          colors: [Colors.blue, Colors.green],
                          legends: ['下载', '上传'],
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      
                      // 网络基本信息
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '下载速度: ${_formatSpeed(network.downloadSpeed)}',
                            style: const TextStyle(fontSize: 14.0),
                          ),
                          Text(
                            '上传速度: ${_formatSpeed(network.uploadSpeed)}',
                            style: const TextStyle(fontSize: 14.0),
                          ),
                          Text(
                            '总流量: 下载 ${_formatBytes(network.totalDownload)} / 上传 ${_formatBytes(network.totalUpload)}',
                            style: const TextStyle(fontSize: 14.0),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}