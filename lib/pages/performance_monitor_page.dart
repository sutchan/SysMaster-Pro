/// 文件名: performance_monitor_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 性能监控页面，实时监控系统性能指标
/// 作者: Sut

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/performance_data.dart';
import '../providers/performance_monitor_provider.dart';
import '../widgets/chart_widget.dart';

class PerformanceMonitorPage extends StatefulWidget {
  const PerformanceMonitorPage({Key? key}) : super(key: key);

  @override
  State<PerformanceMonitorPage> createState() => _PerformanceMonitorPageState();
}

class _PerformanceMonitorPageState extends State<PerformanceMonitorPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    // 启动性能监控
    final provider = Provider.of<PerformanceMonitorProvider>(context, listen: false);
    provider.startMonitoring();
  }

  @override
  void dispose() {
    // 停止性能监控
    final provider = Provider.of<PerformanceMonitorProvider>(context, listen: false);
    provider.stopMonitoring();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('性能监控'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'CPU'),
            Tab(text: '内存'),
            Tab(text: '磁盘'),
            Tab(text: '网络'),
          ],
        ),
      ),
      body: Consumer<PerformanceMonitorProvider>(
        builder: (context, provider, child) {
          final data = provider.currentPerformanceData;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildCpuTab(data),
              _buildMemoryTab(data),
              _buildDiskTab(data),
              _buildNetworkTab(data),
            ],
          );
        },
      ),
    );
  }

  /// 构建CPU监控页面
  Widget _buildCpuTab(PerformanceData data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CPU使用率概览
          _buildMetricCard(
            title: 'CPU使用率',
            value: '${data.cpu.usage.toStringAsFixed(1)}%',
            color: _getUsageColor(data.cpu.usage),
          ),
          
          const SizedBox(height: 16),
          
          // CPU温度
          _buildMetricCard(
            title: 'CPU温度',
            value: '${data.cpu.temperature.toStringAsFixed(1)}°C',
            color: _getTemperatureColor(data.cpu.temperature),
          ),
          
          const SizedBox(height: 24),
          
          // CPU使用率历史趋势
          SimpleLineChart(
            title: 'CPU使用率历史趋势',
            data: Provider.of<PerformanceMonitorProvider>(context)
                .historyData
                .map((item) => item.cpu.usage)
                .toList(),
            lineColor: Colors.blue,
            maxY: 100.0,
          ),
          
          const SizedBox(height: 24),
          
          // 各核心使用率
          Text(
            '核心使用率',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: List.generate(data.cpu.coreUsages.length, (index) {
              final usage = data.cpu.coreUsages[index];
              return _buildCoreUsageCard(
                coreIndex: index + 1,
                usage: usage,
              );
            }),
          ),
        ],
      ),
    );
  }

  /// 构建内存监控页面
  Widget _buildMemoryTab(PerformanceData data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 内存使用率概览
          _buildMetricCard(
            title: '内存使用率',
            value: '${data.memory.usagePercentage.toStringAsFixed(1)}%',
            color: _getUsageColor(data.memory.usagePercentage),
          ),
          
          const SizedBox(height: 16),
          
          // 内存使用详情
          Row(
            children: [
              Expanded(
                child: _buildMemoryDetailCard(
                  title: '已使用',
                  value: _formatBytes(data.memory.used),
                  color: Colors.red,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMemoryDetailCard(
                  title: '可用',
                  value: _formatBytes(data.memory.available),
                  color: Colors.green,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // 内存使用率历史趋势
          SimpleLineChart(
            title: '内存使用率历史趋势',
            data: Provider.of<PerformanceMonitorProvider>(context)
                .historyData
                .map((item) => item.memory.usagePercentage)
                .toList(),
            lineColor: Colors.green,
            maxY: 100.0,
          ),
          
          const SizedBox(height: 24),
          
          // 内存使用饼图
          SimplePieChart(
            title: '内存使用分布',
            data: [
              ChartData(
                label: '已使用',
                value: data.memory.usagePercentage,
                color: Colors.red,
              ),
              ChartData(
                label: '可用',
                value: (100 - data.memory.usagePercentage).toDouble(),
                color: Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建磁盘监控页面
  Widget _buildDiskTab(PerformanceData data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 磁盘列表
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.disks.length,
            itemBuilder: (context, index) {
              final disk = data.disks[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${disk.name} (${disk.path})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('使用率: ${disk.usagePercentage.toStringAsFixed(1)}%'),
                            Text('总容量: ${_formatBytes(disk.total)}'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: disk.usagePercentage / 100,
                          backgroundColor: Colors.grey[300],
                          color: _getUsageColor(disk.usagePercentage),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildDiskSpeedItem('读取速度', disk.readSpeed),
                            _buildDiskSpeedItem('写入速度', disk.writeSpeed),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// 构建网络监控页面
  Widget _buildNetworkTab(PerformanceData data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 网络接口列表
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.networks.length,
            itemBuilder: (context, index) {
              final network = data.networks[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              network.interfaceName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            _buildConnectionStatus(network.isConnected),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildNetworkSpeedCard(
                              title: '上传速度',
                              value: _formatBytes(network.uploadSpeed),
                              suffix: '/s',
                              color: Colors.green,
                            ),
                            _buildNetworkSpeedCard(
                              title: '下载速度',
                              value: _formatBytes(network.downloadSpeed),
                              suffix: '/s',
                              color: Colors.blue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildNetworkSpeedCard(
                              title: '总上传',
                              value: _formatBytes(network.totalUpload),
                              color: Colors.green,
                            ),
                            _buildNetworkSpeedCard(
                              title: '总下载',
                              value: _formatBytes(network.totalDownload),
                              color: Colors.blue,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// 构建指标卡片
  Widget _buildMetricCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建内存详情卡片
  Widget _buildMemoryDetailCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建核心使用率卡片
  Widget _buildCoreUsageCard({
    required int coreIndex,
    required double usage,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '核心 $coreIndex',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${usage.toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: _getUsageColor(usage),
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: usage / 100,
              backgroundColor: Colors.grey[300],
              color: _getUsageColor(usage),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建磁盘速度项
  Widget _buildDiskSpeedItem(String title, double speed) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          '${_formatBytes(speed)}/s',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  /// 构建网络速度卡片
  Widget _buildNetworkSpeedCard({
    required String title,
    required String value,
    String suffix = '',
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Text(
          '$value$suffix',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  /// 构建连接状态
  Widget _buildConnectionStatus(bool isConnected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isConnected ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isConnected ? '已连接' : '未连接',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// 根据使用率获取颜色
  Color _getUsageColor(double usage) {
    if (usage < 50) return Colors.green;
    if (usage < 80) return Colors.orange;
    return Colors.red;
  }

  /// 根据温度获取颜色
  Color _getTemperatureColor(double temperature) {
    if (temperature < 60) return Colors.green;
    if (temperature < 80) return Colors.orange;
    return Colors.red;
  }

  /// 格式化字节数
  String _formatBytes(double bytes) {
    final int bytesInt = bytes.toInt();
    if (bytesInt < 1024) return '$bytesInt B';
    if (bytesInt < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytesInt < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
