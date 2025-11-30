/// :? performance_monitor_page.dart
/// : 1.0.7
/// : 2025-11-30
/// : 
/// : Sut

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/widgets/chart_widget.dart';

/// 
class PerformanceMonitorPage extends StatefulWidget {
  const PerformanceMonitorPage({Key? key}) : super(key: key);

  @override
  State<PerformanceMonitorPage> createState() => _PerformanceMonitorPageState();
}

class _PerformanceMonitorPageState extends State<PerformanceMonitorPage> {
  /// CPU?  List<double> _cpuHistory = List.generate(60, (_) => 0.0);
  
  /// ?  List<double> _memoryHistory = List.generate(60, (_) => 0.0);
  
  /// ?  List<double> _diskHistory = List.generate(60, (_) => 0.0);
  
  /// 
  List<double> _networkDownloadHistory = List.generate(60, (_) => 0.0);
  
  /// 
  List<double> _networkUploadHistory = List.generate(60, (_) => 0.0);
  
  @override
  void initState() {
    super.initState();
    
    // ?    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<PerformanceMonitorProvider>(context, listen: false);
      provider.initializeMonitoring();
    });
  }
  
  /// 
  void _updateHistoryData(Map<String, dynamic> data) {
    // CPU
    _cpuHistory.removeAt(0);
    _cpuHistory.add(data['cpuUsage'] ?? 0.0);
    
    // 
    _memoryHistory.removeAt(0);
    _memoryHistory.add(data['memoryUsage'] ?? 0.0);
    
    // 
    _diskHistory.removeAt(0);
    _diskHistory.add(data['diskUsage'] ?? 0.0);
    
    // 
    _networkDownloadHistory.removeAt(0);
    _networkDownloadHistory.add(data['downloadSpeed'] ?? 0.0);
    
    // 
    _networkUploadHistory.removeAt(0);
    _networkUploadHistory.add(data['uploadSpeed'] ?? 0.0);
  }
  
  /// 
  String _formatBytes(num bytes) {
    final double bytesDouble = bytes.toDouble();
    if (bytesDouble <= 0) return "0 B";
    const List<String> units = ["B", "KB", "MB", "GB", "TB"];
    int i = (bytesDouble == 0 ? 0 : (bytesDouble.abs() / 1024).floor());
    return "${(bytesDouble / (1024 * i)).toStringAsFixed(2)} ${units[i]}";
  }
  
  /// 
  String _formatSpeed(num bytesPerSecond) {
    final double bytesDouble = bytesPerSecond.toDouble();
    if (bytesDouble <= 0) return "0 B/s";
    const List<String> units = ["B/s", "KB/s", "MB/s", "GB/s"];
    int i = (bytesDouble == 0 ? 0 : (bytesDouble.abs() / 1024).floor());
    return "${(bytesDouble / (1024 * i)).toStringAsFixed(2)} ${units[i]}";
  }
  
  @override
  Widget build(BuildContext context) {
    return Consumer<PerformanceMonitorProvider>(
      builder: (context, provider, child) {
        // 
        _updateHistoryData(provider.performanceData);
        
        return Scaffold(
          appBar: AppBar(
            title: const Text(''),
            actions: [
              IconButton(
                icon: Icon(provider.isMonitoring ? Icons.pause : Icons.play_arrow),
                onPressed: () => provider.toggleMonitoring(),
                tooltip: provider.isMonitoring ? '' : '?,
              ),
            ],
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // CPU
                      _buildCpuCard(provider.performanceData),
                      const SizedBox(height: 16.0),
                      
                      // 
                      _buildMemoryCard(provider.performanceData),
                      const SizedBox(height: 16.0),
                      
                      // 
                      _buildDiskCard(provider.performanceData),
                      const SizedBox(height: 16.0),
                      
                      // 
                      _buildNetworkCard(provider.performanceData),
                    ],
                  ),
                ),
        );
      },
    );
  }
  
  /// CPU
  Widget _buildCpuCard(Map<String, dynamic> performanceData) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CPU',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            
            // CPU?            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                data: _cpuHistory,
                title: 'CPU?,
                lineColor: Colors.blue,
                maxY: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // CPU
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ': ${performanceData['cpuUsage'].toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16.0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 
  Widget _buildMemoryCard(Map<String, dynamic> performanceData) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            
            // ?            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                data: _memoryHistory,
                title: '?,
                lineColor: Colors.green,
                maxY: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // 
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '? ${performanceData['memoryUsage'].toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16.0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 
  Widget _buildDiskCard(Map<String, dynamic> performanceData) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            
            // ?            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                data: _diskHistory,
                title: '?,
                lineColor: Colors.orange,
                maxY: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // 
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '? ${performanceData['diskUsage'].toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16.0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 
  Widget _buildNetworkCard(Map<String, dynamic> performanceData) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            
            // 
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                data: _networkDownloadHistory,
                title: '',
                lineColor: Colors.blue,
                maxY: 50000,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // 
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                data: _networkUploadHistory,
                title: '',
                lineColor: Colors.green,
                maxY: 10000,
              ),
            ),
            const SizedBox(height: 16.0),
            
            // 
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ': ${_formatSpeed(performanceData['downloadSpeed'])}',
                  style: const TextStyle(fontSize: 16.0),
                ),
                Text(
                  ': ${_formatSpeed(performanceData['uploadSpeed'])}',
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
