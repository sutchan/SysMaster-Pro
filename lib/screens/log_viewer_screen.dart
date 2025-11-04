import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../modules/log_manager.dart' as log;

class LogViewerScreen extends StatefulWidget {
  const LogViewerScreen({super.key});

  @override
  State<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends State<LogViewerScreen> {
  List<log.LogEntry> _logs = [];
  List<log.LogEntry> _filteredLogs = [];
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

      // 初始化LogManager
      try {
        log.LogManager.init();
      } catch (e) {
        // LogManager可能已经初始化，忽略错误
      }

      // 获取最近的1000条日志
      _logs = await log.LogManager.getRecentLogs(1000);
      _applyFilters();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('加载日志失败: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilters() {
    _filteredLogs = _logs.where((logEntry) {
      // 日志级别过滤
      if (_selectedLogLevel != 'All') {
        // 将字符串日志级别转换为LogLevel枚举
        log.LogLevel? selectedLevel;
        switch (_selectedLogLevel.toLowerCase()) {
          case 'debug':
            selectedLevel = log.LogLevel.debug;
            break;
            case 'info':
            selectedLevel = log.LogLevel.info;
            break;
            case 'warning':
            selectedLevel = log.LogLevel.warning;
            break;
            case 'error':
            selectedLevel = log.LogLevel.error;
            break;
            case 'fatal':
            selectedLevel = log.LogLevel.fatal;
            break;
          // 忽略不匹配的级别，包括'Verbose'
        }

        // 只有当selectedLevel不为null时才进行比较
        if (selectedLevel != null && logEntry.level != selectedLevel) {
          return false;
        }
      }

      // 日期范围过滤
      if (_dateRange != null) {
        if (logEntry.timestamp.isBefore(_dateRange!.start) ||
            logEntry.timestamp.isAfter(_dateRange!.end)) {
          return false;
        }
      }

      // 搜索关键词过滤
      if (_searchQuery.isNotEmpty) {
        final searchLower = _searchQuery.toLowerCase();
        if (!logEntry.message.toLowerCase().contains(searchLower) &&
            !logEntry.source.toLowerCase().contains(searchLower) &&
            !logEntry.level.name.toLowerCase().contains(searchLower)) {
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

  Color _getLogLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'error':
      case 'fatal':
        return Colors.red;
      case 'warning':
        return Colors.orange;
      case 'info':
        return Colors.blue;
      case 'debug':
        return Colors.green;
      default:
        return Colors.black;
    }
  }

  /// 显示日期范围选择器
  Future<void> _showDateRangePicker() async {
    // 检查当前widget是否已挂载
    if (!mounted) return;

    // 获取NavigatorState来避免跨异步使用BuildContext
    final NavigatorState navigator = Navigator.of(context);
    final DateTime now = DateTime.now();
    final DateTime firstDate = now.subtract(const Duration(days: 30));

    // 使用一个独立的方法来处理日期选择，避免跨异步使用BuildContext
    // 将NavigatorState传递给辅助方法
    final DateTimeRange? result =
        await _selectDateRange(navigator, now, firstDate);

    if (result != null && mounted) {
      setState(() {
        _dateRange = result;
        _applyFilters();
      });
    }
  }

  /// 选择日期范围的辅助方法
  Future<DateTimeRange?> _selectDateRange(
      NavigatorState navigator, DateTime now, DateTime firstDate) async {
    // 检查widget是否已挂载
    if (!mounted) return null;

    // 在实际项目中，这里可能需要使用日期范围选择器插件
    // 为简化实现，我们暂时使用简单的日期选择器
    final DateTime? startDate = await showDatePicker(
      context: navigator.context,
      initialDate: _dateRange?.start ?? now.subtract(const Duration(days: 7)),
      firstDate: firstDate,
      lastDate: now,
      helpText: '选择开始日期',
    );

    if (startDate == null || !mounted) return null;

    final DateTime? endDate = await showDatePicker(
      context: navigator.context,
      initialDate: _dateRange?.end ?? now,
      firstDate: startDate,
      lastDate: now,
      helpText: '选择结束日期',
    );

    if (endDate == null || !mounted) return null;

    return DateTimeRange(
        start: startDate, end: endDate.add(const Duration(days: 1)));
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
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _clearAllLogs,
            tooltip: '清空所有日志',
            color: Colors.red,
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
                          items: [
                            'All',
                            'Error',
                            'Warning',
                            'Info',
                            'Debug',
                            'Fatal'
                          ]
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
                      // 日期范围选择
                      ElevatedButton(
                        onPressed: _showDateRangePicker,
                        child: const Text('选择日期范围'),
                      ),
                    ],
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
                    ? const Center(child: Text('没有找到日志条目'))
                    : ListView.builder(
                        itemCount: _filteredLogs.length,
                        itemBuilder: (context, index) {
                          final log = _filteredLogs[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 4.0),
                            elevation: 2,
                            child: ListTile(
                              title: Text(log.message,
                                  maxLines: 2, overflow: TextOverflow.ellipsis),
                              subtitle: Text(
                                '${DateFormat('yyyy-MM-dd HH:mm:ss').format(log.timestamp)} [${log.source}]',
                                style: const TextStyle(fontSize: 12),
                              ),
                              textColor: _getLogLevelColor(log.level.name),
                              dense: true,
                              onTap: () {
                                // 点击显示完整日志信息
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: Text(
                                        '${log.level.name.toUpperCase()} - ${log.source}'),
                                    content: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                            '时间: ${DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(log.timestamp)}'),
                                        const SizedBox(height: 8),
                                        Text('内容:',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        Text(log.message),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext),
                                        child: const Text('关闭'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  /// 清空所有日志
  Future<void> _clearAllLogs() async {
    try {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('确认清空日志'),
          content: const Text('确定要清空所有日志文件吗？此操作不可撤销。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                if (mounted) {
                  setState(() {
                    _isLoading = true;
                  });

                  await log.LogManager.clearAllLogs();
                  _logs = [];
                  _applyFilters();

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('所有日志已清空')),
                    );

                    setState(() {
                      _isLoading = false;
                    });
                  }
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('确定'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('清空日志失败: $e')),
        );
      }
    }
  }
}
