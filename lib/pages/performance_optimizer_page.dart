// 文件名: performance_optimizer_page.dart
// 版本: 1.0.14
// 更新日期: 2025-12-21
// 作者: Sut
// 描述: SysMaster-Pro 性能优化页面

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/performance_optimizer_provider.dart';

class PerformanceOptimizerPage extends StatefulWidget {
  const PerformanceOptimizerPage({Key? key}) : super(key: key);

  @override
  State<PerformanceOptimizerPage> createState() => _PerformanceOptimizerPageState();
}

class _PerformanceOptimizerPageState extends State<PerformanceOptimizerPage> {
  // 初始化性能优化Provider
  @override
  void initState() {
    super.initState();
    // 初始化性能优化服务
    final optimizerProvider = Provider.of<PerformanceOptimizerProvider>(context, listen: false);
    optimizerProvider.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('性能优化'),
        centerTitle: true,
      ),
      body: Consumer<PerformanceOptimizerProvider>(
        builder: (context, provider, child) {
          final state = provider.state;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 优化状态卡片
                _buildOptimizationStatusCard(state),
                const SizedBox(height: 20),
                
                // 实时性能统计
                const Text(
                  '实时性能统计',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildPerformanceStats(state),
                const SizedBox(height: 20),
                
                // 性能图表
                const Text(
                  '性能监控图表',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildPerformanceCharts(state),
                const SizedBox(height: 20),
                
                // 优化操作按钮
                _buildOptimizationActions(provider),
                const SizedBox(height: 20),
                
                // 最近优化结果
                const Text(
                  '最近优化结果',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildOptimizationResults(state),
              ],
            ),
          );
        },
      ),
    );
  }

  // 构建优化状态卡片
  Widget _buildOptimizationStatusCard(PerformanceOptimizerState state) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '优化状态',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (state.isOptimizing) ...[
                  const CircularProgressIndicator(strokeWidth: 2),
                ] else if (state.optimizationComplete) ...[
                  const Icon(Icons.check_circle, color: Colors.green),
                ] else ...[
                  const Icon(Icons.info_outline, color: Colors.blue),
                ],
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: state.optimizationProgress,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
            const SizedBox(height: 10),
            Text(
              state.isOptimizing 
                  ? '正在优化: ${state.currentOptimizationStep}'
                  : state.optimizationComplete
                      ? '优化完成！'
                      : '准备就绪',
              style: TextStyle(
                color: state.isOptimizing ? Colors.blue : 
                       state.optimizationComplete ? Colors.green : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建性能统计
  Widget _buildPerformanceStats(PerformanceOptimizerState state) {
    if (state.latestStatistics == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final stats = state.latestStatistics!;

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildStatCard(
          title: 'CPU使用率',
          value: '${stats.cpuUsage.toStringAsFixed(1)}%',
          icon: Icons.memory,
          color: Colors.blue,
        ),
        _buildStatCard(
          title: '内存使用率',
          value: '${stats.memoryUsage.usagePercentage.toStringAsFixed(1)}%',
          icon: Icons.memory,
          color: Colors.green,
        ),
        _buildStatCard(
          title: '磁盘使用率',
          value: '${stats.diskUsage.toStringAsFixed(1)}%',
          icon: Icons.storage,
          color: Colors.orange,
        ),
        _buildStatCard(
          title: '网络速度',
          value: '${(stats.networkSpeed.download / 1024 / 1024).toStringAsFixed(1)} MB/s',
          icon: Icons.network_check,
          color: Colors.purple,
        ),
      ],
    );
  }

  // 构建统计卡片
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // 构建性能图表
  Widget _buildPerformanceCharts(PerformanceOptimizerState state) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        const FlSpot(0, 0),
                        const FlSpot(1, 25),
                        const FlSpot(2, 45),
                        const FlSpot(3, 30),
                        const FlSpot(4, 50),
                        const FlSpot(5, 40),
                        const FlSpot(6, 60),
                      ],
                      isCurved: true,
                      color: Colors.blue,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(show: true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text('CPU使用率趋势图', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // 构建优化操作按钮
  Widget _buildOptimizationActions(PerformanceOptimizerProvider provider) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: provider.state.isOptimizing 
                  ? null 
                  : () => provider.optimizeSystem(),
              icon: const Icon(Icons.optimize),
              label: const Text('全面系统优化'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: provider.state.isOptimizing
                  ? null
                  : () => provider.cleanupMemory(),
              icon: const Icon(Icons.cleaning_services),
              label: const Text('内存清理'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
                backgroundColor: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => provider.resetOptimizationState(),
              icon: const Icon(Icons.refresh),
              label: const Text('重置状态'),
            ),
          ],
        ),
      ),
    );
  }

  // 构建优化结果
  Widget _buildOptimizationResults(PerformanceOptimizerState state) {
    if (state.lastSystemOptimizationResult == null) {
      return const Center(child: Text('暂无优化结果'));
    }

    final result = state.lastSystemOptimizationResult!;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '上次系统优化',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${result.timestamp.toString().substring(0, 19)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('状态: ${result.success ? '成功' : '失败'}'),
            if (result.memoryCleanupResult != null) ...[
              Text('释放内存: ${(result.memoryCleanupResult!.freedMemory / 1024 / 1024).toStringAsFixed(1)} MB'),
            ],
            Text('优化启动项: ${result.startupItemsOptimized} 个'),
            Text('优化视觉效果: ${result.visualEffectsOptimized ? '是' : '否'}'),
            Text('优化电源设置: ${result.powerSettingsOptimized ? '是' : '否'}'),
          ],
        ),
      ),
    );
  }
}
