// 文件 network_monitor_screen.dart
// 版本: 1.0.11
// 更新日期: 2025-12-27
// 作者: Sut
// 描述: 网络监控屏幕组件，用于显示实时网络状态和监控网络活动

import 'package:flutter/material.dart';
import '../modules/network_monitor.dart';
import '../models/network_monitor.dart';
import '../widgets/card_widget.dart';
import 'package:fl_chart/fl_chart.dart';

/// 网络监控屏幕
class NetworkMonitorScreen extends StatefulWidget {
  const NetworkMonitorScreen({Key? key}) : super(key: key);

  @override
  NetworkMonitorScreenState createState() => NetworkMonitorScreenState();
}

class NetworkMonitorScreenState extends State<NetworkMonitorScreen> {
  /// 网络监控服务实例
  final NetworkMonitorService _networkMonitorService = NetworkMonitorService();

  /// 当前网络速度
  NetworkSpeed? _currentNetworkSpeed;
  
  /// 网络适配器列表
  List<NetworkAdapter>? _networkAdapters;
  
  /// 网络连接列表
  List<NetworkConnection>? _networkConnections;
  
  /// 是否正在加载数据
  bool _isLoading = false;
  
  /// 网络速度历史数据
  final List<double> _downloadSpeedHistory = [];
  final List<double> _uploadSpeedHistory = [];
  
  /// 最大历史数据点数
  static const int _maxHistoryPoints = 50;

  @override
  void initState() {
    super.initState();
    _loadNetworkInfo();
    _startSpeedMonitoring();
  }

  @override
  void dispose() {
    _stopSpeedMonitoring();
    super.dispose();
  }

  /// 加载网络信息
  Future<void> _loadNetworkInfo() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 并行加载网络适配器和连接列表
      final adaptersFuture = _networkMonitorService.getNetworkAdapters();
      final connectionsFuture = _networkMonitorService.getNetworkConnections();
      
      final results = await Future.wait([adaptersFuture, connectionsFuture]);
      
      setState(() {
        _networkAdapters = results[0] as List<NetworkAdapter>;
        _networkConnections = results[1] as List<NetworkConnection>;
      });
    } catch (e) {
      print('加载网络信息失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 开始监控网络速度
  void _startSpeedMonitoring() {
    final speedStream = _networkMonitorService.startSpeedMonitoring();
    speedStream.listen((speed) {
      setState(() {
        _currentNetworkSpeed = speed;
        
        // 更新历史数据
        _downloadSpeedHistory.add(speed.downloadSpeed);
        _uploadSpeedHistory.add(speed.uploadSpeed);
        
        // 保持历史数据点数在限制范围内
        if (_downloadSpeedHistory.length > _maxHistoryPoints) {
          _downloadSpeedHistory.removeAt(0);
          _uploadSpeedHistory.removeAt(0);
        }
      });
    });
  }

  /// 停止监控网络速度
  void _stopSpeedMonitoring() {
    // 网络监控服务会自动管理流控制器
  }

  /// 格式化速度
  String _formatSpeed(double bytesPerSec) {
    if (bytesPerSec == 0) return '0 B/s';
    const k = 1024;
    const sizes = ['B/s', 'KB/s', 'MB/s', 'GB/s'];
    final i = (log(bytesPerSec.abs()) / log(k)).floor();
    return '${(bytesPerSec.abs() / pow(k, i)).toStringAsFixed(2)} ${sizes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('网络监控'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNetworkInfo,
            tooltip: '刷新网络信息',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 实时网络速度
            CardWidget(
              title: '实时网络速度',
              child: _currentNetworkSpeed != null
                  ? Column(
                      children: [
                        // 速度指标卡片
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildSpeedCard(
                              title: '下载速度',
                              value: _formatSpeed(_currentNetworkSpeed!.downloadSpeed),
                              icon: Icons.arrow_downward,
                              color: Colors.green,
                            ),
                            _buildSpeedCard(
                              title: '上传速度',
                              value: _formatSpeed(_currentNetworkSpeed!.uploadSpeed),
                              icon: Icons.arrow_upward,
                              color: Colors.blue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16.0),
                        // 网络速度趋势图
                        _buildSpeedChart(),
                        const SizedBox(height: 8.0),
                        Text(
                          '网络接口: ${_currentNetworkSpeed!.interfaceName}',
                          style: const TextStyle(fontSize: 14.0, color: Colors.grey),
                        ),
                      ],
                    )
                  : const Center(child: CircularProgressIndicator()),
            ),
            const SizedBox(height: 16.0),

            // 网络适配器信息
            CardWidget(
              title: '网络适配器',
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _networkAdapters != null && _networkAdapters!.isNotEmpty
                      ? _buildNetworkAdaptersList()
                      : const Center(child: Text('未检测到网络适配器')),
            ),
            const SizedBox(height: 16.0),

            // 网络连接列表
            CardWidget(
              title: '网络连接',
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _networkConnections != null && _networkConnections!.isNotEmpty
                      ? _buildNetworkConnectionsList()
                      : const Center(child: Text('未检测到网络连接')),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建速度卡片
  Widget _buildSpeedCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 32.0, color: color),
              const SizedBox(height: 8.0),
              Text(
                title,
                style: const TextStyle(fontSize: 14.0, color: Colors.grey),
              ),
              const SizedBox(height: 8.0),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 构建网络速度趋势图
  Widget _buildSpeedChart() {
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            drawHorizontalLine: true,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey[300]!, // 使用非空断言
              strokeWidth: 1,
            ),
            getDrawingVerticalLine: (value) => FlLine(
              color: Colors.grey[300]!, // 使用非空断言
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}',
                    style: const TextStyle(fontSize: 12),
                  );
                },
              ),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey[300]!, width: 1), // 使用非空断言
          ),
          minX: 0,
          maxX: (_downloadSpeedHistory.length - 1).toDouble(),
          minY: 0,
          maxY: _getMaxSpeed() + 10, // 增加一点余量
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(_downloadSpeedHistory.length, (index) {
                return FlSpot(index.toDouble(), _downloadSpeedHistory[index]);
              }),
              isCurved: true,
              color: Colors.green,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.green.withAlpha(76),
              ),
              // 添加标题
              spotsColor: Colors.green,
            ),
            LineChartBarData(
              spots: List.generate(_uploadSpeedHistory.length, (index) {
                return FlSpot(index.toDouble(), _uploadSpeedHistory[index]);
              }),
              isCurved: true,
              color: Colors.blue,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blue.withAlpha(76),
              ),
              // 添加标题
              spotsColor: Colors.blue,
            ),
          ],
          extraLinesData: ExtraLinesData(
            extraLinesOnTop: true,
          ),
        ),
      ),
    );
  }

  /// 获取最大速度
  double _getMaxSpeed() {
    final maxDownload = _downloadSpeedHistory.isNotEmpty 
        ? _downloadSpeedHistory.reduce((a, b) => a > b ? a : b) 
        : 0;
    final maxUpload = _uploadSpeedHistory.isNotEmpty 
        ? _uploadSpeedHistory.reduce((a, b) => a > b ? a : b) 
        : 0;
    return max(maxDownload, maxUpload);
  }

  /// 构建网络适配器列表
  Widget _buildNetworkAdaptersList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _networkAdapters!.length,
      itemBuilder: (context, index) {
        final adapter = _networkAdapters![index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          margin: const EdgeInsets.only(bottom: 12.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      adapter.name,
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Chip(
                      label: Text(adapter.isEnabled ? '已启用' : '已禁用'),
                      backgroundColor: adapter.isEnabled ? Colors.green : Colors.red,
                      labelStyle: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Text(adapter.description),
                const SizedBox(height: 8.0),
                Text('MAC 地址: ${adapter.macAddress}'),
                if (adapter.ipAddresses.isNotEmpty)
                  Text('IP 地址: ${adapter.ipAddresses.join(', ')}'),
                if (adapter.speed > 0)
                  Text('速度: ${adapter.speed} Mbps'),
                Text('类型: ${adapter.type}'),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 构建网络连接列表
  Widget _buildNetworkConnectionsList() {
    return Column(
      children: [
        SizedBox(
          height: 400,
          child: SingleChildScrollView(
            child: DataTable(
              columns: const [
                DataColumn(label: Text('协议')),
                DataColumn(label: Text('本地地址')),
                DataColumn(label: Text('远程地址')),
                DataColumn(label: Text('状态')),
                DataColumn(label: Text('进程')),
              ],
              rows: _networkConnections!.take(20).map((connection) {
                return DataRow(cells: [
                  DataCell(Text(connection.protocol)),
                  DataCell(Text('${connection.localAddress}:${connection.localPort}')),
                  DataCell(Text('${connection.remoteAddress}:${connection.remotePort}')),
                  DataCell(
                    Chip(
                      label: Text(connection.state),
                      backgroundColor: _getStateColor(connection.state),
                      labelStyle: const TextStyle(fontSize: 12),
                    ),
                  ),
                  DataCell(Text(connection.processName)),
                ]);
              }).toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            '显示前 20 个连接，共 ${_networkConnections!.length} 个',
            style: const TextStyle(fontSize: 12.0, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  /// 根据连接状态获取颜色
  Color _getStateColor(String state) {
    switch (state.toLowerCase()) {
      case 'established':
        return Colors.green;
      case 'listen':
        return Colors.blue;
      case 'time_wait':
        return Colors.orange;
      case 'close_wait':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
