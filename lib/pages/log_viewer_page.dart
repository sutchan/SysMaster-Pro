/// 文件名: log_viewer_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-28
/// 描述: 日志查看器页面，提供日志查看和管理功能
/// 作者: Sut

import 'package:flutter/material.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'dart:async';
import 'package:intl/intl.dart';

/// 日志查看器页面，提供日志查看、搜索、过滤、导出和清理功能
class LogViewerPage extends StatefulWidget {
  const LogViewerPage({Key? key}) : super(key: key);

  @override
  State<LogViewerPage> createState() => _LogViewerPageState();
}

class _LogViewerPageState extends State<LogViewerPage> {
  // 日志列表
  List<LogEntry> _logs = [];
  // 过滤后的日志列表
  List<LogEntry> _filteredLogs = [];
  // 搜索控制器
  final TextEditingController _searchController = TextEditingController();
  // 日志级别过滤
  LogLevel? _selectedLevel;
  // 日志源过滤
  String? _selectedSource;
  // 时间范围过滤
  DateTimeRange? _dateRange;
  // 是否自动滚动
  bool _autoScroll = true;
  // 日志刷新定时器
  Timer? _refreshTimer;
  // 可用日志日期
  List<DateTime> _availableDates = [];
  // 选中的日志日期
  DateTime _selectedDate = DateTime.now();
  // 日志源列表
  final List<String> _logSources = [
    '应用程序日志',
    '系统日志',
    '安全日志',
    'Windows事件日志',
    '自定义日志文件',
  ];
  // 选中的日志源
  String _selectedLogSource = '应用程序日志';

  @override
  void initState() {
    super.initState();
    // 初始化日志管理器
    LogManager.init();
    // 加载日志
    _loadLogs();
    // 设置定时刷新
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _loadLogs();
    });
    // 加载可用日志日期
    _loadAvailableDates();
  }

  @override
  void dispose() {
    // 取消定时器
    _refreshTimer?.cancel();
    // 释放资源
    _searchController.dispose();
    super.dispose();
  }

  /// 加载日志数据
  Future<void> _loadLogs() async {
    try {
      // 从日志管理器获取最近的日志
      final logs = await LogManager.getRecentLogs(1000);
      setState(() {
        _logs = logs;
        // 应用过滤条件
        _applyFilters();
      });
    } catch (e) {
      // 处理异常
      debugPrint('加载日志失败: $e');
    }
  }

  /// 加载可用日志日期
  Future<void> _loadAvailableDates() async {
    try {
      final dates = await LogManager.getAvailableLogDates();
      setState(() {
        _availableDates = dates;
      });
    } catch (e) {
      debugPrint('加载可用日志日期失败: $e');
    }
  }

  /// 应用过滤条件
  void _applyFilters() {
    List<LogEntry> filtered = List.from(_logs);

    // 应用搜索过滤
    if (_searchController.text.isNotEmpty) {
      final searchTerm = _searchController.text.toLowerCase();
      filtered = filtered.where((log) {
        return log.message.toLowerCase().contains(searchTerm) ||
            log.source.toLowerCase().contains(searchTerm);
      }).toList();
    }

    // 应用级别过滤
    if (_selectedLevel != null) {
      filtered = filtered.where((log) => log.level == _selectedLevel).toList();
    }

    // 应用源过滤
    if (_selectedSource != null && _selectedSource!.isNotEmpty) {
      filtered = filtered.where((log) => log.source == _selectedSource).toList();
    }

    // 应用时间范围过滤
    if (_dateRange != null) {
      filtered = filtered.where((log) {
        return log.timestamp.isAfter(_dateRange!.start) &&
            log.timestamp.isBefore(_dateRange!.end);
      }).toList();
    }

    setState(() {
      _filteredLogs = filtered;
    });
  }

  /// 重置过滤条件
  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedLevel = null;
      _selectedSource = null;
      _dateRange = null;
      _applyFilters();
    });
  }

  /// 导出日志
  void _exportLogs() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('导出日志'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('选择导出格式:'),
                const SizedBox(height: 16),
                Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text('TXT格式'),
                      value: 'txt',
                      groupValue: 'txt',
                      onChanged: (value) {
                        _performExport(value!);
                        Navigator.pop(context);
                      },
                    ),
                    RadioListTile<String>(
                      title: const Text('CSV格式'),
                      value: 'csv',
                      groupValue: 'txt',
                      onChanged: (value) {
                        _performExport(value!);
                        Navigator.pop(context);
                      },
                    ),
                    RadioListTile<String>(
                      title: const Text('JSON格式'),
                      value: 'json',
                      groupValue: 'txt',
                      onChanged: (value) {
                        _performExport(value!);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('取消'),
            ),
          ],
        );
      },
    );
  }

  /// 执行日志导出
  void _performExport(String format) {
    // 这里应该实现实际的日志导出逻辑
    // 目前只是一个示例，实际实现需要使用文件选择器和适当的导出逻辑
    debugPrint('导出日志为$format格式');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('日志已导出为$format格式'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// 清理日志
  void _clearLogs() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('清理日志'),
          content: const Text('确定要清理所有日志吗？此操作不可恢复。'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _performClearLogs();
              },
              child: const Text('确定'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
          ],
        );
      },
    );
  }

  /// 执行日志清理
  Future<void> _performClearLogs() async {
    try {
      // 调用LogManager的clearLogs方法清理日志
      await LogManager.clearLogs();
      // 重新加载日志
      _loadLogs();
      // 显示成功消息
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('日志已成功清理'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      // 显示错误消息
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('清理日志失败: $e'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  /// 显示日志详细信息
  void _showLogDetails(LogEntry log) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('日志详细信息'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('时间', DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(log.timestamp)),
                _buildDetailRow('级别', log.level.name.toUpperCase()),
                _buildDetailRow('来源', log.source),
                const SizedBox(height: 16),
                const Text('消息内容:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(log.message),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  /// 构建详细信息行
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  /// 构建日志级别颜色
  Color _getLogLevelColor(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return Colors.blue;
      case LogLevel.info:
        return Colors.green;
      case LogLevel.warning:
        return Colors.orange;
      case LogLevel.error:
        return Colors.red;
      case LogLevel.fatal:
        return Colors.purple;
    }
  }

  /// 构建日志列表项
  Widget _buildLogItem(LogEntry log) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getLogLevelColor(log.level),
          radius: 12,
        ),
        title: Text(
          log.message,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${DateFormat('HH:mm:ss').format(log.timestamp)} - ${log.source}',
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: Text(
          log.level.name.toUpperCase(),
          style: TextStyle(
            color: _getLogLevelColor(log.level),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        onTap: () {
          _showLogDetails(log);
        },
      ),
    );
  }

  /// 构建日志源选择抽屉
  Widget _buildLogSourceDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue,
            ),
            child: Text(
              '日志源选择',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
              ),
            ),
          ),
          ..._logSources.map((source) {
            return ListTile(
              title: Text(source),
              selected: _selectedLogSource == source,
              onTap: () {
                setState(() {
                  _selectedLogSource = source;
                });
                Navigator.pop(context);
              },
            );
          }).toList(),
        ],
      ),
    );
  }

  /// 构建搜索和过滤栏
  Widget _buildSearchFilterBar() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 搜索框
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: '搜索日志',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _applyFilters();
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                _applyFilters();
              },
            ),
            const SizedBox(height: 16),
            // 过滤选项
            Row(
              children: [
                // 日志级别过滤
                Expanded(
                  child: DropdownButtonFormField<LogLevel>(
                    decoration: const InputDecoration(
                      labelText: '日志级别',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedLevel,
                    hint: const Text('选择级别'),
                    items: LogLevel.values.map((level) {
                      return DropdownMenuItem(
                        value: level,
                        child: Text(level.name.toUpperCase()),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedLevel = value;
                        _applyFilters();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                // 日志源过滤
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: '日志源',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedSource,
                    hint: const Text('选择源'),
                    items: _getUniqueSources().map((source) {
                      return DropdownMenuItem(
                        value: source,
                        child: Text(source),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedSource = value;
                        _applyFilters();
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // 时间范围和操作按钮
            Row(
              children: [
                // 时间范围过滤
                Expanded(
                  child: TextButton.icon(
                    onPressed: () async {
                      final DateTimeRange? range = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now(),
                        initialDateRange: _dateRange,
                      );
                      if (range != null) {
                        setState(() {
                          _dateRange = range;
                          _applyFilters();
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      _dateRange == null
                          ? '选择时间范围'
                          : '${DateFormat('yyyy-MM-dd').format(_dateRange!.start)} - ${DateFormat('yyyy-MM-dd').format(_dateRange!.end)}',
                    ),
                  ),
                ),
                // 重置按钮
                TextButton(
                  onPressed: _resetFilters,
                  child: const Text('重置过滤'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 获取唯一的日志源列表
  List<String> _getUniqueSources() {
    final sources = _logs.map((log) => log.source).toSet().toList();
    sources.sort();
    return sources;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('日志查看器'),
        actions: [
          // 自动滚动开关
          IconButton(
            icon: Icon(
              _autoScroll ? Icons.auto_awesome : Icons.auto_awesome_motion,
            ),
            onPressed: () {
              setState(() {
                _autoScroll = !_autoScroll;
              });
            },
            tooltip: _autoScroll ? '关闭自动滚动' : '开启自动滚动',
          ),
          // 刷新按钮
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLogs,
            tooltip: '刷新日志',
          ),
          // 更多操作
          PopupMenuButton(
            itemBuilder: (context) {
              return [
                const PopupMenuItem(
                  value: 'export',
                  child: ListTile(
                    leading: Icon(Icons.download),
                    title: Text('导出日志'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'clear',
                  child: ListTile(
                    leading: Icon(Icons.delete),
                    title: Text('清理日志'),
                  ),
                ),
              ];
            },
            onSelected: (value) {
              if (value == 'export') {
                _exportLogs();
              } else if (value == 'clear') {
                _clearLogs();
              }
            },
          ),
        ],
      ),
      // 日志源选择抽屉
      drawer: _buildLogSourceDrawer(),
      body: Column(
        children: [
          // 搜索和过滤栏
          _buildSearchFilterBar(),
          // 日志列表
          Expanded(
            child: _filteredLogs.isEmpty
                ? const Center(
                    child: Text('没有找到日志记录'),
                  )
                : ListView.builder(
                    itemCount: _filteredLogs.length,
                    itemBuilder: (context, index) {
                      return _buildLogItem(_filteredLogs[index]);
                    },
                  ),
          ),
        ],
      ),
      // 底部状态栏
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            '共 ${_filteredLogs.length} 条日志记录',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      ),
      // 浮动操作按钮
      floatingActionButton: FloatingActionButton(
        onPressed: _exportLogs,
        tooltip: '导出日志',
        child: const Icon(Icons.download),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
    );
  }
}
