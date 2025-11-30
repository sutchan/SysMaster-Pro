/// 文件名: performance_monitor_page.dart
/// 版本: 1.0.7
/// 更新日期: 2025-11-30
/// 描述: 性能监控页面，展示系统性能数据
/// 作者: Sut

import 'package:flutter/material.dart';
import 'package:sysmaster_pro/services/performance_monitor_service.dart';
import 'package:sysmaster_pro/widgets/chart_widget.dart';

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
  Map<String, dynamic> _performanceData = {
    'cpuUsage': 0.0,
    'memoryUsage': 0.0,
    'diskUsage': 0.0,
    'uploadSpeed': 0.0,
    'downloadSpeed': 0.0,
  };
  
  /// 是否正在监控
  bool _isMonitoring = false;
  
  /// CPU使用率历史数据
  List<double> _cpuHistory = List.generate(60, (_) => 0.0);
  
  /// 内存使用率历史数据
  List<double> _memoryHistory = List.generate(60, (_) => 0.0);
  
  /// 磁盘使用率历史数据
  List<double> _diskHistory = List.generate(60, (_) => 0.0);
  
  /// 网络下载速度历史数据
  List<double> _networkDownloadHistory = List.generate(60, (_) => 0.0);
  
  /// 网络上传速度历史数据
  List<double> _networkUploadHistory = List.generate(60, (_) => 0.0);
  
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
    
    _performanceService.startMonitoring();
    
    // 监听性能数据流
    _performanceService.performanceStream.listen((data) {
      setState(() {
        _performanceData = data;
        _updateHistoryData(data);
      });
    });
    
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
  void _updateHistoryData(Map<String, dynamic> data) {
    // 更新CPU历史数据
    _cpuHistory.removeAt(0);
    _cpuHistory.add(data['cpuUsage'] ?? 0.0);
    
    // 更新内存历史数据
    _memoryHistory.removeAt(0);
    _memoryHistory.add(data['memoryUsage'] ?? 0.0);
    
    // 更新磁盘历史数据
    _diskHistory.removeAt(0);
    _diskHistory.add(data['diskUsage'] ?? 0.0);
    
    // 更新网络下载速度历史数据
    _networkDownloadHistory.removeAt(0);
    _networkDownloadHistory.add(data['downloadSpeed'] ?? 0.0);
    
    // 更新网络上传速度历史数据
    _networkUploadHistory.removeAt(0);
    _networkUploadHistory.add(data['uploadSpeed'] ?? 0.0);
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
      body: SingleChildScrollView(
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
              child: SimpleLineChart(
                data: _cpuHistory,
                title: 'CPU使用率',
                lineColor: Colors.blue,
                maxY: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // CPU基本信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '总使用率: ${_performanceData['cpuUsage'].toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16.0),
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
              child: SimpleLineChart(
                data: _memoryHistory,
                title: '内存使用率',
                lineColor: Colors.green,
                maxY: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // 内存基本信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '使用率: ${_performanceData['memoryUsage'].toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16.0),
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
            
            // 磁盘使用率图表
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                data: _diskHistory,
                title: '磁盘使用率',
                lineColor: Colors.orange,
                maxY: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // 磁盘基本信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '使用率: ${_performanceData['diskUsage'].toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16.0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建网络监控卡片
  Widget _buildNetworkCard() {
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
            
            // 网络下载速度图表
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                data: _networkDownloadHistory,
                title: '下载速度',
                lineColor: Colors.blue,
                maxY: 50000,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // 网络上传速度图表
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                data: _networkUploadHistory,
                title: '上传速度',
                lineColor: Colors.green,
                maxY: 10000,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // 网络基本信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '下载速度: ${_formatSpeed(_performanceData['downloadSpeed'])}',
                  style: const TextStyle(fontSize: 16.0),
                ),
                Text(
                  '上传速度: ${_formatSpeed(_performanceData['uploadSpeed'])}',
                  style: const TextStyle(fontSize: 16.0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}