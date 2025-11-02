import 'package:flutter/material.dart';
import '../utils/custom_provider.dart';
import 'package:intl/intl.dart';
import '../providers/performance_monitor_provider.dart';
import '../modules/performance_monitor.dart';
import 'dart:math';

/// 性能监控界面
class PerformanceMonitorScreen extends StatefulWidget {
  @override
  _PerformanceMonitorScreenState createState() => _PerformanceMonitorScreenState();
}

class _PerformanceMonitorScreenState extends State<PerformanceMonitorScreen> {
  // 引用PerformanceMonitorProvider
  late PerformanceMonitorProvider _performanceProvider;
  
  // 历史数据存储（用于图表显示）
  final List<_ChartPoint> _cpuHistory = List.generate(60, (index) => _ChartPoint(DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  final List<_ChartPoint> _memoryHistory = List.generate(60, (index) => _ChartPoint(DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  final List<_ChartPoint> _diskHistory = List.generate(60, (index) => _ChartPoint(DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  final List<_ChartPoint> _networkHistory = List.generate(60, (index) => _ChartPoint(DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  // 新增磁盘读写速度历史数据
  final List<_ChartPoint> _diskReadSpeedHistory = List.generate(60, (index) => _ChartPoint(DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  final List<_ChartPoint> _diskWriteSpeedHistory = List.generate(60, (index) => _ChartPoint(DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  
  // 监控状态
  bool _isMonitoring = true;
  
  @override
  void initState() {
    super.initState();
    // 获取PerformanceMonitorProvider实例
    _performanceProvider = context.get<PerformanceMonitorProvider>();
    _initializeMonitoring();
  }
  
  @override
  void dispose() {
    super.dispose();
  }
  
  /// 初始化监控
  void _initializeMonitoring() {
    // 启动监控
    if (_isMonitoring) {
      _performanceProvider.startMonitoring();
    }
  }
  
  /// 切换监控状态
  void _toggleMonitoring() {
    setState(() {
      _isMonitoring = !_isMonitoring;
      if (_isMonitoring) {
        _performanceProvider.startMonitoring();
      } else {
        _performanceProvider.stopMonitoring();
      }
    });
  }
  
  /// 更新历史数据
  void _updateHistoryData(SystemPerformanceData data) {
    final now = DateTime.now();
    
    // 更新CPU历史
    _cpuHistory.add(_ChartPoint(now, data.cpuUsage));
    if (_cpuHistory.length > 60) _cpuHistory.removeAt(0);
    
    // 更新内存历史
    final memoryUsagePercent = (data.usedMemory / data.totalMemory) * 100;
    _memoryHistory.add(_ChartPoint(now, memoryUsagePercent));
    if (_memoryHistory.length > 60) _memoryHistory.removeAt(0);
    
    // 更新磁盘历史
    _diskHistory.add(_ChartPoint(now, data.diskUsage));
    if (_diskHistory.length > 60) _diskHistory.removeAt(0);
    
    // 更新磁盘读写速度历史
    _diskReadSpeedHistory.add(_ChartPoint(now, data.diskReadSpeed));
    if (_diskReadSpeedHistory.length > 60) _diskReadSpeedHistory.removeAt(0);
    
    _diskWriteSpeedHistory.add(_ChartPoint(now, data.diskWriteSpeed));
    if (_diskWriteSpeedHistory.length > 60) _diskWriteSpeedHistory.removeAt(0);
    
    // 更新网络历史（基于总流量）
    final totalNetwork = data.networkSent + data.networkReceived;
    _networkHistory.add(_ChartPoint(now, totalNetwork.toDouble()));
    if (_networkHistory.length > 60) _networkHistory.removeAt(0);
  }
  
  /// 格式化内存大小
  String _formatMemory(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
  
  /// 格式化网络流量
  String _formatNetworkTraffic(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('性能监控'),
        actions: [
          Switch(
            value: _isMonitoring,
            onChanged: (value) => _toggleMonitoring(),
            activeColor: Colors.blue,
          ),
        ],
      ),
      body: Consumer<PerformanceMonitorProvider>(
        builder: (context, provider, child) {
          // 如果有新的性能数据，更新历史
          if (provider.currentPerformanceData != null) {
            _updateHistoryData(provider.currentPerformanceData!);
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 状态信息
                if (provider.isLoading)
                  const LinearProgressIndicator(),
                if (provider.errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    color: Colors.red.withOpacity(0.1),
                    child: Text(provider.errorMessage!, style: TextStyle(color: Colors.red)),
                  ),
                
                // CPU监控卡片
                _buildPerformanceCard(
                  title: 'CPU使用率',
                  value: '${provider.currentPerformanceData?.cpuUsage.toStringAsFixed(1) ?? '0.0'}%',
                  chartData: _cpuHistory,
                  color: Colors.blue,
                  maxValue: 100,
                ),
                
                // 内存监控卡片
                _buildMemoryCard(provider.currentPerformanceData),
                
                // 磁盘使用率监控卡片
                _buildDiskUsageCard(provider.currentPerformanceData),
                
                // 磁盘读写速度监控卡片
                _buildDiskSpeedCard(provider.currentPerformanceData),
                
                // 网络监控卡片
                _buildNetworkCard(provider.currentPerformanceData),
                
                // GPU监控卡片（如果有数据）
                if (provider.currentPerformanceData?.gpuUsage != null && provider.currentPerformanceData!.gpuUsage > 0)
                  _buildGpuCard(provider.currentPerformanceData!),
                
                // 性能警报卡片
                _buildAlertsCard(provider.alertHistory),
              ],
            ),
          );
        },
      ),
    );
  }
  
  /// 构建通用性能监控卡片
  Widget _buildPerformanceCard({
    required String title,
    required String value,
    required List<_ChartPoint> chartData,
    required Color color,
    required double maxValue,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
            SizedBox(height: 16),
            Container(
              height: 120,
              child: _PerformanceChart(
                data: chartData,
                color: color,
                maxValue: maxValue,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建内存监控卡片
  Widget _buildMemoryCard(SystemPerformanceData? data) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('内存使用', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  '${data != null ? '${((data.usedMemory / data.totalMemory) * 100).toStringAsFixed(1)}%' : '0.0%'}',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange),
                ),
              ],
            ),
            SizedBox(height: 8),
            if (data != null)
              Text(
                '已用: ${_formatMemory(data.usedMemory)} / 总计: ${_formatMemory(data.totalMemory)}',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            SizedBox(height: 16),
            Container(
              height: 120,
              child: _PerformanceChart(
                data: _memoryHistory,
                color: Colors.orange,
                maxValue: 100,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建磁盘使用率监控卡片
  Widget _buildDiskUsageCard(SystemPerformanceData? performanceData) {
    return _buildPerformanceCard(
      title: '磁盘使用率',
      value: '${performanceData?.diskUsage.toStringAsFixed(1) ?? '0.0'}%',
      chartData: _diskHistory,
      color: Colors.green,
      maxValue: 100,
    );
  }

  // 构建磁盘读写速度监控卡片
  Widget _buildDiskSpeedCard(SystemPerformanceData? performanceData) {
    // 计算最大速度用于自动缩放图表
    double maxReadSpeed = 10000; // 默认值
    double maxWriteSpeed = 10000; // 默认值
    
    if (_diskReadSpeedHistory.isNotEmpty) {
      maxReadSpeed = _diskReadSpeedHistory.map((e) => e.value).reduce((a, b) => a > b ? a : b) * 1.2;
    }
    if (_diskWriteSpeedHistory.isNotEmpty) {
      maxWriteSpeed = _diskWriteSpeedHistory.map((e) => e.value).reduce((a, b) => a > b ? a : b) * 1.2;
    }
    
    // 如果有性能数据，更新最大速度
    if (performanceData != null) {
      maxReadSpeed = max(maxReadSpeed, performanceData.diskReadSpeed * 1.2);
      maxWriteSpeed = max(maxWriteSpeed, performanceData.diskWriteSpeed * 1.2);
    }
    
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '磁盘读写速度',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '读取速度',
                      style: TextStyle(fontSize: 14, color: Colors.blue),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${(performanceData?.diskReadSpeed ?? 0.0).toStringAsFixed(2)} KB/s',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '写入速度',
                      style: TextStyle(fontSize: 14, color: Colors.red),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${(performanceData?.diskWriteSpeed ?? 0.0).toStringAsFixed(2)} KB/s',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16),
            // 读取速度图表
            Text('读取速度趋势', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.blue)),
            SizedBox(height: 8),
            Container(
              height: 100,
              child: _PerformanceChart(
                data: _diskReadSpeedHistory,
                color: Colors.blue,
                maxValue: maxReadSpeed,
                autoScale: true,
              ),
            ),
            SizedBox(height: 16),
            // 写入速度图表
            Text('写入速度趋势', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.red)),
            SizedBox(height: 8),
            Container(
              height: 100,
              child: _PerformanceChart(
                data: _diskWriteSpeedHistory,
                color: Colors.red,
                maxValue: maxWriteSpeed,
                autoScale: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建网络监控卡片
  Widget _buildNetworkCard(SystemPerformanceData? data) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('网络流量', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            if (data != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('发送: ${_formatNetworkTraffic(data.networkSent)}', style: TextStyle(fontSize: 14)),
                  Text('接收: ${_formatNetworkTraffic(data.networkReceived)}', style: TextStyle(fontSize: 14)),
                ],
              ),
            SizedBox(height: 16),
            Container(
              height: 120,
              child: _PerformanceChart(
                data: _networkHistory,
                color: Colors.purple,
                maxValue: _networkHistory.isNotEmpty ? _networkHistory.map((e) => e.value).reduce((a, b) => a > b ? a : b) * 1.2 : 100,
                autoScale: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建GPU监控卡片
  Widget _buildGpuCard(SystemPerformanceData data) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('GPU使用率', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  '${data.gpuUsage.toStringAsFixed(1)}%',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建性能警报卡片
  Widget _buildAlertsCard(List<PerformanceAlert> alerts) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('性能警报', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (alerts.isNotEmpty)
                  ElevatedButton(
                    onPressed: () => _performanceProvider.clearAlertHistory(),
                    child: Text('清除所有'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  ),
              ],
            ),
            SizedBox(height: 16),
            if (alerts.isEmpty)
              Text('暂无性能警报', style: TextStyle(color: Colors.grey[600])),
            if (alerts.isNotEmpty)
              Column(
                children: alerts.take(5).map((alert) => _buildAlertItem(alert)).toList(),
              ),
          ],
        ),
      ),
    );
  }
  
  /// 构建单个警报项
  Widget _buildAlertItem(PerformanceAlert alert) {
    Color getLevelColor(PerformanceAlertLevel level) {
      switch (level) {
        case PerformanceAlertLevel.emergency:
          return Colors.red;
        case PerformanceAlertLevel.critical:
          return Colors.orange;
        case PerformanceAlertLevel.warning:
          return Colors.yellow;
      }
    }
    
    String getLevelText(PerformanceAlertLevel level) {
      switch (level) {
        case PerformanceAlertLevel.emergency:
          return '紧急';
        case PerformanceAlertLevel.critical:
          return '严重';
        case PerformanceAlertLevel.warning:
          return '警告';
      }
    }
    
    return Container(
      padding: const EdgeInsets.all(8.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        border: Border.all(color: getLevelColor(alert.level)),
        borderRadius: BorderRadius.circular(8.0),
        color: getLevelColor(alert.level).withOpacity(0.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(alert.message, style: TextStyle(fontWeight: FontWeight.bold)),
              Text(
                getLevelText(alert.level),
                style: TextStyle(color: getLevelColor(alert.level)),
              ),
            ],
          ),
          Text(
            DateFormat('yyyy-MM-dd HH:mm:ss').format(alert.timestamp),
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

/// 图表数据点
class _ChartPoint {
  final DateTime timestamp;
  final double value;
  
  _ChartPoint(this.timestamp, this.value);
}

/// 性能图表组件
class _PerformanceChart extends StatelessWidget {
  final List<_ChartPoint> data;
  final Color color;
  final double maxValue;
  final bool autoScale;
  
  const _PerformanceChart({
    required this.data,
    required this.color,
    required this.maxValue,
    this.autoScale = false,
  });
  
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ChartPainter(
        data: data,
        color: color,
        maxValue: maxValue,
        autoScale: autoScale,
      ),
    );
  }
}

/// 图表绘制器
class _ChartPainter extends CustomPainter {
  final List<_ChartPoint> data;
  final Color color;
  final double maxValue;
  final bool autoScale;
  
  _ChartPainter({
    required this.data,
    required this.color,
    required this.maxValue,
    required this.autoScale,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    
    // 计算实际的最大值
    double effectiveMaxValue = maxValue;
    if (autoScale) {
      final values = data.map((point) => point.value).where((value) => value > 0).toList();
      if (values.isNotEmpty) {
        effectiveMaxValue = values.reduce((a, b) => a > b ? a : b) * 1.2;
      }
    }
    
    // 绘制网格线
    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 0.5;
    
    // 垂直网格线
    for (int i = 0; i <= 5; i++) {
      final x = (i / 5) * size.width;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    
    // 水平网格线
    for (int i = 0; i <= 4; i++) {
      final y = (i / 4) * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    
    // 绘制数据线
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    // 绘制填充区域
    final fillPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.fill;
    
    // 创建路径
    final path = Path();
    final fillPath = Path();
    
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final normalizedValue = data[i].value / effectiveMaxValue;
      final y = size.height - (normalizedValue * size.height).clamp(0, size.height);
      
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    
    // 完成填充路径
    fillPath.lineTo(size.width, size.height);
    fillPath.close();
    
    // 绘制填充区域
    canvas.drawPath(fillPath, fillPaint);
    
    // 绘制线条
    canvas.drawPath(path, linePaint);
    
    // 绘制数据点
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final normalizedValue = data[i].value / effectiveMaxValue;
      final y = size.height - (normalizedValue * size.height).clamp(0, size.height);
      
      canvas.drawCircle(Offset(x, y), 2.0, dotPaint);
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}