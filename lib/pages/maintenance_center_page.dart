import 'dart:async';
import 'package:flutter/material.dart';
import '../providers/system_maintenance_provider.dart';
// 移除不存在的导入
// import '../modules/performance_monitor.dart';
// import '../modules/system_maintenance_scheduler.dart' show MaintenanceTaskType, MaintenanceProgress, MaintenanceResult;
import '../widgets/performance_gauge.dart';
import '../widgets/progress_dialog.dart';
import '../widgets/result_card.dart';
import 'package:provider/provider.dart';

// 使用从system_maintenance_provider导入的枚举类型，不再重新定义
// 这里不再定义本地的MaintenanceTaskType，直接使用导入的

// 不再重新定义MaintenanceProgress类，使用导入的

// 不再重新定义MaintenanceResult类，使用导入的

// 重新定义页面需要的SystemPerformanceData类
class SystemPerformanceData {
  final double cpuUsage;
  final int totalMemory;
  final int usedMemory;
  final int freeMemory;
  final double diskUsage;
  final int diskTotal;
  final int diskUsed;
  final int diskFree;
  final int networkSent;
  final int networkReceived;
  final double gpuUsage;
  final double diskReadSpeed;
  final double diskWriteSpeed;
  final DateTime timestamp;
  
  SystemPerformanceData({
    required this.cpuUsage,
    required this.totalMemory,
    required this.usedMemory,
    required this.freeMemory,
    required this.diskUsage,
    required this.diskTotal,
    required this.diskUsed,
    required this.diskFree,
    required this.networkSent,
    required this.networkReceived,
    required this.gpuUsage,
    required this.diskReadSpeed,
    required this.diskWriteSpeed,
    required this.timestamp,
  });
}

class MaintenanceCenterPage extends StatefulWidget {
  const MaintenanceCenterPage({super.key});

  @override
  State<MaintenanceCenterPage> createState() => _MaintenanceCenterPageState();
}

class _MaintenanceCenterPageState extends State<MaintenanceCenterPage> {
  late SystemPerformanceData _currentPerformance;
  bool _isRefreshing = false;
  bool _showSettingsPanel = false;
  
  @override
  void initState() {
    super.initState();
    // 使用适配函数创建初始的性能数据
    _currentPerformance = SystemPerformanceData(cpuUsage: 0.0, totalMemory: 0, usedMemory: 0, freeMemory: 0, diskUsage: 0.0, diskTotal: 0, diskUsed: 0, diskFree: 0, networkSent: 0, networkReceived: 0, gpuUsage: 0.0, diskReadSpeed: 0.0, diskWriteSpeed: 0.0, timestamp: DateTime.now());
    _loadPerformanceData();
    
    // 避免在异步操作中使用可能已释放的context
  }
  
  // 适配函数：将简单的SystemPerformanceData转换为页面需要的详细类型
  SystemPerformanceData _adaptPerformanceData(SystemPerformanceData data) {
    return SystemPerformanceData(
      cpuUsage: data.cpuUsage,
      totalMemory: 0,
      usedMemory: 0,
      freeMemory: 0,
      diskUsage: data.diskUsage,
      diskTotal: 0,
      diskUsed: 0,
      diskFree: 0,
      networkSent: 0,
      networkReceived: 0,
      gpuUsage: 0.0,
      diskReadSpeed: 0.0,
      diskWriteSpeed: 0.0,
      timestamp: DateTime.now(),
    );
  }
  
  /// 加载性能数据
  Future<void> _loadPerformanceData() async {
    try {
      // 由于SystemMaintenanceProvider中没有getCurrentPerformanceData方法，
      // 使用默认值来模拟性能数据
      if (mounted) {
        setState(() {
          // 使用默认数据
          _currentPerformance = SystemPerformanceData(
            cpuUsage: 0.0,
            totalMemory: 0,
            usedMemory: 0,
            freeMemory: 0,
            diskUsage: 0.0,
            diskTotal: 0,
            diskUsed: 0,
            diskFree: 0,
            networkSent: 0,
            networkReceived: 0,
            gpuUsage: 0.0,
            diskReadSpeed: 0.0,
            diskWriteSpeed: 0.0,
            timestamp: DateTime.now()
          );
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载性能数据失败: $e')),
        );
      }
    }
  }
  
  /// 刷新性能数据
  Future<void> _refreshPerformanceData() async {
    setState(() {
      _isRefreshing = true;
    });
    await _loadPerformanceData();
    if (mounted) {
      setState(() {
        _isRefreshing = false;
      });
    }
  }
  
  /// 执行内存清理 - 使用现有的枚举值
  void _performMemoryCleanup() {
    _showMaintenanceConfirmation(
      '内存清理',
        '此操作将清理系统内存缓存，释放内存空间。',
        [MaintenanceTaskType.memoryCleanup]
    );
  }

  /// 执行磁盘清理 - 使用现有的枚举值
  void _performDiskCleanup() {
    _showMaintenanceConfirmation(
      '磁盘清理',
        '此操作将扫描并清理系统垃圾文件，释放磁盘空间。',
        [MaintenanceTaskType.diskCleanup]
    );
  }

  /// 执行系统优化 - 使用现有的枚举值
  void _performSystemOptimization() {
    _showMaintenanceConfirmation(
      '系统优化',
        '此操作将优化系统设置，清理临时文件和浏览器缓存。',
        [MaintenanceTaskType.systemOptimization]
    );
  }

  /// 执行全面维护 - 使用现有的枚举值
  void _performFullMaintenance() {
    _showMaintenanceConfirmation(
      '全面维护',
      '此操作将执行内存清理、磁盘清理和系统优化，可能需要一些时间。',
      [MaintenanceTaskType.memoryCleanup, MaintenanceTaskType.diskCleanup, MaintenanceTaskType.systemOptimization]
    );
  }
  
  /// 显示维护确认对话框
  void _showMaintenanceConfirmation(String title, String message, List<MaintenanceTaskType> tasks) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _executeMaintenanceTasks(tasks);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
  
  /// 执行维护任务
  void _executeMaintenanceTasks(List<MaintenanceTaskType> tasks) {
    if (!mounted) return;
    final provider = Provider.of<SystemMaintenanceProvider>(context, listen: false);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StreamBuilder<MaintenanceProgress>(
            stream: provider.progressStream, // 使用我们在provider中定义的进度流
          builder: (context, snapshot) {
            final progress = snapshot.data ?? MaintenanceProgress(
              progress: 0,
              currentTask: '准备中',
              isCompleted: false
            );
            
            return ProgressDialog(
              title: '系统维护',
              message: progress.status, // 使用status而不是statusMessage
              progress: progress.progress.toDouble(),
              actions: [
                TextButton(
                  onPressed: () {
                    if (provider.isMaintenanceRunning) {
                      provider.stopMaintenance();
                    }
                    if (mounted) Navigator.pop(context);
                  },
                  child: const Text('取消'),
                ),
              ],
            );
          },
        );
      },
    );
    
    // 执行维护任务
    provider.performMaintenance();
    
    // 监听结果
    provider.resultStream.listen((result) { // 使用provider中的结果流
      if (!mounted) return;
      Navigator.pop(context); // 关闭进度对话框
      _showMaintenanceResult(result);
    });
  }
  
  /// 显示维护结果
  void _showMaintenanceResult(MaintenanceResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(result.success ? '维护成功' : '维护失败'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(result.success 
              ? '系统维护已完成' 
              : '系统维护遇到错误: ${result.message}'), // 使用message而不是errorMessage
            if (result.success) ...[
              const SizedBox(height: 12),
              Text('维护任务: ${_getTaskTypeName(result.taskType)}'),
              Text('完成时间: ${result.timestamp.toString().substring(0, 19)}'),
            ],
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _refreshPerformanceData(); // 刷新性能数据
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
  
  // 获取任务类型的显示名称
  String _getTaskTypeName(MaintenanceTaskType type) {
      switch (type) {
        case MaintenanceTaskType.memoryCleanup:
          return '内存清理';
        case MaintenanceTaskType.diskCleanup:
          return '磁盘清理';
        case MaintenanceTaskType.systemOptimization:
          return '系统优化';
        case MaintenanceTaskType.systemScan:
          return '系统扫描';
      default:
        return '未知任务';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('维护中心'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshPerformanceData,
            tooltip: '刷新数据',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => setState(() => _showSettingsPanel = !_showSettingsPanel),
            tooltip: '设置',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 性能概览卡片
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '系统性能',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    _buildPerformanceGauges(),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // 维护操作按钮
            Text(
              '维护操作',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 1,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _buildMaintenanceButton(
                  '内存清理',
                  Icons.memory,
                  Colors.blue,
                  _performMemoryCleanup,
                ),
                _buildMaintenanceButton(
                  '磁盘清理',
                  Icons.storage,
                  Colors.orange,
                  _performDiskCleanup,
                ),
                _buildMaintenanceButton(
                  '系统优化',
                  Icons.system_update_alt,
                  Colors.green,
                  _performSystemOptimization,
                ),
                _buildMaintenanceButton(
                  '全面维护',
                  Icons.cleaning_services,
                  Colors.purple,
                  _performFullMaintenance,
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // 最近维护记录
            Consumer<SystemMaintenanceProvider>(
              builder: (context, provider, child) {
                return provider.resultHistory.isNotEmpty ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '最近维护记录',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.resultHistory.length > 3 ? 3 : provider.resultHistory.length,
                      itemBuilder: (context, index) {
                        final result = provider.resultHistory[index];
                        return ResultCard(result: result.toMap());
                      },
                    ),
                  ],
                ) : Container();
              },
            ),
            
            // 设置面板
            if (_showSettingsPanel) _buildSettingsPanel(),
          ],
        ),
      ),
    );
  }
  
  /// 构建性能仪表盘
  Widget _buildPerformanceGauges() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        PerformanceGauge(
          label: 'CPU',
          value: _currentPerformance.cpuUsage,
          unit: '%',
          color: Colors.red,
        ),
        PerformanceGauge(
          label: '内存',
          value: _currentPerformance.totalMemory > 0 ? (_currentPerformance.usedMemory / _currentPerformance.totalMemory * 100) : 0,
          unit: '%',
          color: Colors.blue,
        ),
        PerformanceGauge(
          label: '磁盘',
          value: _currentPerformance.diskUsage,
          unit: '%',
          color: Colors.green,
        ),
        PerformanceGauge(
          label: '网络',
          value: (_currentPerformance.networkSent + _currentPerformance.networkReceived) / 1024, // 转换为KB
          unit: 'KB/s',
          color: Colors.purple,
        )
      ],
    );
  }
  
  /// 构建维护按钮
  Widget _buildMaintenanceButton(String label, IconData icon, Color color, VoidCallback onPressed) {
    return Consumer<SystemMaintenanceProvider>(
      builder: (context, provider, child) {
        return ElevatedButton.icon(
          onPressed: provider.isMaintenanceRunning ? null : onPressed,
          icon: Icon(icon),
          label: Text(label),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontSize: 16),
          ),
        );
      },
    );
  }
  
  /// 构建设置面板
  Widget _buildSettingsPanel() {
    return Consumer<SystemMaintenanceProvider>(
      builder: (context, provider, child) {
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '自动维护设置',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('启用自动维护'),
                  value: provider.isAutoMaintenanceEnabled,
                  onChanged: (value) {
                    provider.setAutoMaintenanceEnabled(value);
                  },
                ),
                if (provider.isAutoMaintenanceEnabled) ...[
                  ListTile(
                    title: const Text('维护间隔'),
                    trailing: DropdownButton<int>(
                      value: provider.autoMaintenanceInterval, // 将Duration转换为天数
                      items: [
                        1, 3, 7, 14, 30
                      ].map((days) {
                        return DropdownMenuItem<int>(
                          value: days,
                          child: Text('$days 天'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          provider.setAutoMaintenanceInterval(value);
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
