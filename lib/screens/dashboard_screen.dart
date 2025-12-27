// 文件 dashboard_screen.dart
// 版本: 1.0.11
// 更新日期: 2025-12-27
// 作者: Sut
// 描述: 仪表盘屏幕组件，用于显示系统概览信息

import 'dart:math';
import 'package:flutter/material.dart';
import '../modules/system_info_monitor.dart';
import '../modules/performance_monitor.dart';
import '../services/memory_cleanup_service.dart';
import '../modules/disk_space_analyzer.dart';
import '../widgets/card_widget.dart';
import '../models/system_info.dart';

/// 仪表盘屏幕
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  /// 系统信息监控器实例
  final SystemInfoMonitor _systemInfoMonitor = SystemInfoMonitor();

  /// 性能监控器实例
  final PerformanceMonitor _performanceMonitor = PerformanceMonitor();

  /// 内存清理器实例
  final MemoryCleanupService _memoryCleanupService = MemoryCleanupService();

  /// 磁盘空间分析器实例
  final DiskSpaceAnalyzer _diskSpaceAnalyzer = DiskSpaceAnalyzer();

  /// 系统信息
  SystemOverview? _systemInfo;

  /// CPU 使用率
  double _cpuUsage = 0.0;

  /// 内存使用率
  double _memoryUsage = 0.0;

  /// 磁盘使用率
  double _diskUsage = 0.0;

  /// 是否正在加载数据
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDashboardInfo();
    _startMonitoring();
  }

  @override
  void dispose() {
    _stopMonitoring();
    super.dispose();
  }

  /// 加载仪表盘信息
  Future<void> _loadDashboardInfo() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 并行加载各种系统信息
      final systemOverviewFuture = _systemInfoMonitor.getSystemOverview();
      final cpuInfoFuture = _systemInfoMonitor.getCpuInfo();
      final memoryInfoFuture = _systemInfoMonitor.getMemoryInfo();
      final diskInfoFuture = _diskSpaceAnalyzer.getDiskInfo();

      final results = await Future.wait([
        systemOverviewFuture,
        cpuInfoFuture,
        memoryInfoFuture,
        diskInfoFuture
      ]);

      setState(() {
        _systemInfo = results[0] as SystemOverview;
        final List<dynamic> disks = results[3] as List;
        if (disks.isNotEmpty) {
          final SystemDiskInfo disk = disks[0] as SystemDiskInfo;
          if (disk.totalSize > 0) {
            _diskUsage = (disk.usedSize / disk.totalSize) * 100;
          }
        }
      });
    } catch (e) {
      print('加载仪表盘信息失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 开始监控系统性能
  void _startMonitoring() {
    // 初始化性能监控器
    _performanceMonitor.initialize().then((_) {
      // 监听 CPU 使用率变化
      _performanceMonitor.cpuDataStream.listen((data) {
        setState(() {
          _cpuUsage = data.usage;
        });
      });
    });
  }

  /// 停止监控系统性能
  void _stopMonitoring() {
    _performanceMonitor.close();
  }

  /// 格式化字节大小
  String _formatBytes(int bytes, {int decimals = 2}) {
    if (bytes == 0) return '0 B';
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    final i = (log(bytes.abs().toDouble()) / log(k)).floor();
    return '${(bytes.abs() / pow(k, i).toDouble()).toStringAsFixed(decimals)} ${sizes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SysMaster-Pro'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardInfo,
            tooltip: '刷新仪表盘信息',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 系统概览卡片
            CardWidget(
              title: '系统概览',
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _systemInfo != null
                      ? _buildSystemOverview()
                      : const Center(child: Text('加载系统信息失败')),
            ),
            const SizedBox(height: 16.0),

            // 性能监控卡片
            CardWidget(
              title: '性能监控',
              child: _buildPerformanceMonitoring(),
            ),
            const SizedBox(height: 16.0),

            // 快捷操作卡片
            CardWidget(
              title: '快捷操作',
              child: _buildQuickActions(),
            ),
            const SizedBox(height: 16.0),

            // 系统状态卡片
            CardWidget(
              title: '系统状态',
              child: _buildSystemStatus(),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建系统概览
  Widget _buildSystemOverview() {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16.0,
      mainAxisSpacing: 16.0,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildInfoCard(
          title: '系统名称',
          value: 'Windows',
          icon: Icons.computer,
          color: Colors.blue,
        ),
        _buildInfoCard(
          title: '版本',
          value: 'Unknown',
          icon: Icons.info,
          color: Colors.green,
        ),
        _buildInfoCard(
          title: 'CPU 型号',
          value: 'Unknown',
          icon: Icons.memory,
          color: Colors.orange,
        ),
        _buildInfoCard(
          title: '内存容量',
          value: 'Unknown',
          icon: Icons.sd_storage,
          color: Colors.purple,
        ),
      ],
    );
  }

  /// 构建性能监控
  Widget _buildPerformanceMonitoring() {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 3,
      crossAxisSpacing: 16.0,
      mainAxisSpacing: 16.0,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildPerformanceCard(
          title: 'CPU 使用率',
          value: '${_cpuUsage.toStringAsFixed(1)}%',
          progress: _cpuUsage / 100,
          color: Colors.blue,
        ),
        _buildPerformanceCard(
          title: '内存使用率',
          value: '${_memoryUsage.toStringAsFixed(1)}%',
          progress: _memoryUsage / 100,
          color: Colors.green,
        ),
        _buildPerformanceCard(
          title: '磁盘使用率',
          value: '${_diskUsage.toStringAsFixed(1)}%',
          progress: _diskUsage / 100,
          color: Colors.orange,
        ),
      ],
    );
  }

  /// 构建快捷操作
  Widget _buildQuickActions() {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 4,
      crossAxisSpacing: 16.0,
      mainAxisSpacing: 16.0,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildActionCard(
          title: '清理内存',
          icon: Icons.cleaning_services,
          color: Colors.green,
          onTap: () {
            // 跳转到内存优化页面
            print('跳转到内存优化页面');
          },
        ),
        _buildActionCard(
          title: '系统优化',
          icon: Icons.auto_fix_high,
          color: Colors.blue,
          onTap: () {
            // 跳转到系统优化页面
            print('跳转到系统优化页面');
          },
        ),
        _buildActionCard(
          title: '性能监控',
          icon: Icons.bar_chart,
          color: Colors.orange,
          onTap: () {
            // 跳转到性能监控页面
            print('跳转到性能监控页面');
          },
        ),
        _buildActionCard(
          title: '磁盘管理',
          icon: Icons.storage,
          color: Colors.purple,
          onTap: () {
            // 跳转到磁盘管理页面
            print('跳转到磁盘管理页面');
          },
        ),
      ],
    );
  }

  /// 构建系统状态
  Widget _buildSystemStatus() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '系统状态',
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            Chip(
              label: Text('正常运行'),
              backgroundColor: Colors.green,
              labelStyle: TextStyle(color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 12.0),
        Text('系统已运行: 0 天 0 小时 0 分钟'),
        const SizedBox(height: 8.0),
        Text('最后重启: ${DateTime.now().toString().substring(0, 19)}'),
        const SizedBox(height: 12.0),
        ElevatedButton.icon(
          onPressed: _loadDashboardInfo,
          icon: Icon(Icons.refresh),
          label: Text('刷新状态'),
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
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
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
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Text(
              value,
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// 构建性能卡片
  Widget _buildPerformanceCard({
    required String title,
    required String value,
    required double progress,
    required Color color,
  }) {
    final isHighUsage = progress > 0.8;
    final isMediumUsage = progress > 0.5 && progress <= 0.8;
    final progressColor = isHighUsage
        ? Colors.red
        : isMediumUsage
            ? Colors.orange
            : color;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14.0,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              value,
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
                color: progressColor,
              ),
            ),
            const SizedBox(height: 8.0),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 8.0,
              borderRadius: BorderRadius.circular(4.0),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建操作卡片
  Widget _buildActionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48.0, color: color),
              const SizedBox(height: 8.0),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
