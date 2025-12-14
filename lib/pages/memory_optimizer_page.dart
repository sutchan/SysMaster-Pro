/ 文件鍚? memory_optimizer_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-04
// 作者? Sut
// 描述: SysMaster-Pro 模块
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/memory_cleanup_service.dart';
import '../models/cleanup_history.dart' show CleanupLevel;
// 内存优化页面
class MemoryOptimizerPage extends StatefulWidget {
  const MemoryOptimizerPage({Key? key}) : super(key: key);
  @override
  State<MemoryOptimizerPage> createState() => _MemoryOptimizerPageState();
}
class _MemoryOptimizerPageState extends State<MemoryOptimizerPage> {
  final MemoryMonitorService _memoryMonitorService = MemoryMonitorService();
  final MemoryCleanupService _memoryCleanupService = MemoryCleanupService();
  // 内存浣跨敤鎯呭喌
  MemoryUsage? _memoryUsage;
  // 内存璇︽儏
  MemoryDetails? _memoryDetails;
  // 进程内存鍗犵敤鍒楄〃
  List<ProcessMemoryUsage> _processMemoryList = [];
  // 加载状态
  bool _isLoading = false;
  // 更新瀹氭椂器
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
  // 加载鍒濆数据
  Future<void> _loadInitialData() async {
    try {
      setState(() {
        _isLoading = true;
      });
      // 鑾峰彇内存浣跨敤鎯呭喌
      final memoryUsage = await _memoryMonitorService.getMemoryUsage();
      // 鑾峰彇内存璇︽儏
      final memoryDetails = await _memoryMonitorService.getMemoryDetails();
      // 鑾峰彇进程内存鍗犵敤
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
      _showErrorDialog('加载数据错误: $e');
    }
  }
  // 寮€濮嬬洃鎺?
  void _startMonitoring() {
    // 启动内存监控服务
    _memoryMonitorService.startMonitoring(interval: 1000);
    // 鐩戝惉内存浣跨敤鎯呭喌鍙樺寲
    _memoryMonitorService.memoryUsageStream.listen((memoryUsage) {
      setState(() {
        _memoryUsage = memoryUsage;
      });
    });
    // 瀹氭湡更新进程内存鍗犵敤鍒楄〃
    _updateTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _updateProcessMemoryList();
    });
  }
  // 停止监控
  void _stopMonitoring() {
    _memoryMonitorService.stopMonitoring();
    _updateTimer?.cancel();
  }
  // 更新进程内存鍗犵敤鍒楄〃
  Future<void> _updateProcessMemoryList() async {
    try {
      final processMemoryList =
          await _memoryMonitorService.getProcessMemoryUsage();
      setState(() {
        _processMemoryList = processMemoryList;
      });
    } catch (e) {
      // 蹇界暐更新错误
    }
  }
  // 清理内存
  Future<void> _cleanupMemory(CleanupLevel level) async {
    try {
      setState(() {
        _isLoading = true;
      });
      final result = await _memoryCleanupService.cleanupMemory(level);
      setState(() {
        _isLoading = false;
      });
      // 鏄剧ず清理结果
      _showCleanupResultDialog(result);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('清理内存错误: $e');
    }
  }
  // 优化内存鍒嗛厤
  Future<void> _optimizeMemoryAllocation() async {
    try {
      setState(() {
        _isLoading = true;
      });
      final result = await _memoryCleanupService.optimizeMemoryAllocation();
      setState(() {
        _isLoading = false;
      });
      // 鏄剧ず优化结果
      _showOptimizationResultDialog(result);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('优化内存鍒嗛厤错误: $e');
    }
  }
  // 内存纰庣墖鏁寸悊
  Future<void> _defragMemory() async {
    try {
      setState(() {
        _isLoading = true;
      });
      final result = await _memoryCleanupService.defragMemory();
      setState(() {
        _isLoading = false;
      });
      // 鏄剧ず纰庣墖鏁寸悊结果
      _showDefragResultDialog(result);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('内存纰庣墖鏁寸悊错误: $e');
    }
  }
  // 鏄剧ず清理结果瀵硅瘽妗?
  void _showCleanupResultDialog(MemoryCleanupResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('内存清理结果'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('清理状态 ${result.success ? '鎴愬姛' : '错误'}'),
            if (result.success) ...[
              Text('释放内存: ${MemoryUsage.formatSize(result.freedMemory)}'),
              Text(
                  '清理鍓嶄娇鐢? ${MemoryUsage.formatSize(result.beforeUsage.usedPhysical)}'),
              Text(
                  '清理鍚庝娇鐢? ${MemoryUsage.formatSize(result.afterUsage.usedPhysical)}'),
              Text('清理鑰楁椂: ${result.duration.inSeconds}绉?),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }
  // 鏄剧ず优化结果瀵硅瘽妗?
  void _showOptimizationResultDialog(MemoryOptimizationResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('内存优化结果'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('优化状态 ${result.success ? '鎴愬姛' : '错误'}'),
            if (result.message.isNotEmpty) Text('结果信息: ${result.message}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }
  // 鏄剧ず纰庣墖鏁寸悊结果瀵硅瘽妗?
  void _showDefragResultDialog(MemoryDefragResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('内存纰庣墖鏁寸悊结果'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('鏁寸悊状态 ${result.success ? '鎴愬姛' : '错误'}'),
            if (result.message.isNotEmpty) Text('结果信息: ${result.message}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }
  // 鏄剧ず閿欒瀵硅瘽妗?
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('閿欒'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }
  // 构建内存浣跨敤鎯呭喌卡片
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
              '内存浣跨敤鎯呭喌',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // 鐗╃悊内存
            _buildMemoryBar(
              title: '鐗╃悊内存',
              used: _memoryUsage!.usedPhysical,
              total: _memoryUsage!.totalPhysical,
              percent: usedPhysicalPercent,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            // 铏氭嫙内存
            _buildMemoryBar(
              title: '铏氭嫙内存',
              used: _memoryUsage!.usedVirtual,
              total: _memoryUsage!.totalVirtual,
              percent: usedVirtualPercent,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            // 内存璇︽儏
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMemoryDetailItem(
                  title: '宸茬敤鐗╃悊内存',
                  value: MemoryUsage.formatSize(_memoryUsage!.usedPhysical),
                ),
                _buildMemoryDetailItem(
                  title: '鍙敤鐗╃悊内存',
                  value: MemoryUsage.formatSize(_memoryUsage!.freePhysical),
                ),
                _buildMemoryDetailItem(
                  title: '宸茬敤铏氭嫙内存',
                  value: MemoryUsage.formatSize(_memoryUsage!.usedVirtual),
                ),
                _buildMemoryDetailItem(
                  title: '鍙敤铏氭嫙内存',
                  value: MemoryUsage.formatSize(_memoryUsage!.freeVirtual),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  // 构建内存浣跨敤鏉?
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
  // 构建内存璇︽儏椤?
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
  // 构建内存璇︽儏卡片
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
              '内存璇︽儏',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              '鎬荤墿鐞嗗唴瀛? ${MemoryUsage.formatSize(_memoryDetails!.totalPhysicalMemory)}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_memoryDetails!.memoryModules.isEmpty) ...[
              const Text('鏈娴嬪埌内存模块信息'),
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
  // 构建内存模块椤?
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
            Text(module.manufacturer.isNotEmpty ? module.manufacturer : '鏈煡'),
          ],
        ),
      ),
    );
  }
  // 构建内存清理卡片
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
                  title: '蹇€熸竻鐞?,
                  level: CleanupLevel.light,
                  color: Colors.blue,
                  icon: Icons.cleaning_services,
                ),
                _buildCleanupButton(
                  title: '鏍囧噯清理',
                  level: CleanupLevel.medium,
                  color: Colors.orange,
                  icon: Icons.cleaning_services_outlined,
                ),
                _buildCleanupButton(
                  title: '娣卞害清理',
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
                  title: '优化内存鍒嗛厤',
                  onPressed: _optimizeMemoryAllocation,
                  color: Colors.green,
                  icon: Icons.speed,
                ),
                _buildActionButton(
                  title: '内存纰庣墖鏁寸悊',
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
  // 构建清理鎸夐挳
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
  // 构建鎿嶄綔鎸夐挳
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
  // 构建进程内存鍗犵敤鍒楄〃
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
              '进程内存鍗犵敤',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_processMemoryList.isEmpty) ...[
              const Center(child: Text('鏈娴嬪埌进程信息')),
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
  // 构建进程内存鍗犵敤椤?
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
                  // 内存浣跨敤鎯呭喌
                  _buildMemoryUsageCard(),
                  const SizedBox(height: 16),
                  // 内存璇︽儏
                  _buildMemoryDetailsCard(),
                  const SizedBox(height: 16),
                  // 内存清理
                  _buildMemoryCleanupCard(),
                  const SizedBox(height: 16),
                  // 进程内存鍗犵敤
                  _buildProcessMemoryList(),
                ],
              ),
            ),
    );
  }
}
