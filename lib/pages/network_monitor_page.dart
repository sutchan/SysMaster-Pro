/// 文件名: network_monitor_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 网络监控页面，提供网络状态监控、连接管理、端口监控和网络诊断功能
/// 作者: Sut

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sysmaster_pro/models/network_info.dart';
import 'package:sysmaster_pro/services/network_monitor_service.dart';
import 'package:sysmaster_pro/services/port_monitor_service.dart';
import 'package:sysmaster_pro/services/network_diagnostic_service.dart';

class NetworkMonitorPage extends StatefulWidget {
  const NetworkMonitorPage({Key? key}) : super(key: key);

  @override
  State<NetworkMonitorPage> createState() => _NetworkMonitorPageState();
}

class _NetworkMonitorPageState extends State<NetworkMonitorPage> {
  // 服务实例
  final NetworkMonitorService _networkMonitorService = NetworkMonitorService();
  final PortMonitorService _portMonitorService = PortMonitorService();
  final NetworkDiagnosticService _networkDiagnosticService = NetworkDiagnosticService();

  // 当前选中的标签索引
  int _currentTabIndex = 0;

  // 网络速度数据
  NetworkSpeed? _networkSpeed;
  
  // 历史网络速度数据
  List<NetworkSpeed> _historicalSpeedData = [];
  
  // 最大历史数据点数量
  static const int _maxHistoricalDataPoints = 60;
  
  // 当前时间范围
  TimeRange _currentTimeRange = TimeRange.day;
  
  // 网络流量数据
  NetworkTraffic? _networkTraffic;
  
  // 网络连接列表
  List<NetworkConnection> _networkConnections = [];
  
  // 网络适配器列表
  List<NetworkAdapter> _networkAdapters = [];
  
  // 端口占用列表
  List<PortOccupancy> _portOccupancies = [];
  
  // 端口转发规则列表
  List<PortForwardingRule> _portForwardingRules = [];
  
  // 诊断报告
  DiagnosticReport? _diagnosticReport;
  
  // 加载状态
  bool _isLoading = false;

  // 订阅流
  StreamSubscription<NetworkSpeed>? _speedSubscription;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _startSpeedMonitoring();
  }

  @override
  void dispose() {
    _stopSpeedMonitoring();
    super.dispose();
  }

  /// 初始化数据
  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // 并行加载数据
      await Future.wait([
        _loadNetworkTraffic(),
        _loadNetworkConnections(),
        _loadNetworkAdapters(),
        _loadPortOccupancies(),
        _loadPortForwardingRules(),
      ]);
    } catch (e) {
      print('初始化数据失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 开始监控网络速度
  void _startSpeedMonitoring() {
    _speedSubscription = _networkMonitorService.networkSpeedStream.listen((speed) {
      setState(() {
        _networkSpeed = speed;
        
        // 添加到历史数据
        _historicalSpeedData.add(speed);
        
        // 保持历史数据不超过最大数量
        if (_historicalSpeedData.length > _maxHistoricalDataPoints) {
          _historicalSpeedData.removeAt(0);
        }
      });
    });
  }

  /// 停止监控网络速度
  void _stopSpeedMonitoring() {
    _speedSubscription?.cancel();
  }

  /// 加载网络流量数据
  Future<void> _loadNetworkTraffic() async {
    try {
      final traffic = await _networkMonitorService.getNetworkTraffic(_currentTimeRange);
      setState(() {
        _networkTraffic = traffic;
      });
    } catch (e) {
      print('加载网络流量数据失败: $e');
    }
  }

  /// 加载网络连接数据
  Future<void> _loadNetworkConnections() async {
    try {
      final connections = await _networkMonitorService.getNetworkConnections();
      setState(() {
        _networkConnections = connections;
      });
    } catch (e) {
      print('加载网络连接数据失败: $e');
    }
  }

  /// 加载网络适配器数据
  Future<void> _loadNetworkAdapters() async {
    try {
      final adapters = await _networkMonitorService.getNetworkAdapters();
      setState(() {
        _networkAdapters = adapters;
      });
    } catch (e) {
      print('加载网络适配器数据失败: $e');
    }
  }

  /// 加载端口占用数据
  Future<void> _loadPortOccupancies() async {
    try {
      final occupancies = await _portMonitorService.getPortOccupancies();
      setState(() {
        _portOccupancies = occupancies;
      });
    } catch (e) {
      print('加载端口占用数据失败: $e');
    }
  }

  /// 加载端口转发规则数据
  Future<void> _loadPortForwardingRules() async {
    try {
      final rules = await _portMonitorService.getPortForwardingRules();
      setState(() {
        _portForwardingRules = rules;
      });
    } catch (e) {
      print('加载端口转发规则数据失败: $e');
    }
  }

  /// 生成诊断报告
  Future<void> _generateDiagnosticReport() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final report = await _networkDiagnosticService.generateDiagnosticReport();
      setState(() {
        _diagnosticReport = report;
      });
    } catch (e) {
      print('生成诊断报告失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 格式化速度单位
  String _formatSpeed(double speed) {
    if (speed < 1024) {
      return '${speed.toStringAsFixed(1)} KB/s';
    } else {
      return '${(speed / 1024).toStringAsFixed(1)} MB/s';
    }
  }

  /// 格式化流量单位
  String _formatTraffic(int traffic) {
    if (traffic < 1024) {
      return '$traffic KB';
    } else if (traffic < 1024 * 1024) {
      return '${(traffic / 1024).toStringAsFixed(1)} MB';
    } else {
      return '${(traffic / (1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
  
  /// 构建网络速度历史图表
  Widget _buildNetworkSpeedChart() {
    return Column(
      children: [
        // 自定义图例
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('下载速度'),
                ],
              ),
              const SizedBox(width: 20),
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('上传速度'),
                ],
              ),
            ],
          ),
        ),
        // 图表
        SizedBox(
          height: 300,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: const Color(0xffe0e0e0),
                    strokeWidth: 1,
                  );
                },
                getDrawingVerticalLine: (value) {
                  return FlLine(
                    color: const Color(0xffe0e0e0),
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < _historicalSpeedData.length) {
                        final time = _historicalSpeedData[index].timestamp;
                        return Text(
                          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 10),
                        );
                      }
                      return const Text('');
                    },
                    interval: _historicalSpeedData.length > 20 ? _historicalSpeedData.length / 10 : 1,
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 50,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        _formatSpeed(value.toDouble()),
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: const Color(0xffe0e0e0), width: 1),
              ),
              minX: 0,
              maxX: _historicalSpeedData.isNotEmpty ? _historicalSpeedData.length - 1 : 0,
              minY: 0,
              maxY: _getMaxSpeed() + 10,
              lineBarsData: [
                // 下载速度线
                LineChartBarData(
                  spots: _historicalSpeedData.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value.downloadSpeed);
                  }).toList(),
                  isCurved: true,
                  color: Colors.blue,
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.blue.withOpacity(0.1),
                  ),
                ),
                // 上传速度线
                LineChartBarData(
                  spots: _historicalSpeedData.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value.uploadSpeed);
                  }).toList(),
                  isCurved: true,
                  color: Colors.green,
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.green.withOpacity(0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  /// 获取历史数据中的最大速度值
  double _getMaxSpeed() {
    if (_historicalSpeedData.isEmpty) {
      return 100;
    }
    
    double maxDownload = _historicalSpeedData.map((data) => data.downloadSpeed).reduce((a, b) => a > b ? a : b);
    double maxUpload = _historicalSpeedData.map((data) => data.uploadSpeed).reduce((a, b) => a > b ? a : b);
    
    return maxDownload > maxUpload ? maxDownload : maxUpload;
  }
  
  /// 切换时间范围
  Future<void> _changeTimeRange(TimeRange range) async {
    setState(() {
      _currentTimeRange = range;
      _isLoading = true;
    });
    
    try {
      await _loadNetworkTraffic();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('网络监控'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 4,
              initialIndex: _currentTabIndex,
              child: Column(
                children: [
                  // 标签栏
                  TabBar(
                    onTap: (index) {
                      setState(() {
                        _currentTabIndex = index;
                      });
                    },
                    tabs: const [
                      Tab(text: '实时监控'),
                      Tab(text: '连接管理'),
                      Tab(text: '端口监控'),
                      Tab(text: '网络诊断'),
                    ],
                    labelColor: Theme.of(context).primaryColor,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Theme.of(context).primaryColor,
                  ),
                  // 标签内容
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildRealTimeMonitoringTab(),
                        _buildConnectionManagementTab(),
                        _buildPortMonitoringTab(),
                        _buildNetworkDiagnosticTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// 构建实时监控标签页
  Widget _buildRealTimeMonitoringTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 网络速度卡片
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '网络速度',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text(
                            '上传速度',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _networkSpeed != null
                                ? _formatSpeed(_networkSpeed!.uploadSpeed)
                                : '0 KB/s',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            '下载速度',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _networkSpeed != null
                                ? _formatSpeed(_networkSpeed!.downloadSpeed)
                                : '0 KB/s',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // 网络速度历史图表
                  const Text(
                    '速度历史',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  _buildNetworkSpeedChart(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 网络流量卡片
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '网络流量',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      // 时间范围选择器
                      ToggleButtons(
                        isSelected: [
                          _currentTimeRange == TimeRange.day,
                          _currentTimeRange == TimeRange.week,
                          _currentTimeRange == TimeRange.month,
                        ],
                        onPressed: (index) {
                          _changeTimeRange(TimeRange.values[index]);
                        },
                        children: const [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text('今日'),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text('本周'),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text('本月'),
                          ),
                        ],
                        selectedColor: Colors.white,
                        fillColor: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text(
                            '上传流量',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _networkTraffic != null
                                ? _formatTraffic(_networkTraffic!.totalUpload)
                                : '0 KB',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            '下载流量',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _networkTraffic != null
                                ? _formatTraffic(_networkTraffic!.totalDownload)
                                : '0 KB',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            '总流量',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _networkTraffic != null
                                ? _formatTraffic(_networkTraffic!.totalTraffic)
                                : '0 KB',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 网络适配器卡片
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '网络适配器',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _networkAdapters.isEmpty
                      ? const Text('未检测到网络适配器')
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _networkAdapters.length,
                          itemBuilder: (context, index) {
                            final adapter = _networkAdapters[index];
                            return ListTile(
                              title: Text(adapter.name),
                              subtitle: Text(
                                '${adapter.description}\n状态: ${adapter.status == AdapterStatus.up ? '已启用' : '已禁用'}\n速度: ${adapter.speed} Mbps\nMAC: ${adapter.macAddress}',
                              ),
                              trailing: Switch(
                                value: adapter.status == AdapterStatus.up,
                                onChanged: (value) async {
                                  await _networkMonitorService.setAdapterEnabled(adapter.id, value);
                                  await _loadNetworkAdapters();
                                },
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
  }

  /// 构建连接管理标签页
  Widget _buildConnectionManagementTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '网络连接',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _networkConnections.isEmpty
              ? const Center(child: Text('未检测到网络连接'))
              : Expanded(
                  child: ListView.builder(
                    itemCount: _networkConnections.length,
                    itemBuilder: (context, index) {
                      final connection = _networkConnections[index];
                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            '${connection.processName} (PID: ${connection.pid})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${connection.protocol.toString().split('.').last.toUpperCase()}\n本地: ${connection.localAddress}:${connection.localPort}\n远程: ${connection.remoteAddress}:${connection.remotePort}\n状态: ${_getStatusText(connection.status)}\n开始时间: ${connection.startTime.toLocal().toString()}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () async {
                              await _networkMonitorService.closeConnection(connection);
                              await _loadNetworkConnections();
                            },
                            tooltip: '关闭连接',
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }

  /// 构建端口监控标签页
  Widget _buildPortMonitoringTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '端口占用',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _portOccupancies.isEmpty
              ? const Center(child: Text('未检测到端口占用'))
              : Expanded(
                  child: ListView.builder(
                    itemCount: _portOccupancies.length,
                    itemBuilder: (context, index) {
                      final occupancy = _portOccupancies[index];
                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            '端口 ${occupancy.port} (${occupancy.protocol.toString().split('.').last.toUpperCase()})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '进程: ${occupancy.processName} (PID: ${occupancy.pid})\n本地地址: ${occupancy.localAddress}\n占用时间: ${occupancy.startTime.toLocal().toString()}',
                          ),
                        ),
                      );
                    },
                  ),
                ),
          const SizedBox(height: 16),
          const Text(
            '端口转发规则',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _portForwardingRules.isEmpty
              ? const Center(child: Text('未配置端口转发规则'))
              : Expanded(
                  child: ListView.builder(
                    itemCount: _portForwardingRules.length,
                    itemBuilder: (context, index) {
                      final rule = _portForwardingRules[index];
                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(rule.name),
                          subtitle: Text(
                            '${rule.description}\n外部: ${rule.externalIp}:${rule.externalPort} (${rule.protocol.toString().split('.').last.toUpperCase()})\n内部: ${rule.internalIp}:${rule.internalPort}\n状态: ${rule.enabled ? '已启用' : '已禁用'}',
                          ),
                          trailing: Switch(
                            value: rule.enabled,
                            onChanged: (value) async {
                              await _portMonitorService.setPortForwardingRuleEnabled(rule.id, value);
                              await _loadPortForwardingRules();
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }

  /// 构建网络诊断标签页
  Widget _buildNetworkDiagnosticTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '网络诊断',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              onPressed: _generateDiagnosticReport,
              child: const Text('生成诊断报告'),
            ),
          ),
          const SizedBox(height: 16),
          _diagnosticReport != null
              ? Expanded(
                  child: SingleChildScrollView(
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '诊断报告',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('报告 ID: ${_diagnosticReport!.reportId}'),
                            Text('生成时间: ${_diagnosticReport!.createdAt.toLocal().toString()}'),
                            const SizedBox(height: 16),
                            Text(
                              'Ping 测试结果',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (_diagnosticReport!.pingResult != null) ...[
                              Text('平均延迟: ${_diagnosticReport!.pingResult!.avgLatency.toStringAsFixed(1)} ms'),
                              Text('丢包率: ${_diagnosticReport!.pingResult!.lossRate.toStringAsFixed(1)}%'),
                            ],
                            const SizedBox(height: 16),
                            Text(
                              '速度测试结果',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (_diagnosticReport!.speedTestResult != null) ...[
                              Text('下载速度: ${_diagnosticReport!.speedTestResult!.downloadSpeed.toStringAsFixed(1)} Mbps'),
                              Text('上传速度: ${_diagnosticReport!.speedTestResult!.uploadSpeed.toStringAsFixed(1)} Mbps'),
                              Text('网络延迟: ${_diagnosticReport!.speedTestResult!.latency.toStringAsFixed(1)} ms'),
                            ],
                            const SizedBox(height: 16),
                            Text(
                              '网络状态',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('状态: ${_diagnosticReport!.diagnosticResult.isHealthy ? '健康' : '异常'}'),
                            if (_diagnosticReport!.diagnosticResult.issues.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text('发现问题:'),
                              for (final issue in _diagnosticReport!.diagnosticResult.issues)
                                Text('- $issue'),
                            ],
                            const SizedBox(height: 16),
                            Text(
                              '配置检查',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('IP 配置: ${_diagnosticReport!.configCheckResult.isIpConfigValid ? '正常' : '异常'}'),
                            Text('DNS 配置: ${_diagnosticReport!.configCheckResult.isDnsConfigValid ? '正常' : '异常'}'),
                            Text('网关配置: ${_diagnosticReport!.configCheckResult.isGatewayValid ? '正常' : '异常'}'),
                            const SizedBox(height: 16),
                            Text(
                              '建议',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final recommendation in _diagnosticReport!.diagnosticResult.recommendations)
                              Text('- $recommendation'),
                            for (final recommendation in _diagnosticReport!.configCheckResult.recommendations)
                              Text('- $recommendation'),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : const Center(child: Text('点击"生成诊断报告"按钮开始诊断')),
        ],
      ),
    );
  }

  /// 获取连接状态文本
  String _getStatusText(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.established:
        return '已建立';
      case ConnectionStatus.listening:
        return '监听中';
      case ConnectionStatus.closed:
        return '已关闭';
      case ConnectionStatus.timeWait:
        return '时间等待';
      case ConnectionStatus.closeWait:
        return '关闭等待';
      default:
        return '其他';
    }
  }
}
