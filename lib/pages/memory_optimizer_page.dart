/// 文件名: memory_optimizer_page.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-04

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

import 'dart:async';

import 'package:flutter/material.dart';

import '../services/memory_cleanup_service.dart';

import '../models/cleanup_history.dart' show CleanupLevel;

/// 内存优化页面

class MemoryOptimizerPage extends StatefulWidget {

  const MemoryOptimizerPage({Key? key}) : super(key: key);

  @override

  State<MemoryOptimizerPage> createState() => _MemoryOptimizerPageState();

}

class _MemoryOptimizerPageState extends State<MemoryOptimizerPage> {

  final MemoryMonitorService _memoryMonitorService = MemoryMonitorService();

  final MemoryCleanupService _memoryCleanupService = MemoryCleanupService();

  // 内存使用情况

  MemoryUsage? _memoryUsage;

  // 内存详情

  MemoryDetails? _memoryDetails;

  // 进程内存占用列表

  List<ProcessMemoryUsage> _processMemoryList = [];

  // 加载状态

  bool _isLoading = false;

  // 更新定时器

  Timer? _updateTimer;

  @override

  void initState() {

    super.initState();

    _loadInitialData();

    _startMonitoring();

  }

  @override

  void dispose() {

    _stopMonitoring();

    _memoryMonitorService.dispose();

    super.dispose();

  }

  /// 加载初始数据

  Future<void> _loadInitialData() async {

    try {

      setState(() {

        _isLoading = true;

      });

      // 获取内存使用情况

      final memoryUsage = await _memoryMonitorService.getMemoryUsage();

      // 获取内存详情

      final memoryDetails = await _memoryMonitorService.getMemoryDetails();

      // 获取进程内存占用

      final processMemoryList =

          await _memoryMonitorService.getProcessMemoryUsage();

      setState(() {

        _memoryUsage = memoryUsage;

        _memoryDetails = memoryDetails;

        _processMemoryList = processMemoryList;

        _isLoading = false;

      });

    } catch (e) {

      setState(() {

        _isLoading = false;

      });

      _showErrorDialog('加载数据失败: $e');

    }

  }

  /// 开始监控

  void _startMonitoring() {

    // 启动内存监控服务

    _memoryMonitorService.startMonitoring(interval: 1000);

    // 监听内存使用情况变化

    _memoryMonitorService.memoryUsageStream.listen((memoryUsage) {

      setState(() {

        _memoryUsage = memoryUsage;

      });

    });

    // 定期更新进程内存占用列表

    _updateTimer = Timer.periodic(const Duration(seconds: 5), (timer) {

      _updateProcessMemoryList();

    });

  }

  /// 停止监控

  void _stopMonitoring() {

    _memoryMonitorService.stopMonitoring();

    _updateTimer?.cancel();

  }

  /// 更新进程内存占用列表

  Future<void> _updateProcessMemoryList() async {

    try {

      final processMemoryList =

          await _memoryMonitorService.getProcessMemoryUsage();

      setState(() {

        _processMemoryList = processMemoryList;

      });

    } catch (e) {

      // 忽略更新失败

    }

  }

  /// 清理内存

  Future<void> _cleanupMemory(CleanupLevel level) async {

    try {

      setState(() {

        _isLoading = true;

      });

      final result = await _memoryCleanupService.cleanupMemory(level);

      setState(() {

        _isLoading = false;

      });

      // 显示清理结果

      _showCleanupResultDialog(result);

    } catch (e) {

      setState(() {

        _isLoading = false;

      });

      _showErrorDialog('清理内存失败: $e');

    }

  }

  /// 优化内存分配

  Future<void> _optimizeMemoryAllocation() async {

    try {

      setState(() {

        _isLoading = true;

      });

      final result = await _memoryCleanupService.optimizeMemoryAllocation();

      setState(() {

        _isLoading = false;

      });

      // 显示优化结果

      _showOptimizationResultDialog(result);

    } catch (e) {

      setState(() {

        _isLoading = false;

      });

      _showErrorDialog('优化内存分配失败: $e');

    }

  }

  /// 内存碎片整理

  Future<void> _defragMemory() async {

    try {

      setState(() {

        _isLoading = true;

      });

      final result = await _memoryCleanupService.defragMemory();

      setState(() {

        _isLoading = false;

      });

      // 显示碎片整理结果

      _showDefragResultDialog(result);

    } catch (e) {

      setState(() {

        _isLoading = false;

      });

      _showErrorDialog('内存碎片整理失败: $e');

    }

  }

  /// 显示清理结果对话框

  void _showCleanupResultDialog(MemoryCleanupResult result) {

    showDialog(

      context: context,

      builder: (context) => AlertDialog(

        title: const Text('内存清理结果'),

        content: Column(

          mainAxisSize: MainAxisSize.min,

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Text('清理状态: ${result.success ? '成功' : '失败'}'),

            if (result.success) ...[

              Text('释放内存: ${MemoryUsage.formatSize(result.freedMemory)}'),

              Text(

                  '清理前使用: ${MemoryUsage.formatSize(result.beforeUsage.usedPhysical)}'),

              Text(

                  '清理后使用: ${MemoryUsage.formatSize(result.afterUsage.usedPhysical)}'),

              Text('清理耗时: ${result.duration.inSeconds}秒'),

            ],

          ],

        ),

        actions: [

          TextButton(

            onPressed: () => Navigator.pop(context),

            child: const Text('确定'),

          ),

        ],

      ),

    );

  }

  /// 显示优化结果对话框

  void _showOptimizationResultDialog(MemoryOptimizationResult result) {

    showDialog(

      context: context,

      builder: (context) => AlertDialog(

        title: const Text('内存优化结果'),

        content: Column(

          mainAxisSize: MainAxisSize.min,

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Text('优化状态: ${result.success ? '成功' : '失败'}'),

            if (result.message.isNotEmpty) Text('结果信息: ${result.message}'),

          ],

        ),

        actions: [

          TextButton(

            onPressed: () => Navigator.pop(context),

            child: const Text('确定'),

          ),

        ],

      ),

    );

  }

  /// 显示碎片整理结果对话框

  void _showDefragResultDialog(MemoryDefragResult result) {

    showDialog(

      context: context,

      builder: (context) => AlertDialog(

        title: const Text('内存碎片整理结果'),

        content: Column(

          mainAxisSize: MainAxisSize.min,

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Text('整理状态: ${result.success ? '成功' : '失败'}'),

            if (result.message.isNotEmpty) Text('结果信息: ${result.message}'),

          ],

        ),

        actions: [

          TextButton(

            onPressed: () => Navigator.pop(context),

            child: const Text('确定'),

          ),

        ],

      ),

    );

  }

  /// 显示错误对话框

  void _showErrorDialog(String message) {

    showDialog(

      context: context,

      builder: (context) => AlertDialog(

        title: const Text('错误'),

        content: Text(message),

        actions: [

          TextButton(

            onPressed: () => Navigator.pop(context),

            child: const Text('确定'),

          ),

        ],

      ),

    );

  }

  /// 构建内存使用情况卡片

  Widget _buildMemoryUsageCard() {

    if (_memoryUsage == null) {

      return const Center(child: CircularProgressIndicator());

    }

    final usedPhysicalPercent = _memoryUsage!.physicalUsagePercent;

    final usedVirtualPercent = _memoryUsage!.virtualUsagePercent;

    return Card(

      elevation: 2,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(

              '内存使用情况',

              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),

            ),

            const SizedBox(height: 16),

            // 物理内存

            _buildMemoryBar(

              title: '物理内存',

              used: _memoryUsage!.usedPhysical,

              total: _memoryUsage!.totalPhysical,

              percent: usedPhysicalPercent,

              color: Colors.blue,

            ),

            const SizedBox(height: 16),

            // 虚拟内存

            _buildMemoryBar(

              title: '虚拟内存',

              used: _memoryUsage!.usedVirtual,

              total: _memoryUsage!.totalVirtual,

              percent: usedVirtualPercent,

              color: Colors.green,

            ),

            const SizedBox(height: 16),

            // 内存详情

            Row(

              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [

                _buildMemoryDetailItem(

                  title: '已用物理内存',

                  value: MemoryUsage.formatSize(_memoryUsage!.usedPhysical),

                ),

                _buildMemoryDetailItem(

                  title: '可用物理内存',

                  value: MemoryUsage.formatSize(_memoryUsage!.freePhysical),

                ),

                _buildMemoryDetailItem(

                  title: '已用虚拟内存',

                  value: MemoryUsage.formatSize(_memoryUsage!.usedVirtual),

                ),

                _buildMemoryDetailItem(

                  title: '可用虚拟内存',

                  value: MemoryUsage.formatSize(_memoryUsage!.freeVirtual),

                ),

              ],

            ),

          ],

        ),

      ),

    );

  }

  /// 构建内存使用条

  Widget _buildMemoryBar({

    required String title,

    required int used,

    required int total,

    required double percent,

    required Color color,

  }) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Row(

          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [

            Text(title),

            Text('${percent.toStringAsFixed(1)}%'),

          ],

        ),

        const SizedBox(height: 4),

        LinearProgressIndicator(

          value: percent / 100,

          backgroundColor: Colors.grey[200],

          valueColor: AlwaysStoppedAnimation<Color>(color),

          minHeight: 12,

        ),

        const SizedBox(height: 4),

        Text(

          '${MemoryUsage.formatSize(used)} / ${MemoryUsage.formatSize(total)}',

          style: const TextStyle(fontSize: 12, color: Colors.grey),

        ),

      ],

    );

  }

  /// 构建内存详情项

  Widget _buildMemoryDetailItem({

    required String title,

    required String value,

  }) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Text(

          title,

          style: const TextStyle(fontSize: 12, color: Colors.grey),

        ),

        Text(

          value,

          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),

        ),

      ],

    );

  }

  /// 构建内存详情卡片

  Widget _buildMemoryDetailsCard() {

    if (_memoryDetails == null) {

      return const SizedBox();

    }

    return Card(

      elevation: 2,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(

              '内存详情',

              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),

            ),

            const SizedBox(height: 16),

            Text(

              '总物理内存: ${MemoryUsage.formatSize(_memoryDetails!.totalPhysicalMemory)}',

              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),

            ),

            const SizedBox(height: 8),

            if (_memoryDetails!.memoryModules.isEmpty) ...[

              const Text('未检测到内存模块信息'),

            ] else ...[

              const Text('内存模块:'),

              const SizedBox(height: 8),

              for (int i = 0; i < _memoryDetails!.memoryModules.length; i++)

                _buildMemoryModuleItem(

                  index: i + 1,

                  module: _memoryDetails!.memoryModules[i],

                ),

            ],

          ],

        ),

      ),

    );

  }

  /// 构建内存模块项

  Widget _buildMemoryModuleItem({

    required int index,

    required MemoryModule module,

  }) {

    return Padding(

      padding: const EdgeInsets.only(bottom: 8),

      child: Container(

        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(

          color: Colors.grey[100],

          borderRadius: BorderRadius.circular(6),

        ),

        child: Row(

          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [

            Text('模块 $index'),

            Text(MemoryUsage.formatSize(module.capacity)),

            Text('${module.speed} MHz'),

            Text(module.manufacturer.isNotEmpty ? module.manufacturer : '未知'),

          ],

        ),

      ),

    );

  }

  /// 构建内存清理卡片

  Widget _buildMemoryCleanupCard() {

    return Card(

      elevation: 2,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(

              '内存清理',

              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),

            ),

            const SizedBox(height: 16),

            Row(

              mainAxisAlignment: MainAxisAlignment.spaceAround,

              children: [

                _buildCleanupButton(

                  title: '快速清理',

                  level: CleanupLevel.light,

                  color: Colors.blue,

                  icon: Icons.cleaning_services,

                ),

                _buildCleanupButton(

                  title: '标准清理',

                  level: CleanupLevel.medium,

                  color: Colors.orange,

                  icon: Icons.cleaning_services_outlined,

                ),

                _buildCleanupButton(

                  title: '深度清理',

                  level: CleanupLevel.deep,

                  color: Colors.red,

                  icon: Icons.cleaning_services,

                ),

              ],

            ),

            const SizedBox(height: 16),

            Row(

              mainAxisAlignment: MainAxisAlignment.spaceAround,

              children: [

                _buildActionButton(

                  title: '优化内存分配',

                  onPressed: _optimizeMemoryAllocation,

                  color: Colors.green,

                  icon: Icons.speed,

                ),

                _buildActionButton(

                  title: '内存碎片整理',

                  onPressed: _defragMemory,

                  color: Colors.purple,

                  icon: Icons.merge,

                ),

              ],

            ),

          ],

        ),

      ),

    );

  }

  /// 构建清理按钮

  Widget _buildCleanupButton({

    required String title,

    required CleanupLevel level,

    required Color color,

    required IconData icon,

  }) {

    return ElevatedButton.icon(

      onPressed: () => _cleanupMemory(level),

      icon: Icon(icon),

      label: Text(title),

      style: ElevatedButton.styleFrom(

        backgroundColor: color,

        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),

      ),

    );

  }

  /// 构建操作按钮

  Widget _buildActionButton({

    required String title,

    required VoidCallback onPressed,

    required Color color,

    required IconData icon,

  }) {

    return ElevatedButton.icon(

      onPressed: onPressed,

      icon: Icon(icon),

      label: Text(title),

      style: ElevatedButton.styleFrom(

        backgroundColor: color,

        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),

      ),

    );

  }

  /// 构建进程内存占用列表

  Widget _buildProcessMemoryList() {

    return Card(

      elevation: 2,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(

              '进程内存占用',

              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),

            ),

            const SizedBox(height: 16),

            if (_processMemoryList.isEmpty) ...[

              const Center(child: Text('未检测到进程信息')),

            ] else ...[

              SizedBox(

                height: 300,

                child: ListView.builder(

                  itemCount: _processMemoryList.length,

                  itemBuilder: (context, index) {

                    final process = _processMemoryList[index];

                    return _buildProcessMemoryItem(process: process);

                  },

                ),

              ),

            ],

          ],

        ),

      ),

    );

  }

  /// 构建进程内存占用项

  Widget _buildProcessMemoryItem({required ProcessMemoryUsage process}) {

    return Padding(

      padding: const EdgeInsets.only(bottom: 8),

      child: Container(

        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(

          color: Colors.grey[100],

          borderRadius: BorderRadius.circular(6),

        ),

        child: Row(

          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [

            Expanded(

              child: Text(

                process.name,

                overflow: TextOverflow.ellipsis,

                style: const TextStyle(fontWeight: FontWeight.bold),

              ),

            ),

            const SizedBox(width: 16),

            Text('PID: ${process.pid}'),

            const SizedBox(width: 16),

            Text(

              MemoryUsage.formatSize(process.memoryUsage),

              style: const TextStyle(fontWeight: FontWeight.bold),

            ),

          ],

        ),

      ),

    );

  }

  @override

  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text('内存优化'),

        elevation: 0,

      ),

      body: _isLoading

          ? const Center(child: CircularProgressIndicator())

          : SingleChildScrollView(

              padding: const EdgeInsets.all(16),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  // 内存使用情况

                  _buildMemoryUsageCard(),

                  const SizedBox(height: 16),

                  // 内存详情

                  _buildMemoryDetailsCard(),

                  const SizedBox(height: 16),

                  // 内存清理

                  _buildMemoryCleanupCard(),

                  const SizedBox(height: 16),

                  // 进程内存占用

                  _buildProcessMemoryList(),

                ],

              ),

            ),

    );

  }

}
