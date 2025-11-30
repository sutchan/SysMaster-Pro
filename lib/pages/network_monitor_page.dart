/// 文件名: network_monitor_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 作者: Sut
/// 描述: 网络监控页面，包含实时监控、连接管理、端口监控和网络诊断功能
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sysmaster_pro/models/network_info.dart';
import 'package:sysmaster_pro/services/network_monitor_service.dart';
import 'package:sysmaster_pro/providers/network_monitor_provider.dart';
import '../modules/log_manager.dart';

/// 网络监控页面
class NetworkMonitorPage extends StatefulWidget {
  const NetworkMonitorPage({super.key});

  @override
  State<NetworkMonitorPage> createState() => _NetworkMonitorPageState();
}

class _NetworkMonitorPageState extends State<NetworkMonitorPage> {
  // 当前选中的时间范围
  TimeRange _selectedTimeRange = TimeRange.lastHour;
  
  // 历史速度数据
  List<NetworkSpeed> _historicalSpeedData = [];
  
  // 图表控制器
  late final NetworkMonitorService _networkMonitorService;
  
  @override
  void initState() {
    super.initState();
    _networkMonitorService = NetworkMonitorService();
    _loadHistoricalData();
    
    // 监听网络速度变化
    _networkMonitorService.networkSpeedStream.listen((speed) {
      setState(() {
        _historicalSpeedData.add(speed);
        // 保持最多60个数据点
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
      // 历史数据通过stream获取，这里不需要额外处理
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('加载历史数据失败: $e', 'NetworkMonitorPage');
    }
  }
  
  /// 时间范围选择器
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
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: const Color(0xff37434d), width: 1),
          ),
          minX: 0,
          maxX: (_historicalSpeedData.length - 1).toDouble(),
          minY: 0,
          maxY: _getMaxSpeed(downloadSpots, uploadSpots),
          lineBarsData: [
            // 下载速度线
            LineChartBarData(
              spots: downloadSpots,
              isCurved: true,
              color: Colors.blue,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: false),
            ),
            // 上传速度线
            LineChartBarData(
              spots: uploadSpots,
              isCurved: true,
              color: Colors.green,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: false),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 获取最大速度
  double _getMaxSpeed(List<FlSpot> downloadSpots, List<FlSpot> uploadSpots) {
    double max = 0;
    
    for (var spot in downloadSpots) {
      if (spot.y > max) max = spot.y;
    }
    
    for (var spot in uploadSpots) {
      if (spot.y > max) max = spot.y;
    }
    
    // 增加10%的余量
    return max * 1.1;
  }
  
  /// 构建图表图例
  Widget _buildChartLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(width: 12, height: 12, color: Colors.blue),
            const SizedBox(width: 4),
            const Text('下载速度'),
          ],
        ),
        const SizedBox(width: 20),
        Row(
          children: [
            Container(width: 12, height: 12, color: Colors.green),
            const SizedBox(width: 4),
            const Text('上传速度'),
          ],
        ),
      ],
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('网络监控'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '网络速度历史',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // 时间范围选择器
            _buildTimeRangeSelector(),
            const SizedBox(height: 16),
            
            // 图表图例
            _buildChartLegend(),
            const SizedBox(height: 8),
            
            // 网络速度图表
            _buildNetworkSpeedChart(),
            const SizedBox(height: 24),
            
            // 实时速度显示
            Consumer<NetworkMonitorProvider>(
              builder: (context, provider, child) {
                final networkSpeed = provider.networkSpeed;
                if (networkSpeed == null) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: const Text('暂无网络速度数据'),
                    ),
                  );
                }
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text('当前下载速度'),
                            const SizedBox(height: 8),
                            Text(
                              '${(networkSpeed.downloadSpeed / 1024).toStringAsFixed(1)} KB/s',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('当前上传速度'),
                            const SizedBox(height: 8),
                            Text(
                              '${(networkSpeed.uploadSpeed / 1024).toStringAsFixed(1)} KB/s',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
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
          ],
        ),
      ),
    );
  }
}