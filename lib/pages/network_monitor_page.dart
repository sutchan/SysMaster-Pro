/// 文件: network_monitor_page.dart
/// 版本: 1.0.8
/// 更新日期: 2025-12-01
/// 作者: Sut
/// 描述: 网络监控页面，显示网络速度、流量和连接信息

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/network_info.dart';
import '../services/network_monitor_service.dart';
import '../modules/log_manager.dart';

/// 网络监控页面
class NetworkMonitorPage extends StatefulWidget {
  const NetworkMonitorPage({super.key});

  @override
  State<NetworkMonitorPage> createState() => _NetworkMonitorPageState();
}

class _NetworkMonitorPageState extends State<NetworkMonitorPage> {
  // 时间范围选择
  TimeRange _selectedTimeRange = TimeRange.lastHour;
  
  // 历史速度数据
  List<NetworkSpeed> _historicalSpeedData = [];
  
  // 网络监控服务
  late final NetworkMonitorService _networkMonitorService;
  
  // 网络连接列表
  List<NetworkConnection> _networkConnections = [];
  
  // 网络适配器列表
  List<NetworkAdapter> _networkAdapters = [];
  
  // 是否正在加载
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _networkMonitorService = NetworkMonitorService();
    _loadHistoricalData();
    _loadNetworkConnections();
    _loadNetworkAdapters();
    
    // 监听网络速度变化
    _networkMonitorService.networkSpeedStream.listen((speed) {
      setState(() {
        _historicalSpeedData.add(speed);
        // 只保留最近60个数据点
        if (_historicalSpeedData.length > 60) {
          _historicalSpeedData.removeAt(0);
        }
      });
    });
  }
  
  /// 加载历史数据
  Future<void> _loadHistoricalData() async {
    try {
      await _networkMonitorService.getNetworkTraffic(_selectedTimeRange);
      // 实际应用中应该从服务获取历史数据
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('加载历史数据失败: $e', 'NetworkMonitorPage');
    }
  }
  
  /// 加载网络连接
  Future<void> _loadNetworkConnections() async {
    try {
      final connections = await _networkMonitorService.getNetworkConnections();
      setState(() {
        _networkConnections = connections;
      });
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('加载网络连接失败: $e', 'NetworkMonitorPage');
    }
  }
  
  /// 加载网络适配器
  Future<void> _loadNetworkAdapters() async {
    try {
      final adapters = await _networkMonitorService.getNetworkAdapters();
      setState(() {
        _networkAdapters = adapters;
      });
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('加载网络适配器失败: $e', 'NetworkMonitorPage');
    }
  }
  
  /// 构建时间范围选择器
  Widget _buildTimeRangeSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: TimeRange.values.map((range) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedTimeRange = range;
                  _loadHistoricalData();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _selectedTimeRange == range 
                    ? Theme.of(context).primaryColor 
                    : Colors.grey[200],
                foregroundColor: _selectedTimeRange == range 
                    ? Colors.white 
                    : Colors.black,
              ),
              child: Text(_getTimeRangeText(range)),
            ),
          );
        }).toList(),
      ),
    );
  }
  
  /// 获取时间范围文本
  String _getTimeRangeText(TimeRange range) {
    switch (range) {
      case TimeRange.lastMinute:
        return '1分钟';
      case TimeRange.last5Minutes:
        return '5分钟';
      case TimeRange.last15Minutes:
        return '15分钟';
      case TimeRange.lastHour:
        return '1小时';
      case TimeRange.lastDay:
        return '1天';
    }
  }
  
  /// 构建网络速度图表
  Widget _buildNetworkSpeedChart() {
    if (_historicalSpeedData.isEmpty) {
      return const Center(child: Text('暂无数据'));
    }
    
    // 准备图表数据
    List<FlSpot> downloadSpots = [];
    List<FlSpot> uploadSpots = [];
    
    for (int i = 0; i < _historicalSpeedData.length; i++) {
      final speed = _historicalSpeedData[i];
      // 转换为KB/s
      final downloadSpeed = speed.downloadSpeed / 1024;
      final uploadSpeed = speed.uploadSpeed / 1024;
      
      downloadSpots.add(FlSpot(i.toDouble(), downloadSpeed));
      uploadSpots.add(FlSpot(i.toDouble(), uploadSpeed));
    }
    
    return SizedBox(
      height: 300,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: _historicalSpeedData.length > 20 ? 5 : 1,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < _historicalSpeedData.length) {
                    final time = _historicalSpeedData[value.toInt()].timestamp;
                    return Text('${time.hour}:${time.minute.toString().padLeft(2, '0')}');
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text('${value.toInt()} KB/s');
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey[300]!),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: downloadSpots,
              isCurved: true,
              color: Colors.blue,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blue.withOpacity(0.1),
              ),
              title: '下载速度',
            ),
            LineChartBarData(
              spots: uploadSpots,
              isCurved: true,
              color: Colors.green,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.green.withOpacity(0.1),
              ),
              title: '上传速度',
            ),
          ],
          minY: 0,
          maxY: 100,
        ),
      ),
    );
  }
  
  /// 构建网络连接列表
  Widget _buildNetworkConnectionsList() {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '网络连接',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _networkConnections.length,
                  itemBuilder: (context, index) {
                    final connection = _networkConnections[index];
                    return ListTile(
                      title: Text('${connection.localIp}:${connection.localPort} -> ${connection.remoteIp}:${connection.remotePort}'),
                      subtitle: Text('${connection.protocol.toString().split('.').last} - ${connection.processName} (PID: ${connection.processId})'),
                      trailing: Text(connection.status.toString().split('.').last),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _loadNetworkConnections,
                icon: const Icon(Icons.refresh),
                label: const Text('刷新'),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  /// 构建网络适配器列表
  Widget _buildNetworkAdaptersList() {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '网络适配器',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _networkAdapters.length,
                  itemBuilder: (context, index) {
                    final adapter = _networkAdapters[index];
                    return ListTile(
                      title: Text(adapter.name),
                      subtitle: Text(adapter.description),
                      trailing: Switch(
                        value: adapter.status == AdapterStatus.enabled,
                        onChanged: (value) async {
                          await _networkMonitorService.setAdapterEnabled(adapter.id, value);
                          _loadNetworkAdapters();
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _loadNetworkAdapters,
                icon: const Icon(Icons.refresh),
                label: const Text('刷新'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('网络监控'),
        elevation: 0,
        toolbarHeight: 48,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 时间范围选择器
            _buildTimeRangeSelector(),
            const SizedBox(height: 12),
            
            // 网络速度图表
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '网络速度',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    _buildNetworkSpeedChart(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            // 网络连接和适配器列表
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _buildNetworkConnectionsList(),
                      const SizedBox(height: 12),
                      _buildNetworkAdaptersList(),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}