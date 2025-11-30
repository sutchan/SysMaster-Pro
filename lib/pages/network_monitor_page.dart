/// :? network_monitor_page.dart
/// : 1.0.6
/// : 2025-11-30
/// : Sut
/// : 
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sysmaster_pro/models/network_info.dart';
import 'package:sysmaster_pro/services/network_monitor_service.dart';
import 'package:sysmaster_pro/providers/network_monitor_provider.dart';
import '../modules/log_manager.dart';

/// 
class NetworkMonitorPage extends StatefulWidget {
  const NetworkMonitorPage({super.key});

  @override
  State<NetworkMonitorPage> createState() => _NetworkMonitorPageState();
}

class _NetworkMonitorPageState extends State<NetworkMonitorPage> {
  // ?  TimeRange _selectedTimeRange = TimeRange.lastHour;
  
  // 
  List<NetworkSpeed> _historicalSpeedData = [];
  
  // ?  late final NetworkMonitorService _networkMonitorService;
  
  @override
  void initState() {
    super.initState();
    _networkMonitorService = NetworkMonitorService();
    _loadHistoricalData();
    
    // 
    _networkMonitorService.networkSpeedStream.listen((speed) {
      setState(() {
        _historicalSpeedData.add(speed);
        // ?0
        if (_historicalSpeedData.length > 60) {
          _historicalSpeedData.removeAt(0);
        }
      });
    });
  }
  
  /// 
  Future<void> _loadHistoricalData() async {
    try {
      await _networkMonitorService.getNetworkTraffic(_selectedTimeRange);
      // stream?    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'NetworkMonitorPage');
    }
  }
  
  /// ?  Widget _buildTimeRangeSelector() {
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
  
  /// 
  String _getTimeRangeText(TimeRange range) {
    switch (range) {
      case TimeRange.lastMinute:
        return '1';
      case TimeRange.last5Minutes:
        return '5';
      case TimeRange.last15Minutes:
        return '15';
      case TimeRange.lastHour:
        return '1';
      case TimeRange.lastDay:
        return '1?;
    }
  }
  
  /// 
  Widget _buildNetworkSpeedChart() {
    if (_historicalSpeedData.isEmpty) {
      return const Center(child: Text(''));
    }
    
    // 
    List<FlSpot> downloadSpots = [];
    List<FlSpot> uploadSpots = [];
    
    for (int i = 0; i < _historicalSpeedData.length; i++) {
      final speed = _historicalSpeedData[i];
      // B/s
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
            // ?            LineChartBarData(
              spots: downloadSpots,
              isCurved: true,
              color: Colors.blue,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: false),
            ),
            // ?            LineChartBarData(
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
  
  /// 
  double _getMaxSpeed(List<FlSpot> downloadSpots, List<FlSpot> uploadSpots) {
    double max = 0;
    
    for (var spot in downloadSpots) {
      if (spot.y > max) max = spot.y;
    }
    
    for (var spot in uploadSpots) {
      if (spot.y > max) max = spot.y;
    }
    
    // 10%?    return max * 1.1;
  }
  
  /// 
  Widget _buildChartLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(width: 12, height: 12, color: Colors.blue),
            const SizedBox(width: 4),
            const Text(''),
          ],
        ),
        const SizedBox(width: 20),
        Row(
          children: [
            Container(width: 12, height: 12, color: Colors.green),
            const SizedBox(width: 4),
            const Text(''),
          ],
        ),
      ],
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // ?            _buildTimeRangeSelector(),
            const SizedBox(height: 16),
            
            // 
            _buildChartLegend(),
            const SizedBox(height: 8),
            
            // 
            _buildNetworkSpeedChart(),
            const SizedBox(height: 24),
            
            // 
            Consumer<NetworkMonitorProvider>(
              builder: (context, provider, child) {
                final networkSpeed = provider.networkSpeed;
                if (networkSpeed == null) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: const Text(''),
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
                            const Text(''),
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
                            const Text(''),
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
