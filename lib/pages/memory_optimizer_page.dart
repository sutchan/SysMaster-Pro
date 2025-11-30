/// 文件名: memory_optimizer_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 内存优化页面，提供内存清理和优化功能
/// 作者: Sut

import 'package:flutter/material.dart';
import '../models/cleanup_history.dart' show CleanupLevel;
import '../services/memory_cleanup_service.dart';

class MemoryOptimizerPage extends StatefulWidget {
  const MemoryOptimizerPage({Key? key}) : super(key: key);

  @override
  State<MemoryOptimizerPage> createState() => _MemoryOptimizerPageState();
}

class _MemoryOptimizerPageState extends State<MemoryOptimizerPage> {
  final MemoryMonitorService _memoryMonitorService = MemoryMonitorService();
  final MemoryCleanupService _memoryCleanupService = MemoryCleanupService();
  
  MemoryUsage? _memoryUsage;
  bool _isLoading = true;
  bool _isCleaning = false;
  bool _isOptimizing = false;
  bool _isDefragging = false;
  MemoryCleanupResult? _lastCleanupResult;
  MemoryOptimizationResult? _lastOptimizationResult;
  MemoryDefragResult? _lastDefragResult;
  
  @override
  void initState() {
    super.initState();
    _loadMemoryUsage();
    _startMemoryMonitoring();
  }
  
  @override
  void dispose() {
    _memoryMonitorService.dispose();
    super.dispose();
  }
  
  Future<void> _loadMemoryUsage() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final usage = await _memoryMonitorService.getMemoryUsage();
      setState(() {
        _memoryUsage = usage;
      });
    } catch (e) {
      // 处理错误
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  void _startMemoryMonitoring() {
    _memoryMonitorService.startMonitoring(interval: 1000);
    _memoryMonitorService.memoryUsageStream.listen((usage) {
      setState(() {
        _memoryUsage = usage;
      });
    });
  }
  
  Future<void> _cleanupMemory(CleanupLevel level) async {
    setState(() {
      _isCleaning = true;
    });
    
    try {
      final result = await _memoryCleanupService.cleanupMemory(level);
      setState(() {
        _lastCleanupResult = result;
      });
      
      // 显示清理结果
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.success
                ? '内存清理完成，释放了 ${MemoryUsage.formatSize(result.freedMemory)} 内存'
                : '内存清理失败',
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('内存清理失败: $e'),
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isCleaning = false;
      });
    }
  }
  
  /// 优化内存分配
  Future<void> _optimizeMemoryAllocation() async {
    setState(() {
      _isOptimizing = true;
    });
    
    try {
      final result = await _memoryCleanupService.optimizeMemoryAllocation();
      setState(() {
        _lastOptimizationResult = result;
      });
      
      // 显示优化结果
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.success ? result.message : '内存分配优化失败'),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('内存分配优化失败: $e'),
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }
  
  /// 整理内存碎片
  Future<void> _defragMemory() async {
    setState(() {
      _isDefragging = true;
    });
    
    try {
      final result = await _memoryCleanupService.defragMemory();
      setState(() {
        _lastDefragResult = result;
      });
      
      // 显示整理结果
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.success ? result.message : '内存碎片整理失败'),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('内存碎片整理失败: $e'),
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isDefragging = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('内存优化'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMemoryUsage,
            tooltip: '刷新',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildMemoryOptimizerContent(),
    );
  }
  
  Widget _buildMemoryOptimizerContent() {
    if (_memoryUsage == null) {
      return const Center(
        child: Text('无法获取内存信息'),
      );
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMemoryUsageCard(),
          const SizedBox(height: 24),
          _buildCleanupButtons(),
          const SizedBox(height: 24),
          _buildMemoryOptimizationButtons(),
          const SizedBox(height: 24),
          _buildMemoryDetails(),
          if (_lastCleanupResult != null) ...[
            const SizedBox(height: 24),
            _buildCleanupResultCard(),
          ],
          if (_lastOptimizationResult != null) ...[
            const SizedBox(height: 24),
            _buildOptimizationResultCard(),
          ],
          if (_lastDefragResult != null) ...[
            const SizedBox(height: 24),
            _buildDefragResultCard(),
          ],
        ],
      ),
    );
  }
  
  Widget _buildMemoryUsageCard() {
    final usage = _memoryUsage!;
    final usedPercent = usage.physicalUsagePercent;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '内存使用情况',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildMemoryUsageBar(usedPercent),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${usedPercent.toStringAsFixed(1)}% 已使用',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: usedPercent > 80 ? Colors.red : Colors.grey[700],
                  ),
                ),
                Text(
                  '可用: ${MemoryUsage.formatSize(usage.freePhysical)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMemoryInfoItem('总内存', MemoryUsage.formatSize(usage.totalPhysical)),
                _buildMemoryInfoItem('已用', MemoryUsage.formatSize(usage.usedPhysical)),
                _buildMemoryInfoItem('可用', MemoryUsage.formatSize(usage.freePhysical)),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMemoryUsageBar(double usedPercent) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = constraints.maxWidth * (usedPercent / 100);
        return Stack(
          children: [
            Container(
              height: 20,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Container(
              height: 20,
              width: barWidth,
              decoration: BoxDecoration(
                color: usedPercent > 80
                    ? Colors.red
                    : usedPercent > 60
                        ? Colors.orange
                        : Colors.green,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildMemoryInfoItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
  
  Widget _buildCleanupButtons() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '内存清理',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCleanupButton(
                  '快速清理',
                  Icons.cleaning_services,
                  CleanupLevel.quick,
                ),
                _buildCleanupButton(
                  '深度清理',
                  Icons.clean_hands,
                  CleanupLevel.deep,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCleanupButton(String label, IconData icon, CleanupLevel level) {
    return ElevatedButton.icon(
      onPressed: _isCleaning ? null : () => _cleanupMemory(level),
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: const TextStyle(fontSize: 16),
      ),
    );
  }
  
  Widget _buildMemoryDetails() {
    final usage = _memoryUsage!;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '内存详细信息',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('物理内存', MemoryUsage.formatSize(usage.totalPhysical)),
            _buildDetailRow('已用物理内存', MemoryUsage.formatSize(usage.usedPhysical)),
            _buildDetailRow('可用物理内存', MemoryUsage.formatSize(usage.freePhysical)),
            _buildDetailRow('虚拟内存', MemoryUsage.formatSize(usage.totalVirtual)),
            _buildDetailRow('已用虚拟内存', MemoryUsage.formatSize(usage.usedVirtual)),
            _buildDetailRow('可用虚拟内存', MemoryUsage.formatSize(usage.freeVirtual)),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCleanupResultCard() {
    final result = _lastCleanupResult!;
    
    return Card(
      elevation: 4,
      color: result.success ? Colors.green[50] : Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '清理结果',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('清理状态', result.success ? '成功' : '失败'),
            _buildDetailRow('清理级别', result.cleanupLevel == CleanupLevel.quick ? '快速清理' : '深度清理'),
            _buildDetailRow('释放内存', MemoryUsage.formatSize(result.freedMemory)),
            _buildDetailRow('清理耗时', '${result.duration.inMilliseconds} 毫秒'),
            _buildDetailRow('清理前使用', '${result.beforeUsage.physicalUsagePercent.toStringAsFixed(1)}%'),
            _buildDetailRow('清理后使用', '${result.afterUsage.physicalUsagePercent.toStringAsFixed(1)}%'),
          ],
        ),
      ),
    );
  }
  
  /// 构建内存优化按钮
  Widget _buildMemoryOptimizationButtons() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '内存优化',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildOptimizationButton(
                  '内存分配优化',
                  Icons.auto_awesome,
                  _optimizeMemoryAllocation,
                  _isOptimizing,
                ),
                _buildOptimizationButton(
                  '内存碎片整理',
                  Icons.merge,
                  _defragMemory,
                  _isDefragging,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建优化按钮
  Widget _buildOptimizationButton(String label, IconData icon, VoidCallback onPressed, bool isLoading) {
    return ElevatedButton.icon(
      onPressed: isLoading ? null : onPressed,
      icon: isLoading ? const CircularProgressIndicator() : Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: const TextStyle(fontSize: 16),
      ),
    );
  }
  
  /// 构建内存优化结果卡片
  Widget _buildOptimizationResultCard() {
    final result = _lastOptimizationResult!;
    
    return Card(
      elevation: 4,
      color: result.success ? Colors.blue[50] : Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '内存分配优化结果',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('优化状态', result.success ? '成功' : '失败'),
            _buildDetailRow('优化信息', result.message),
          ],
        ),
      ),
    );
  }
  
  /// 构建内存碎片整理结果卡片
  Widget _buildDefragResultCard() {
    final result = _lastDefragResult!;
    
    return Card(
      elevation: 4,
      color: result.success ? Colors.purple[50] : Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '内存碎片整理结果',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('整理状态', result.success ? '成功' : '失败'),
            _buildDetailRow('整理信息', result.message),
          ],
        ),
      ),
    );
  }
}
