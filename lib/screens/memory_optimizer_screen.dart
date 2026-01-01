// 文件 memory_optimizer_screen.dart
// 版本: 1.0.12
// 更新日期: 2026-01-01 12:30
// 作者: Sut
// 描述: 内存优化屏幕组件，用于显示内存使用状态和提供优化功能

import 'package:flutter/material.dart';
import '../modules/memory_cleaner.dart';
import '../widgets/card_widget.dart';

/// 内存优化屏幕
class MemoryOptimizerScreen extends StatefulWidget {
  const MemoryOptimizerScreen({Key? key}) : super(key: key);

  @override
  MemoryOptimizerScreenState createState() => MemoryOptimizerScreenState();
}

class MemoryOptimizerScreenState extends State<MemoryOptimizerScreen> {
  /// 内存清理服务实例
  final MemoryCleanupService _memoryCleanupService = MemoryCleanupService();

  /// 内存监控服务实例
  final MemoryMonitorService _memoryMonitorService = MemoryMonitorService();

  /// 当前内存使用状态
  MemoryUsage? _currentMemoryUsage;

  /// 是否正在清理内存
  bool _isCleaning = false;

  /// 清理结果
  MemoryCleanupResult? _cleanupResult;

  /// 优化结果
  MemoryOptimizationResult? _optimizationResult;

  @override
  void initState() {
    super.initState();
    _loadMemoryUsage();
    // 开始监听内存使用状态变化
    _memoryMonitorService.startMonitoring(interval: 5000);
    _memoryMonitorService.memoryUsageStream.listen((usage) {
      setState(() {
        _currentMemoryUsage = usage;
      });
    });
  }

  @override
  void dispose() {
    _memoryMonitorService.stopMonitoring();
    _memoryMonitorService.dispose();
    super.dispose();
  }

  /// 加载内存使用状态
  Future<void> _loadMemoryUsage() async {
    try {
      final usage = await _memoryMonitorService.getMemoryUsage();
      setState(() {
        _currentMemoryUsage = usage;
      });
    } catch (e) {
      print('加载内存使用状态失败: $e');
    }
  }

  /// 执行内存清理
  Future<void> _cleanupMemory(CleanupLevel level) async {
    setState(() {
      _isCleaning = true;
      _cleanupResult = null;
    });

    try {
      final result = await _memoryCleanupService.cleanupMemory(level);
      setState(() {
        _cleanupResult = result;
      });
    } catch (e) {
      print('清理内存失败: $e');
    } finally {
      setState(() {
        _isCleaning = false;
      });
    }
  }

  /// 优化内存分配
  Future<void> _optimizeMemoryAllocation() async {
    try {
      final result = await _memoryCleanupService.optimizeMemoryAllocation();
      setState(() {
        _optimizationResult = result;
      });
    } catch (e) {
      print('优化内存分配失败: $e');
      setState(() {
        _optimizationResult = MemoryOptimizationResult(
          success: false,
          optimizationType: 'memory',
          message: '优化内存分配失败: $e',
          changesMade: [],
          startTime: DateTime.now(),
          endTime: DateTime.now(),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1E1E),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            const Text(
              '内存优化',
              style: TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16.0),

            // 内存使用状态卡片
            _buildDetailCard(
              title: '内存使用状态',
              child: _currentMemoryUsage != null
                  ? Column(
                      children: [
                        // 内存使用进度条
                        _buildMemoryProgressBar(),
                        const SizedBox(height: 16.0),
                        // 内存使用详情
                        _buildMemoryDetails(),
                      ],
                    )
                  : const Center(
                      child: CircularProgressIndicator(),
                    ),
            ),
            const SizedBox(height: 16.0),

            // 内存清理卡片
            _buildDetailCard(
              title: '内存清理',
              child: Column(
                children: [
                  // 清理级别选择
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildCleanupButton(
                        level: CleanupLevel.light,
                        title: '快速清理',
                        icon: Icons.cleaning_services,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 16.0),
                      _buildCleanupButton(
                        level: CleanupLevel.medium,
                        title: '标准清理',
                        icon: Icons.cleaning_services,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 16.0),
                      _buildCleanupButton(
                        level: CleanupLevel.deep,
                        title: '深度清理',
                        icon: Icons.cleaning_services,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.0),
                  // 清理结果
                  if (_cleanupResult != null) _buildCleanupResult(),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 内存优化卡片
            _buildDetailCard(
              title: '内存优化',
              child: Column(
                children: [
                  // 内存优化按钮
                  ElevatedButton.icon(
                    onPressed: _optimizeMemoryAllocation,
                    icon: const Icon(Icons.memory),
                    label: const Text('优化内存分配'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      textStyle: const TextStyle(fontSize: 16),
                      backgroundColor: const Color(0xFF4A90E2),
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  // 优化结果
                  if (_optimizationResult != null) _buildOptimizationResult(),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 优化建议卡片
            _buildDetailCard(
              title: '优化建议',
              child: _buildOptimizationSuggestions(),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建内存使用进度条
  Widget _buildMemoryProgressBar() {
    final usagePercent = _currentMemoryUsage!.memoryUsagePercent;
    final isHighUsage = usagePercent > 80;
    final isMediumUsage = usagePercent > 50 && usagePercent <= 80;

    return Column(
      children: [
        Text(
          '物理内存使用率: ${usagePercent.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12.0),
        LinearProgressIndicator(
          value: usagePercent / 100,
          backgroundColor: const Color(0xFF333333),
          valueColor: AlwaysStoppedAnimation<Color>(
            isHighUsage
                ? Colors.red
                : isMediumUsage
                    ? Colors.orange
                    : Colors.green,
          ),
          minHeight: 12.0,
          borderRadius: BorderRadius.circular(6.0),
        ),
        const SizedBox(height: 8.0),
        Text(
          '虚拟内存使用率: ${_currentMemoryUsage!.swapUsagePercent.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontSize: 14.0,
            color: Color(0xFFB0B0B0),
          ),
        ),
      ],
    );
  }

  /// 格式化内存大小
  String _formatSize(int bytes) {
    if (bytes == 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = (bytes.toString().length - 1) ~/ 3;
    double size = bytes / (1 << (i * 10));
    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }

  /// 构建内存使用详情
  Widget _buildMemoryDetails() {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16.0,
      mainAxisSpacing: 16.0,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildInfoCard(
          title: '总物理内存',
          value: _formatSize(_currentMemoryUsage!.totalMemory),
          icon: Icons.memory,
          color: Colors.blue,
        ),
        _buildInfoCard(
          title: '可用物理内存',
          value: _formatSize(_currentMemoryUsage!.availableMemory),
          icon: Icons.storage,
          color: Colors.green,
        ),
        _buildInfoCard(
          title: '已用物理内存',
          value: _formatSize(_currentMemoryUsage!.usedMemory),
          icon: Icons.memory,
          color: Colors.orange,
        ),
        _buildInfoCard(
          title: '总虚拟内存',
          value: _formatSize(_currentMemoryUsage!.swapTotal),
          icon: Icons.sd_storage,
          color: Colors.purple,
        ),
      ],
    );
  }

  /// 构建信息卡片
  Widget _buildInfoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFF444444)),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8.0),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.0,
                  color: Color(0xFFB0B0B0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// 构建清理按钮
  Widget _buildCleanupButton({
    required CleanupLevel level,
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: _isCleaning ? null : () => _cleanupMemory(level),
        icon: Icon(icon, color: Colors.white),
        label: Text(title, style: const TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12),
          textStyle: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  /// 构建清理结果
  Widget _buildCleanupResult() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: _cleanupResult!.success
            ? Colors.green.withValues(alpha: 51)
            : Colors.red.withValues(alpha: 51),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: _cleanupResult!.success ? Colors.green : Colors.red,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _cleanupResult!.success ? '清理成功' : '清理失败',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: _cleanupResult!.success ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            '释放内存: ${_formatSize(_cleanupResult!.freedMemory)}',
            style: const TextStyle(fontSize: 14.0, color: Colors.white),
          ),
          Text(
            '清理前可用: ${_formatSize(_cleanupResult!.beforeCleanupAvailable)}',
            style: const TextStyle(fontSize: 14.0, color: Color(0xFFB0B0B0)),
          ),
          Text(
            '清理后可用: ${_formatSize(_cleanupResult!.afterCleanupAvailable)}',
            style: const TextStyle(fontSize: 14.0, color: Color(0xFFB0B0B0)),
          ),
          Text(
            '耗时: ${_cleanupResult!.endTime.difference(_cleanupResult!.startTime).inSeconds} 秒',
            style: const TextStyle(fontSize: 14.0, color: Color(0xFFB0B0B0)),
          ),
        ],
      ),
    );
  }

  /// 构建优化结果
  Widget _buildOptimizationResult() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: _optimizationResult!.success
            ? Colors.green.withValues(alpha: 51)
            : Colors.red.withValues(alpha: 51),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: _optimizationResult!.success ? Colors.green : Colors.red,
          width: 1,
        ),
      ),
      child: Text(
        _optimizationResult!.message,
        style: TextStyle(
          fontSize: 14.0,
          color: _optimizationResult!.success ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  /// 构建优化建议
  Widget _buildOptimizationSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSuggestionItem(
          title: '定期清理内存',
          description: '建议每周执行一次深度清理，保持系统流畅',
          icon: Icons.schedule,
        ),
        _buildSuggestionItem(
          title: '关闭不必要的程序',
          description: '关闭不使用的后台程序，释放内存资源',
          icon: Icons.close,
        ),
        _buildSuggestionItem(
          title: '优化启动项',
          description: '减少不必要的启动程序，降低开机内存占用',
          icon: Icons.settings,
        ),
        _buildSuggestionItem(
          title: '升级硬件',
          description: '如果内存使用率经常超过80%，建议考虑升级内存',
          icon: Icons.upgrade,
        ),
      ],
    );
  }

  /// 构建建议项
  Widget _buildSuggestionItem({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF4A90E2)),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: Color(0xFFB0B0B0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  /// 构建详细信息卡片
  Widget _buildDetailCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFF444444)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16.0),
          child,
        ],
      ),
    );
  }
}