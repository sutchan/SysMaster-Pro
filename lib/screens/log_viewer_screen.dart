import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../modules/log_manager.dart';

class LogViewerScreen extends StatefulWidget {
  const LogViewerScreen({super.key});

  @override
  State<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends State<LogViewerScreen> {
  List<LogEntry> _logs = [];
  List<LogEntry> _filteredLogs = [];
  String _searchQuery = '';
  String _selectedLogLevel = 'All';
  DateTimeRange? _dateRange;
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    try {
      setState(() {
        _isLoading = true;
      });
      // 注意：LogManager类当前没有提供getLogs方法，这里使用空列表作为占位符
      // 实际应用中可能需要添加从日志文件读取的逻辑到LogManager
      _logs = [];
      _applyFilters();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加载日志失败: $e'))
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    _filteredLogs = _logs.where((log) {
      // 日志级别过滤
      if (_selectedLogLevel != 'All' && log.level != _selectedLogLevel) {
        return false;
      }
      
      // 日期范围过滤
      if (_dateRange != null) {
        if (log.timestamp.isBefore(_dateRange!.start) || log.timestamp.isAfter(_dateRange!.end)) {
          return false;
        }
      }
      
      // 搜索关键词过滤
      if (_searchQuery.isNotEmpty) {
        final searchLower = _searchQuery.toLowerCase();
        if (!log.message.toLowerCase().contains(searchLower) &&
            !log.source.toLowerCase().contains(searchLower) &&
            !log.level.name.toLowerCase().contains(searchLower)) {
          return false;
        }
      }
      
      return true;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
      _selectedLogLevel = 'All';
      _dateRange = null;
      _applyFilters();
    });
  }

  Future<void> _showDateRangePicker() async {
    final DateTimeRange? result = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
      currentDate: DateTime.now(),
    );
    if (result != null) {
      setState(() {
        _dateRange = result;
        _applyFilters();
      });
    }
  }

  Color _getLogLevelColor(String level) {
    switch (level) {
      case 'Error':
        return Colors.red;
      case 'Warning':
        return Colors.orange;
      case 'Info':
        return Colors.blue;
      case 'Debug':
        return Colors.green;
      case 'Verbose':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('日志查看器'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLogs,
            tooltip: '刷新日志',
          ),
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _clearFilters,
            tooltip: '清除筛选',
          ),
        ],
      ),
      body: Column(
        children: [
          // 筛选和搜索区域
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  // 搜索框
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: '搜索日志',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        _applyFilters();
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  // 筛选选项
                  Row(
                    children: [
                      // 日志级别筛选
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedLogLevel,
                          decoration: const InputDecoration(labelText: '日志级别'),
                          items: ['All', 'Error', 'Warning', 'Info', 'Debug', 'Verbose']
                              .map((level) => DropdownMenuItem(
                                    value: level,
                                    child: Text(level),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedLogLevel = value;
                                _applyFilters();
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      // 日期范围筛选
                      Expanded(
                        child: TextButton.icon(
                          onPressed: _showDateRangePicker,
                          icon: const Icon(Icons.calendar_today),
                          label: Text(
                            _dateRange == null
                                ? '选择日期范围'
                                : '${DateFormat('yyyy-MM-dd').format(_dateRange!.start)} - ${DateFormat('yyyy-MM-dd').format(_dateRange!.end)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  // 显示筛选结果统计
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '显示 ${_filteredLogs.length} 条日志 (共 ${_logs.length} 条)',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 日志列表
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredLogs.isEmpty
                    ? const Center(child: Text('没有符合条件的日志'))
                    : ListView.builder(
                        itemCount: _filteredLogs.length,
                        reverse: true, // 最新的日志显示在顶部
                        itemBuilder: (context, index) {
                          final log = _filteredLogs[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children:
                                  [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          DateFormat('yyyy-MM-dd HH:mm:ss').format(log.timestamp),
                                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                                        ),
                                        Text(
                                          log.level.name.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: _getLogLevelColor(log.level.name),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      log.message,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    if (log.source.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        '来源: ${log.source}',
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}