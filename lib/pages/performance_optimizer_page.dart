// 鏂囦欢鍚? performance_optimizer_page.dart
// 鐗堟湰: 1.0.14
// 鏇存柊鏃ユ湡: 2025-12-21
// 浣滆€? Sut
// 鎻忚堪: SysMaster-Pro 鎬ц兘浼樺寲椤甸潰

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/performance_optimizer_provider.dart';

class PerformanceOptimizerPage extends StatefulWidget {
  const PerformanceOptimizerPage({Key? key}) : super(key: key);

  @override
  State<PerformanceOptimizerPage> createState() =>
      _PerformanceOptimizerPageState();
}

class _PerformanceOptimizerPageState extends State<PerformanceOptimizerPage> {
  // 鍒濆鍖栨€ц兘浼樺寲Provider
  @override
  void initState() {
    super.initState();
    // 鍒濆鍖栨€ц兘浼樺寲鏈嶅姟
    final optimizerProvider =
        Provider.of<PerformanceOptimizerProvider>(context, listen: false);
    optimizerProvider.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('鎬ц兘浼樺寲'),
        centerTitle: true,
        actions: [
          // 鍒锋柊鎸夐挳
          Consumer<PerformanceOptimizerProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () async {
                  await provider.updatePerformanceStatistics();
                },
                tooltip: '鍒锋柊鎬ц兘鏁版嵁',
              );
            },
          ),
        ],
      ),
      body: Consumer<PerformanceOptimizerProvider>(
        builder: (context, provider, child) {
          final state = provider.state;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 浼樺寲鐘舵€佸崱鐗?
                _buildOptimizationStatusCard(state),
                const SizedBox(height: 20),

                // 瀹炴椂鎬ц兘缁熻
                const Text(
                  '瀹炴椂鎬ц兘缁熻',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildPerformanceStats(state),
                const SizedBox(height: 20),

                // 鎬ц兘鍥捐〃
                const Text(
                  '鎬ц兘鐩戞帶鍥捐〃',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildPerformanceCharts(state),
                const SizedBox(height: 20),

                // 浼樺寲鎿嶄綔鎸夐挳
                _buildOptimizationActions(provider),
                const SizedBox(height: 20),

                // 浼樺寲寤鸿
                const Text(
                  '浼樺寲寤鸿',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildOptimizationSuggestions(state, provider),
                const SizedBox(height: 20),

                // 鏈€杩戜紭鍖栫粨鏋?
                const Text(
                  '鏈€杩戜紭鍖栫粨鏋?,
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

  // 鏋勫缓浼樺寲鐘舵€佸崱鐗?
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
                  '浼樺寲鐘舵€?,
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
                  ? '姝ｅ湪浼樺寲: ${state.currentOptimizationStep}'
                  : state.optimizationComplete
                      ? '浼樺寲瀹屾垚锛?
                      : '鍑嗗灏辩华',
              style: TextStyle(
                color: state.isOptimizing
                    ? Colors.blue
                    : state.optimizationComplete
                        ? Colors.green
                        : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 鏋勫缓鎬ц兘缁熻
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
          title: 'CPU浣跨敤鐜?,
          value: '${stats.cpuUsage.toStringAsFixed(1)}%',
          icon: Icons.memory,
          color: Colors.blue,
        ),
        _buildStatCard(
          title: '鍐呭瓨浣跨敤鐜?,
          value: '${stats.memoryUsage.usagePercentage.toStringAsFixed(1)}%',
          icon: Icons.memory,
          color: Colors.green,
        ),
        _buildStatCard(
          title: '纾佺洏浣跨敤鐜?,
          value: '${stats.diskUsage.toStringAsFixed(1)}%',
          icon: Icons.storage,
          color: Colors.orange,
        ),
        _buildStatCard(
          title: '缃戠粶閫熷害',
          value:
              '${(stats.networkSpeed.download / 1024 / 1024).toStringAsFixed(1)} MB/s',
          icon: Icons.network_check,
          color: Colors.purple,
        ),
      ],
    );
  }

  // 鏋勫缓缁熻鍗＄墖
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withAlpha(26),
            color.withAlpha(13),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(77)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withAlpha(51),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // 鏋勫缓鎬ц兘鍥捐〃
  Widget _buildPerformanceCharts(PerformanceOptimizerState state) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // CPU浣跨敤鐜囧浘琛?
            _buildLineChart(
              title: 'CPU浣跨敤鐜囪秼鍔垮浘',
              data: state.statisticsHistory.map((s) => s.cpuUsage).toList(),
              color: Colors.blue,
              maxY: 100,
              unit: '%',
            ),
            const SizedBox(height: 24),

            // 鍐呭瓨浣跨敤鐜囧浘琛?
            _buildLineChart(
              title: '鍐呭瓨浣跨敤鐜囪秼鍔垮浘',
              data: state.statisticsHistory
                  .map((s) => s.memoryUsage.usagePercentage)
                  .toList(),
              color: Colors.green,
              maxY: 100,
              unit: '%',
            ),
            const SizedBox(height: 24),

            // 纾佺洏浣跨敤鐜囧浘琛?
            _buildLineChart(
              title: '纾佺洏浣跨敤鐜囪秼鍔垮浘',
              data: state.statisticsHistory.map((s) => s.diskUsage).toList(),
              color: Colors.orange,
              maxY: 100,
              unit: '%',
            ),
          ],
        ),
      ),
    );
  }

  // 鏋勫缓鎶樼嚎鍥?
  Widget _buildLineChart({
    required String title,
    required List<double> data,
    required Color color,
    required double maxY,
    required String unit,
  }) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                drawHorizontalLine: true,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: Colors.grey.withAlpha(51),
                  strokeWidth: 1,
                ),
                getDrawingVerticalLine: (value) => FlLine(
                  color: Colors.grey.withAlpha(51),
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: false,
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        '${value.toInt()}$unit',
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
                border: Border.all(color: Colors.grey.withAlpha(77)),
              ),
              minX: 0,
              maxX: data.length.toDouble() - 1,
              minY: 0,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: List.generate(data.length, (index) {
                    return FlSpot(index.toDouble(), data[index]);
                  }),
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: color,
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: FlDotData(show: false),
                  belowBarData:
                      BarAreaData(show: true, color: color.withAlpha(26)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // 鏋勫缓浼樺寲鎿嶄綔鎸夐挳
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
              icon: const Icon(Icons.build),
              label: const Text('鍏ㄩ潰绯荤粺浼樺寲'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: provider.state.isOptimizing
                  ? null
                  : () => provider.cleanupMemory(),
              icon: const Icon(Icons.cleaning_services),
              label: const Text('鍐呭瓨娓呯悊'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
                backgroundColor: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => provider.resetOptimizationState(),
              icon: const Icon(Icons.refresh),
              label: const Text('閲嶇疆鐘舵€?'),
            ),
          ],
        ),
      ),
    );
  }

  // 鏋勫缓浼樺寲寤鸿鍒楄〃
  Widget _buildOptimizationSuggestions(
      PerformanceOptimizerState state, PerformanceOptimizerProvider provider) {
    if (state.optimizationSuggestions.isEmpty) {
      return const Center(child: Text('鏆傛棤浼樺寲寤鸿'));
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: state.optimizationSuggestions.map((suggestion) {
            return Column(
              children: [
                ListTile(
                  leading: Icon(
                    _getPriorityIcon(suggestion.priority),
                    color: _getPriorityColor(suggestion.priority),
                  ),
                  title: Text(
                    suggestion.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(suggestion.description),
                  trailing: ElevatedButton(
                    onPressed: () async {
                      await provider.executeSuggestionAction(suggestion.action);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    child: const Text('鎵ц'),
                  ),
                ),
                const Divider(height: 1),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // 鑾峰彇浼樺厛绾у浘鏍?
  IconData _getPriorityIcon(int priority) {
    switch (priority) {
      case 1:
        return Icons.error_outline;
      case 2:
        return Icons.warning_outlined;
      case 3:
        return Icons.info_outline;
      default:
        return Icons.info_outline;
    }
  }

  // 鑾峰彇浼樺厛绾ч鑹?
  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  // 鏋勫缓浼樺寲缁撴灉
  Widget _buildOptimizationResults(PerformanceOptimizerState state) {
    if (state.lastSystemOptimizationResult == null) {
      return const Center(child: Text('鏆傛棤浼樺寲缁撴灉'));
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
                  '涓婃绯荤粺浼樺寲',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${result.timestamp.toString().substring(0, 19)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('鐘舵€? ${result.success ? '鎴愬姛' : '澶辫触'}'),
            ...[
              Text(
                  '閲婃斁鍐呭瓨: ${(result.memoryCleanupResult.freedMemory / 1024 / 1024).toStringAsFixed(1)} MB'),
            ],
            Text('浼樺寲鍚姩椤? ${result.startupItemsOptimized} 涓?'),
            Text('浼樺寲瑙嗚鏁堟灉: ${result.visualEffectsOptimized ? '鏄? : '鍚?}'),
            Text('浼樺寲鐢垫簮璁剧疆: ${result.powerSettingsOptimized ? '鏄? : '鍚?}'),
          ],
        ),
      ),
    );
  }
}

