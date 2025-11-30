/// 文件名: cleanup_history_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 清理历史页面，显示系统清理历史记录
/// 作者: Sut

import 'package:flutter/material.dart';
import '../models/cleanup_history.dart';
import '../services/cleanup_history_service.dart';

class CleanupHistoryPage extends StatefulWidget {
  const CleanupHistoryPage({Key? key}) : super(key: key);

  @override
  State<CleanupHistoryPage> createState() => _CleanupHistoryPageState();
}

class _CleanupHistoryPageState extends State<CleanupHistoryPage> {
  /// 清理历史服务
  final _historyService = CleanupHistoryService();
  
  /// 清理历史记录列表
  List<CleanupHistory> _historyList = [];
  
  /// 过滤后的历史记录列表
  List<CleanupHistory> _filteredHistoryList = [];
  
  /// 加载状态
  bool _isLoading = true;
  
  /// 过滤类型
  CleanupType? _filterType;
  
  /// 统计信息
  CleanupHistoryStats? _stats;
  
  @override
  void initState() {
    super.initState();
    _loadHistory();
  }
  
  /// 加载清理历史记录
  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // 加载历史记录
      _historyList = await _historyService.getAllHistory();
      _filteredHistoryList = _historyList;
      
      // 加载统计信息
      _stats = await _historyService.getHistoryStats();
      
      // 应用过滤
      _applyFilter();
    } catch (e) {
      debugPrint('加载清理历史失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  /// 应用过滤
  void _applyFilter() {
    if (_filterType == null) {
      _filteredHistoryList = _historyList;
    } else {
      _filteredHistoryList = _historyList
          .where((history) => history.type == _filterType)
          .toList();
    }
  }
  
  /// 切换过滤类型
  void _toggleFilter(CleanupType type) {
    setState(() {
      if (_filterType == type) {
        _filterType = null;
      } else {
        _filterType = type;
      }
      _applyFilter();
    });
  }
  
  /// 删除单条历史记录
  Future<void> _deleteHistory(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这条清理记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      try {
        await _historyService.deleteHistory(id);
        _loadHistory();
      } catch (e) {
        debugPrint('删除清理历史失败: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('删除失败')),
        );
      }
    }
  }
  
  /// 清空所有历史记录
  Future<void> _clearAllHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认清空'),
        content: const Text('确定要清空所有清理历史记录吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      try {
        await _historyService.clearAllHistory();
        _loadHistory();
      } catch (e) {
        debugPrint('清空清理历史失败: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('清空失败')),
        );
      }
    }
  }
  
  /// 构建统计卡片
  Widget _buildStatsCard() {
    if (_stats == null) {
      return const SizedBox();
    }
    
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '清理统计',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  '总记录数',
                  _stats!.totalCount.toString(),
                ),
                _buildStatItem(
                  '成功记录',
                  _stats!.successCount.toString(),
                ),
                _buildStatItem(
                  '成功率',
                  '${_stats!.successRate.toStringAsFixed(1)}%',
                ),
                _buildStatItem(
                  '释放空间',
                  _stats!.formattedTotalFreedSpace,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建统计项
  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
  
  /// 构建过滤标签
  Widget _buildFilterTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            _buildFilterTab('全部', null),
            for (final type in CleanupType.values)
              _buildFilterTab(type.name, type),
          ],
        ),
      ),
    );
  }
  
  /// 构建过滤标签项
  Widget _buildFilterTab(String label, CleanupType? type) {
    final isActive = _filterType == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isActive,
        onSelected: (_) => type != null ? _toggleFilter(type) : _toggleFilter(CleanupType.values.first),
        backgroundColor: Colors.grey[200],
        selectedColor: Colors.blue,
        labelStyle: TextStyle(
          color: isActive ? Colors.white : Colors.black,
        ),
      ),
    );
  }
  
  /// 构建历史记录列表
  Widget _buildHistoryList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    if (_filteredHistoryList.isEmpty) {
      return const Center(
        child: Text('暂无清理历史记录'),
      );
    }
    
    return ListView.builder(
      itemCount: _filteredHistoryList.length,
      itemBuilder: (context, index) {
        final history = _filteredHistoryList[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHistoryHeader(history),
                const SizedBox(height: 12),
                _buildHistoryDetails(history),
                const SizedBox(height: 12),
                _buildHistoryActions(history),
              ],
            ),
          ),
        );
      },
    );
  }
  
  /// 构建历史记录头部
  Widget _buildHistoryHeader(CleanupHistory history) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          history.typeName,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: history.success ? Colors.green[100] : Colors.red[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            history.success ? '成功' : '失败',
            style: TextStyle(
              fontSize: 12,
              color: history.success ? Colors.green[800] : Colors.red[800],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
  
  /// 构建历史记录详情
  Widget _buildHistoryDetails(CleanupHistory history) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '清理时间: ${history.formattedTime}',
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              '清理级别: ${history.levelName}',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '释放空间: ${history.formattedFreedSpace}',
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              '耗时: ${history.formattedDuration}',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        if (history.details != null) ...[
          const SizedBox(height: 8),
          Text(
            history.details!, 
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
  
  /// 构建历史记录操作按钮
  Widget _buildHistoryActions(CleanupHistory history) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton.icon(
          onPressed: () => _deleteHistory(history.id),
          icon: const Icon(Icons.delete, size: 16),
          label: const Text('删除'),
          style: TextButton.styleFrom(
            foregroundColor: Colors.red,
          ),
        ),
      ],
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('清理历史'),
        actions: [
          IconButton(
            onPressed: _loadHistory,
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
          ),
          IconButton(
            onPressed: _clearAllHistory,
            icon: const Icon(Icons.delete_sweep),
            tooltip: '清空全部',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsCard(),
          _buildFilterTabs(),
          Expanded(
            child: _buildHistoryList(),
          ),
        ],
      ),
    );
  }
}

