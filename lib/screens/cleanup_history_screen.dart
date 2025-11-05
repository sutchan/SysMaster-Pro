import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cleanup_history.dart';
import '../utils/log_manager.dart';
import '../widgets/glassmorphism_card.dart';
import '../widgets/app_bar.dart';
import '../widgets/drawer.dart';
import '../widgets/chart_widget.dart';
import 'dart:math';

class CleanupHistoryScreen extends StatefulWidget {
  @override
  _CleanupHistoryScreenState createState() => _CleanupHistoryScreenState();
}

class _CleanupHistoryScreenState extends State<CleanupHistoryScreen> {
  List<CleanupHistoryItem> _historyItems = [];
  Map<String, dynamic> _statistics = {};
  bool _isLoading = true;
  bool _isRefreshing = false;
  String _selectedFilter = 'all'; // all, quick, deep, custom
  List<CleanupHistoryItem> _filteredItems = [];
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  /// 加载清理历史记录
  Future<void> _loadHistory() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final historyManager = CleanupHistoryManager();
      final items = await historyManager.getHistory();
      final stats = await historyManager.getStatistics();

      setState(() {
        _historyItems = items;
        _statistics = stats;
        _filteredItems = items;
        _isLoading = false;
      });

      LogManager.log('加载清理历史记录成功，共${items.length}条记录', level: LogLevel.info);
    } catch (e) {
      LogManager.log('加载清理历史记录失败: $e', level: LogLevel.error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加载历史记录失败: $e')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 刷新历史记录
  Future<void> _refreshHistory() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    await _loadHistory();

    setState(() {
      _isRefreshing = false;
    });
  }

  /// 应用筛选器
  void _applyFilters() {
    setState(() {
      _filteredItems = _historyItems.where((item) {
        // 类型筛选
        bool typeMatch = _selectedFilter == 'all' || item.cleanupType == _selectedFilter;

        // 日期范围筛选
        bool dateMatch = _dateRange == null ||
            (item.timestamp.isAfter(_dateRange!.start.subtract(Duration(days: 1))) &&
                item.timestamp.isBefore(_dateRange!.end.add(Duration(days: 1))));

        return typeMatch && dateMatch;
      }).toList();
    });
  }

  /// 处理类型筛选变化
  void _onTypeFilterChanged(String filter) {
    _selectedFilter = filter;
    _applyFilters();
  }

  /// 处理日期范围选择
  Future<void> _selectDateRange() async {
    final DateTime now = DateTime.now();
    final DateTime initialStart = DateTime(now.year, now.month, 1);
    final DateTime initialEnd = now;

    final result = await showDateRangePicker(
      context: context,
      initialDateRange: _dateRange ?? DateTimeRange(start: initialStart, end: initialEnd),
      firstDate: DateTime(2020),
      lastDate: now,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            primaryColor: Colors.blue,
            accentColor: Colors.blueAccent,
            colorScheme: ColorScheme.dark(primary: Colors.blue),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child ?? Container(),
        );
      },
    );

    if (result != null) {
      setState(() {
        _dateRange = result;
      });
      _applyFilters();
    }
  }

  /// 清除日期筛选
  void _clearDateFilter() {
    setState(() {
      _dateRange = null;
    });
    _applyFilters();
  }

  /// 删除单个历史记录
  Future<void> _deleteHistoryItem(String id) async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('确认删除'),
        content: Text('确定要删除这条清理记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('删除'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final historyManager = CleanupHistoryManager();
        await historyManager.deleteHistoryItem(id);
        await _loadHistory(); // 重新加载历史记录
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除成功')),
        );
      } catch (e) {
        LogManager.log('删除历史记录失败: $e', level: LogLevel.error);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除失败: $e')),
        );
      }
    }
  }

  /// 清空所有历史记录
  Future<void> _clearAllHistory() async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('确认清空'),
        content: Text('确定要清空所有清理记录吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('清空'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final historyManager = CleanupHistoryManager();
        await historyManager.clearAllHistory();
        await _loadHistory(); // 重新加载历史记录
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('所有历史记录已清空')),
        );
      } catch (e) {
        LogManager.log('清空历史记录失败: $e', level: LogLevel.error);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('清空失败: $e')),
        );
      }
    }
  }

  /// 格式化字节数
  String _formatBytes(int bytes) {
    if (bytes == 0) return '0 B';
    final k = 1024;
    final sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = min((log(bytes) / log(k)).floor(), sizes.length - 1);
    return '${(bytes / pow(k, i)).toStringAsFixed(2)} ${sizes[i]}';
  }

  /// 获取清理类型的颜色
  Color _getCleanupTypeColor(String type) {
    switch (type) {
      case 'quick':
        return Colors.blue;
      case 'deep':
        return Colors.purple;
      case 'custom':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '清理历史记录',
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshHistory,
            tooltip: '刷新历史记录',
          ),
          IconButton(
            icon: Icon(Icons.delete_sweep),
            onPressed: _historyItems.isEmpty ? null : _clearAllHistory,
            tooltip: '清空所有历史记录',
            color: _historyItems.isEmpty ? Colors.grey : Colors.red,
          ),
        ],
      ),
      drawer: CustomDrawer(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a2a3a),
              Color(0xFF111b27),
            ],
          ),
        ),
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // 统计信息卡片
                  if (_statistics.isNotEmpty)
                    GlassmorphismCard(
                      margin: EdgeInsets.all(16.0),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('清理统计', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _StatisticItem(
                                  label: '总清理次数',
                                  value: _statistics['totalCleanups']?.toString() ?? '0',
                                ),
                                _StatisticItem(
                                  label: '释放空间',
                                  value: _formatBytes(_statistics['totalDiskSpaceFreed'] ?? 0),
                                ),
                                _StatisticItem(
                                  label: '清理文件数',
                                  value: _statistics['totalJunkFiles']?.toString() ?? '0',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  // 数据图表
                  if (_historyItems.length >= 5)
                    GlassmorphismCard(
                      margin: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('清理趋势（近5次）', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            SizedBox(height: 12),
                            Container(
                              height: 200,
                              child: ChartWidget(
                                data: _historyItems.take(5).toList().reversed,
                                onDataPointTap: (index) {
                                  // 点击图表数据点可以显示详细信息
                                  LogManager.log('点击了图表数据点: $index', level: LogLevel.info);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  SizedBox(height: 16),

                  // 筛选器
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        // 类型筛选
                        Expanded(
                          child: GlassmorphismCard(
                            child: DropdownButtonFormField<String>(
                              value: _selectedFilter,
                              onChanged: _onTypeFilterChanged,
                              decoration: InputDecoration(
                                labelText: '清理类型',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                              ),
                              items: [
                                DropdownMenuItem(value: 'all', child: Text('全部类型')),
                                DropdownMenuItem(value: 'quick', child: Text('快速清理')),
                                DropdownMenuItem(value: 'deep', child: Text('深度清理')),
                                DropdownMenuItem(value: 'custom', child: Text('自定义清理')),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 8.0),
                        // 日期范围选择
                        Expanded(
                          child: GlassmorphismCard(
                            child: TextButton.icon(
                              onPressed: _selectDateRange,
                              icon: Icon(Icons.calendar_today),
                              label: Text(_dateRange == null
                                  ? '选择日期范围'
                                  : '${DateFormat('MM/dd').format(_dateRange!.start)} - ${DateFormat('MM/dd').format(_dateRange!.end)}'),
                              style: TextButton.styleFrom(
                                alignment: Alignment.centerLeft,
                                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                                minimumSize: Size.fromHeight(48),
                              ),
                            ),
                          ),
                        ),
                        if (_dateRange != null)
                          IconButton(
                            icon: Icon(Icons.clear),
                            onPressed: _clearDateFilter,
                            tooltip: '清除日期筛选',
                            color: Colors.red,
                          ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // 历史记录列表
                  Expanded(
                    child: _filteredItems.isEmpty
                        ? Center(child: Text('没有找到匹配的清理记录'))
                        : ListView.builder(
                            itemCount: _filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = _filteredItems[index];
                              return GlassmorphismCard(
                                margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                child: ExpansionTile(
                                  title: Text(
                                    item.getCleanupTypeDisplayName(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _getCleanupTypeColor(item.cleanupType),
                                    ),
                                  ),
                                  subtitle: Text('${item.formatDateTime()} - 释放 ${_formatBytes(item.diskSpaceFreed)}'),
                                  trailing: IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteHistoryItem(item.id),
                                    tooltip: '删除此记录',
                                  ),
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _DetailItem(label: '清理时间', value: item.timestamp.toString()),
                                          _DetailItem(label: '清理类型', value: item.getCleanupTypeDisplayName()),
                                          _DetailItem(label: '垃圾文件数量', value: '${item.junkFileCount} 个'),
                                          _DetailItem(label: '注册表项数量', value: '${item.registryKeyCount} 个'),
                                          _DetailItem(label: '启动项优化', value: '${item.startupItemCount} 个'),
                                          _DetailItem(label: '服务优化', value: '${item.serviceOptimizationCount} 个'),
                                          _DetailItem(label: '释放内存', value: _formatBytes(item.memoryFreed)),
                                          _DetailItem(label: '释放磁盘空间', value: _formatBytes(item.diskSpaceFreed)),
                                          if (item.details.isNotEmpty)
                                            _DetailItem(label: '详细信息', value: '点击查看'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// 统计信息项组件
class _StatisticItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatisticItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

/// 详情项组件
class _DetailItem extends StatelessWidget {
  final String label;
  final String value;

  const _DetailItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey),
          ),
          Text(value),
        ],
      ),
    );
  }
}