/ 文件鍚? performance_monitor_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-02
// 作者? Sut
// 描述: SysMaster-Pro 模块
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/performance_monitor_provider.dart';
import '../widgets/chart_widget.dart';
// 性能监控页面
class PerformanceMonitorPage extends StatefulWidget {
  const PerformanceMonitorPage({Key? key}) : super(key: key);
  @override
  State<PerformanceMonitorPage> createState() => _PerformanceMonitorPageState();
}
class _PerformanceMonitorPageState extends State<PerformanceMonitorPage> {
  // CPU浣跨敤鐜囧巻鍙叉暟鎹?
  final List<double> _cpuHistory = List.generate(60, (_) => 0.0);
  // 内存浣跨敤鐜囧巻鍙叉暟鎹?
  final List<double> _memoryHistory = List.generate(60, (_) => 0.0);
  // 磁盘浣跨敤鐜囧巻鍙叉暟鎹?
  final List<double> _diskHistory = List.generate(60, (_) => 0.0);
  // 网络下载速度历史数据
  final List<double> _networkDownloadHistory = List.generate(60, (_) => 0.0);
  // 网络上传速度历史数据
  final List<double> _networkUploadHistory = List.generate(60, (_) => 0.0);
  @override
  void initState() {
    super.initState();
    final provider =
        Provider.of<PerformanceMonitorProvider>(context, listen: false);
    provider.initializeMonitoring();
  }
  // 更新历史数据
  void _updateHistoryData(Map<String, dynamic> data) {
    // CPU
    _cpuHistory.removeAt(0);
    _cpuHistory.add(data['cpuUsage'] ?? 0.0);
    // 内存
    _memoryHistory.removeAt(0);
    _memoryHistory.add(data['memoryUsage'] ?? 0.0);
    // 磁盘
    _diskHistory.removeAt(0);
    _diskHistory.add(data['diskUsage'] ?? 0.0);
    // 网络下载
    _networkDownloadHistory.removeAt(0);
    _networkDownloadHistory.add(data['downloadSpeed'] ?? 0.0);
    // 网络上传
    _networkUploadHistory.removeAt(0);
    _networkUploadHistory.add(data['uploadSpeed'] ?? 0.0);
  }
  // 鏍煎紡鍖栧瓧鑺?
  // 鏍煎紡鍖栭€熷害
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
        // 更新历史数据
        _updateHistoryData(provider.performanceData);
        return Scaffold(
          appBar: AppBar(
            title: const Text('性能监控'),
            actions: [
              IconButton(
                icon: Icon(
                    provider.isMonitoring ? Icons.pause : Icons.play_arrow),
                onPressed: () => provider.toggleMonitoring(),
                tooltip: provider.isMonitoring ? '鏆傚仠监控' : '寮€濮嬬洃鎺?,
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
                      // CPU监控
                      _buildCpuCard(provider.performanceData),
                      const SizedBox(height: 16.0),
                      // 内存监控
                      _buildMemoryCard(provider.performanceData),
                      const SizedBox(height: 16.0),
                      // 磁盘监控
                      _buildDiskCard(provider.performanceData),
                      const SizedBox(height: 16.0),
                      // 网络监控
                      _buildNetworkCard(provider.performanceData),
                    ],
                  ),
                ),
        );
      },
    );
  }
  // 构建CPU监控卡片
  Widget _buildCpuCard(Map<String, dynamic> performanceData) {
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
            // CPU浣跨敤鐜囧浘琛?
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                dataPoints: _cpuHistory,
                title: 'CPU浣跨敤鐜?,
                lineColor: Colors.blue,
                maxY: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            // CPU浣跨敤鐜囦俊鎭?
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'CPU浣跨敤鐜? ${performanceData['cpuUsage'].toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16.0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  // 构建内存监控卡片
  Widget _buildMemoryCard(Map<String, dynamic> performanceData) {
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
            // 内存浣跨敤鐜囧浘琛?
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                dataPoints: _memoryHistory,
                title: '内存浣跨敤鐜?,
                lineColor: Colors.green,
                maxY: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            // 内存浣跨敤鐜囦俊鎭?
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '内存浣跨敤鐜? ${performanceData['memoryUsage'].toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16.0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  // 构建磁盘监控卡片
  Widget _buildDiskCard(Map<String, dynamic> performanceData) {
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
            // 磁盘浣跨敤鐜囧浘琛?
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                dataPoints: _diskHistory,
                title: '磁盘浣跨敤鐜?,
                lineColor: Colors.orange,
                maxY: 100,
              ),
            ),
            const SizedBox(height: 16.0),
            // 磁盘浣跨敤鐜囦俊鎭?
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '磁盘浣跨敤鐜? ${performanceData['diskUsage'].toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16.0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  // 构建网络监控卡片
  Widget _buildNetworkCard(Map<String, dynamic> performanceData) {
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
            // 下载速度鍥捐〃
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                dataPoints: _networkDownloadHistory,
                title: '下载速度',
                lineColor: Colors.blue,
                maxY: 50000,
              ),
            ),
            const SizedBox(height: 16.0),
            // 上传速度鍥捐〃
            SizedBox(
              height: 200.0,
              child: SimpleLineChart(
                dataPoints: _networkUploadHistory,
                title: '上传速度',
                lineColor: Colors.green,
                maxY: 10000,
              ),
            ),
            const SizedBox(height: 16.0),
            // 网络速度信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '下载速度: ${_formatSpeed(performanceData['downloadSpeed'])}',
                  style: const TextStyle(fontSize: 16.0),
                ),
                Text(
                  '上传速度: ${_formatSpeed(performanceData['uploadSpeed'])}',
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
